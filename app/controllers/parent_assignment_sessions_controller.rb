# The child's half of a parent's assignment: „Започни“ / „Продължи“ on the card
# on „Днес“ opens today's session of it (ParentAssignments.start!), the one
# already started if there is one. Only on a day it is due and after its time
# of day; a session already finished goes to its summary.
class ParentAssignmentSessionsController < AuthenticatedController
  before_action -> { redirect_to home_path_for(current_user) unless current_user.student? }

  def create
    assignment = current_user.parent_assignments.active.find(params[:parent_assignment_id])
    now = Time.current
    return redirect_to(home_path, alert: t("parent_assignments.child.not_today")) unless assignment.due_on?(now.to_date)
    return redirect_to(home_path, alert: t("parent_assignments.child.not_yet", time: assignment.available_from_label)) unless assignment.open_at?(now)

    started = current_user.assignments.parent.where(parent_assignment: assignment, created_at: now.to_date.all_day).exists?
    practice = ParentAssignments.start!(assignment, now: now)
    track :session_started, kind: practice.kind unless started

    next_row = practice.next_assignment_question
    redirect_to next_row ? question_path(next_row) : assignment_summary_path(practice)
  rescue ParentAssignments::NothingToPractise
    redirect_to home_path, alert: t("parent_assignments.child.nothing")
  end
end
