require "rails_helper"

describe "Files on the team's replies, and trying a reported problem", type: :request do
  let(:student) { create(:user) }
  let(:admin) { create(:user, role: :admin) }
  let(:question) { create(:question, answer: "15") }
  let(:report) { QuestionReport.file!(question: question, user: student, reason: "broken", note: "Не мога да пиша") }
  let(:gif) { fixture_file_upload("tried.gif", "image/gif") }

  describe "attaching files to a reply" do
    it "draws the GIF in the student's thread, with or without words" do
      sign_in admin
      post "/overseer/question_reports/#{report.id}/comment", params: { files: [ gif ] }

      message = report.messages.last
      message.files.size.should eq(1)
      message.body.should be_nil
      report.reload.should be_in_progress

      sign_in student
      get "/reports/#{report.id}"
      response.body.should include("tried.gif")
      response.body.should include("<img")
    end

    it "refuses a file that is not a picture or a video" do
      sign_in admin
      post "/overseer/question_reports/#{report.id}/comment",
           params: { body: "Ето", files: [ fixture_file_upload("notes.txt", "text/plain") ] }

      report.messages.should be_empty
      flash[:alert].should include("notes.txt")
    end

    it "gives the other active reports the same files without copying them" do
      other = QuestionReport.file!(question: question, user: create(:user), reason: "broken")

      sign_in admin
      post "/overseer/question_reports/#{report.id}/comment", params: { body: "Пробвахме.", files: [ gif ], apply_to_related: "1" }

      report.messages.last.files.blobs.should eq(other.messages.last.files.blobs)
      ActiveStorage::Blob.count.should eq(1)
    end

    it "tells the family about the file in the email" do
      allow(Mailing).to receive(:enabled?).and_return(true)
      message = report.team_reply!(by: admin, body: nil, files: [ gif ])

      mail = UserMailer.report_activity(message, student)
      mail.html_part.body.to_s.should include("📎")
    end
  end

  describe "trying the problem" do
    let(:stream) { { "Accept" => "text/vnd.turbo-stream.html" } }

    it "offers the problem on its controls in the student's own thread" do
      sign_in student
      get "/reports/#{report.id}"
      response.body.should include(I18n.t("report_try.open"))

      get "/reports/#{report.id}/try", headers: { "Turbo-Frame" => "report_try" }
      response.body.should include('<turbo-frame id="report_try"')
      response.body.should include('action="/reports/' + report.id.to_s + '/try"')
      response.body.should include("number-pad")
    end

    it "says back what was sent, never whether it was right, and stores nothing" do
      sign_in student

      expect {
        post "/reports/#{report.id}/try", params: { value: "14" }, headers: stream
      }.not_to change { [ UserAnswer.count, XpEvent.count, student.reload.total_xp, student.elo, question.reload.elo ] }

      response.body.should include(I18n.t("report_try.sent"))
      response.body.should include("14")
      response.body.should_not include(I18n.t("preview.try_wrong"))
      response.body.should_not include(I18n.t("answers.correct_answer"))
      response.body.should_not include(">15<")
    end

    it "is the reporter's alone" do
      sign_in create(:user)
      get "/reports/#{report.id}/try"

      response.should have_http_status(:not_found)
    end

    it "is not offered on a suggestion" do
      suggestion = create(:question, status: :in_review, suggested_by: student)
      ticket = QuestionReport.file_suggestion!(question: suggestion, user: student)

      sign_in student
      get "/reports/#{ticket.id}"
      response.body.should_not include(I18n.t("report_try.open"))
    end

    it "can be tried by an admin viewing the child, since it writes nothing" do
      report
      sign_in admin
      post "/impersonate/#{student.id}"

      post "/reports/#{report.id}/try", params: { value: "15" }, headers: stream

      response.should have_http_status(:ok)
      response.body.should include(I18n.t("report_try.sent"))
    end
  end
end

describe "The device a report was filed from", type: :request do
  it "is recorded with the report and shown on the ticket" do
    student = create(:user)
    assignment = Assignment.create!(user: student)
    assignment_question = assignment.assignment_questions.create!(question: create(:question), position: 1)
    ua = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.7.5 Safari/605.1.15"

    sign_in student
    post "/questions/#{assignment_question.id}/report",
         params: { reason: "broken", device: { touch_points: 5, viewport: "1180x820" }.to_json },
         headers: { "User-Agent" => ua }

    report = QuestionReport.last
    report.device.should include("user_agent" => ua, "touch_points" => "5")

    sign_in create(:user, role: :admin)
    get "/overseer/question_reports/#{report.id}"
    response.body.should include("iPad · Safari 18.7 · 1180×820")
  end
end
