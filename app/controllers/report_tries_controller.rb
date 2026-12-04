# „Опитай задачата“ in a student's own report thread: the reported problem
# again, on its real controls, to play with — typically after the team says
# „we tried it, try again“. Submitting shows the child what was sent and
# nothing else: it is not graded for them (no right or wrong, no accepted
# answer), not stored, and moves no rating, XP or streak. Grading.grade runs
# only to read the answer back the way the feedback card would word it.
#
# It writes nothing, so it is allowed while an admin is impersonating
# (ApplicationController::WRITES_NOTHING_CONTROLLERS): trying it as the child
# is exactly what the team wants to do.
class ReportTriesController < AuthenticatedController
  layout "application"

  def show
    render layout: turbo_frame_request? ? false : "application", locals: { report: report, question: question, sent: nil }
  end

  def create
    raw = params.permit(:value, :state, selected_ids: [])
    sent = Grading.blank_response?(question: question, raw: raw) ? :blank : Grading.grade(question: question, raw: raw).display_value

    render turbo_stream: turbo_stream.update("report_try", partial: "reports/try",
                                                           locals: { report: report, question: question, sent: sent })
  end

  private

  def report
    @report ||= current_user.question_reports.report.find(params[:report_id])
  end

  def question
    @question ||= Question.includes(:possible_answers, :topics).find(report.current_question.id)
  end
end
