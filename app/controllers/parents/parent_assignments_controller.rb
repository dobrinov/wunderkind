module Parents
  # „Задачи от теб“: what a parent gives a child, which on its days replaces
  # the daily session — see ParentAssignment. Two forms: „Задачи за днес"
  # (`?quick=1`, the `quick` template: which exercise, how many, today or
  # every day this week, the rest at sensible defaults) and „Специална
  # задача" (every setting). Then the assignment's own page with how it went
  # (ParentAssignments::Report), and „Спри“. Never an edit: a different
  # assignment is a new one, so what an assignment's statistics describe is
  # what it asked.
  class ParentAssignmentsController < BaseController
    # „Задачи за днес" offers this many exercises, the weakest first; the rest
    # are one link away on the full form.
    QUICK_SHORTLIST = 6
    QUICK_COUNTS = [ 5, 10, 15 ].freeze
    QUICK_WHEN = %w[today week].freeze

    def new
      @child = current_user.children.find(params[:child_id])
      @offer = Exercises.offer(@child)
      @weakest = Exercises.weakest(@offer)
      return render_quick(Array(params[:exercise]).presence || quick_shortlist.first(1).map { |entry| entry.exercise.slug }) if params[:quick].present?

      @assignment = ParentAssignment.new(child: @child, question_count: 8, level: :at, schedule: :chosen_days,
                                         weekdays: [ 1, 2, 3, 4, 5 ], starts_on: Time.zone.today,
                                         exercises: Array(params[:exercise]).first(ParentAssignment::MAX_EXERCISES))
    end

    def create
      @child = current_user.children.find(params[:child_id])
      quick = params[:quick].present?
      @assignment = ParentAssignment.new((quick ? quick_params : assignment_params).merge(child: @child, parent: current_user))

      if @assignment.save
        track :parent_assignment_set, schedule: @assignment.schedule, exercises: @assignment.exercises.size, quick: quick
        if quick
          redirect_to parents_child_path(@child), notice: t("parent_assignments.quick.saved", name: @child.name.split.first)
        else
          redirect_to parents_child_parent_assignment_path(@child, @assignment), notice: t("parent_assignments.saved", name: @child.name)
        end
      else
        @offer = Exercises.offer(@child, keep: @assignment.exercises)
        @weakest = Exercises.weakest(@offer)
        quick ? render_quick(@assignment.exercises, status: :unprocessable_content) : render(:new, status: :unprocessable_content)
      end
    end

    def show
      @child = current_user.children.find(params[:child_id])
      @assignment = @child.parent_assignments.find(params[:id])
      @report = ParentAssignments::Report.new(@assignment)
    end

    # „Спри“: archived, never deleted — its days and answers stay readable.
    def destroy
      assignment = ParentAssignment.where(child: current_user.children).find(params[:id])
      assignment.archive! unless assignment.archived?
      redirect_to parents_child_path(assignment.child), notice: t("parent_assignments.stopped")
    end

    private

    def render_quick(chosen, status: :ok)
      @shortlist = quick_shortlist(keep: chosen)
      @assignment ||= ParentAssignment.new(child: @child, question_count: 10, exercises: chosen)
      @when = QUICK_WHEN.include?(params[:when]) ? params[:when] : QUICK_WHEN.first
      render :quick, status: status
    end

    # The weakest exercises first (those with enough answers to say), then
    # the ones practised most lately; an exercise already chosen stays listed.
    def quick_shortlist(keep: [])
      entries = @offer.flat_map(&:entries)
      weak = entries.select { |entry| entry.answered >= 6 }.sort_by(&:accuracy)
      rest = (entries - weak).sort_by { |entry| -entry.answered }
      ranked = weak + rest
      kept = ranked.select { |entry| keep.include?(entry.exercise.slug) }
      (kept + ranked).uniq.first([ QUICK_SHORTLIST, kept.size ].max)
    end

    # „Задачи за днес": today only, or every day from today to Sunday; the
    # level is the child's own and there is no time of day.
    def quick_params
      raw = params.fetch(:parent_assignment, {}).permit(:question_count, exercises: [])
      week = params[:when] == "week"
      today = Time.zone.today
      { exercises: Array(raw[:exercises]).compact_blank.uniq, question_count: raw[:question_count].to_i, level: "at",
        schedule: week ? "daily" : "once", weekdays: [], starts_on: today, ends_on: week ? today.end_of_week : nil,
        available_from_minute: nil }
    end

    # Whatever the form sends, kept to what the model accepts: known exercises,
    # the listed counts, a weekday set only for chosen days, and the time of
    # day as minutes. A blank end date is open-ended.
    def assignment_params
      raw = params.require(:parent_assignment).permit(:question_count, :level, :schedule, :starts_on, :ends_on, :available_from, exercises: [], weekdays: [])
      schedule = ParentAssignment.schedules.key?(raw[:schedule]) ? raw[:schedule] : "once"

      {
        exercises: Array(raw[:exercises]).compact_blank.uniq,
        question_count: raw[:question_count].to_i,
        level: ParentAssignment.levels.key?(raw[:level]) ? raw[:level] : "at",
        schedule: schedule,
        weekdays: schedule == "chosen_days" ? Array(raw[:weekdays]).map(&:to_i).uniq.sort : [],
        starts_on: parse_date(raw[:starts_on]) || Time.zone.today,
        ends_on: schedule == "once" ? nil : parse_date(raw[:ends_on]),
        available_from_minute: parse_minute(raw[:available_from])
      }
    end

    def parse_date(value)
      Date.iso8601(value.to_s)
    rescue Date::Error
      nil
    end

    def parse_minute(value)
      match = value.to_s.match(/\A(\d{1,2}):(\d{2})\z/)
      match && match[1].to_i * 60 + match[2].to_i
    end
  end
end
