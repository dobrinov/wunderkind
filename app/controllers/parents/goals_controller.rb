module Parents
  # Setting and retiring a goal. There is no edit: a goal is a promise made in
  # particular words, and quietly rewriting one mid-week would change what a
  # child is working towards without them being told. Retiring it and setting a
  # new one says the same thing out loud — and the rewards already earned keep
  # the wording they were earned under either way (GoalAward#reward).
  class GoalsController < BaseController
    def new
      @child = find_child
      @goal = Goal.new(parent: current_user, child: @child, starts_on: Time.zone.today, period: :week,
                       ends_on: Time.zone.today.end_of_week, celebration: Goal.celebration_for(@child),
                       parent_assignment: assignments.find_by(id: params[:assignment]))
      @form = DEFAULT_FORM.dup
      @goal.criteria = criteria_from(@form)
      load_form
    end

    # What the child will read on „Днес", for the form to show as the parent
    # composes the sentence. Rendered here by the partial the home page uses
    # rather than rebuilt in JavaScript, so the preview cannot word a goal
    # differently from the screen it is a preview of. Nothing is saved.
    def preview
      @child = find_child
      goal = Goal.new(goal_params.merge(parent: current_user, child: @child))

      render partial: "preview", locals: { goal: goal, child: @child }
    end

    def create
      @child = find_child
      @goal = Goal.new(goal_params.merge(parent: current_user, child: @child))

      if @goal.save
        track :goal_created, metric: @goal.metric, mode: @goal.mode
        redirect_to return_path, notice: t("goals.created")
      else
        flash.now[:alert] = @goal.errors.full_messages.join(", ")
        @form = form_values
        load_form
        render :new, status: :unprocessable_entity
      end
    end

    # Archived rather than deleted: the awards hang off it, and a child who
    # earned an hour of Minecraft in March should still be owed it in April.
    # Either parent may archive a goal the other set — they are equals, and the
    # list on the child's page says whose it was.
    def destroy
      goal = Goal.where(child_id: current_user.children.select(:id)).find(params[:id])
      goal.archive!

      redirect_to parents_child_path(goal.child, tab: "goals"), notice: t("goals.archived")
    end

    private

    # Goals are mostly set from the children list now, and a parent who started
    # there should land back there rather than on a page they never opened.
    def return_path
      params[:return_to] == "children" ? parents_children_path : parents_child_path(@child, tab: "goals")
    end

    def find_child
      current_user.children.find(params[:child_id])
    end

    # A goal most children can reach on a good week and few reach by
    # accident: ten minutes on four of the seven days, seven answers in ten
    # right. The per-day problems and the total wait unticked with sensible
    # numbers in them.
    DEFAULT_FORM = {
      minutes_on: true, minutes: DailyPractice::DEFAULT_MINUTES, problems_on: false, problems: 8, days: 4,
      accuracy_on: true, accuracy: 70, total_on: false, total: 50
    }.freeze
    FORM_KEYS = DEFAULT_FORM.keys.freeze
    SWITCHES = %i[minutes_on problems_on accuracy_on total_on].freeze

    def load_form
      @assignments = assignments.order(:created_at).to_a
    end

    def assignments
      @child.parent_assignments.active
    end

    # What the condition rows post, as the form shows it again: a ticked box
    # is "1", and a number left empty is the default rather than nothing.
    def form_values
      raw = params.fetch(:goal, {}).permit(*FORM_KEYS)
      FORM_KEYS.index_with do |key|
        if SWITCHES.include?(key) then raw[key] == "1"
        else raw[key].presence&.to_i || DEFAULT_FORM[key]
        end
      end
    end

    # Only the ticked conditions become the goal; the numbers in the others
    # are dropped, so an unticked row can never decide anything.
    def criteria_from(form)
      criteria = {}
      days = {}
      days["minutes"] = form[:minutes] if form[:minutes_on]
      days["problems"] = form[:problems] if form[:problems_on]
      criteria["days"] = days.merge("count" => form[:days]) if days.any?
      criteria["total"] = { "problems" => form[:total] } if form[:total_on]
      criteria["accuracy"] = form[:accuracy] if form[:accuracy_on]
      criteria
    end

    def goal_params
      attributes = params.require(:goal).permit(:period, :ends_on, :reward, :celebration, :parent_assignment_id).
        with_defaults(starts_on: Time.zone.today)

      attributes[:ends_on] = nil unless attributes[:period] == "once"
      attributes[:celebration] = attributes[:celebration].presence_in(Goal::CELEBRATIONS)
      id = attributes.delete(:parent_assignment_id).presence
      attributes[:parent_assignment] = id && assignments.find_by(id: id)
      attributes[:criteria] = criteria_from(form_values)
      attributes
    end
  end
end
