module Parents
  # „Задачи от теб“: what a parent gives a child on top of the daily session —
  # see ParentAssignment. A form (exercises, how many, how hard, when), the
  # assignment's own page with how it went (ParentAssignments::Report), and
  # „Спри“. Never an edit: a different assignment is a new one, so what an
  # assignment's statistics describe is what it asked.
  class ParentAssignmentsController < BaseController
    def new
      @child = current_user.children.find(params[:child_id])
      @offer = Exercises.offer(@child)
      @weakest = Exercises.weakest(@offer)
      @assignment = ParentAssignment.new(child: @child, question_count: 8, level: :at, schedule: :chosen_days,
                                         weekdays: [ 1, 2, 3, 4, 5 ], starts_on: Time.zone.today,
                                         exercises: Array(params[:exercise]).first(ParentAssignment::MAX_EXERCISES))
    end

    def create
      @child = current_user.children.find(params[:child_id])
      @assignment = ParentAssignment.new(assignment_params.merge(child: @child, parent: current_user))

      if @assignment.save
        track :parent_assignment_set, schedule: @assignment.schedule, exercises: @assignment.exercises.size
        redirect_to parents_child_parent_assignment_path(@child, @assignment), notice: t("parent_assignments.saved", name: @child.name)
      else
        @offer = Exercises.offer(@child, keep: @assignment.exercises)
        @weakest = Exercises.weakest(@offer)
        render :new, status: :unprocessable_content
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
      redirect_to parents_child_path(assignment.child, tab: "practice"), notice: t("parent_assignments.stopped")
    end

    private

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
