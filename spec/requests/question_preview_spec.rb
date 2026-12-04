require "rails_helper"

describe "Question preview", type: :request do
  let(:admin) { create(:user, role: :admin, verified_at: Time.current) }

  it "renders the student's view for every answer type, answerable only as a try" do
    questions = [
      create(:question),
      create(:question, :multiple_choice),
      create(:question, :interactive),
      create(:question, :free_text)
    ]

    sign_in admin

    questions.each do |question|
      get "/overseer/questions/#{question.id}/preview"

      response.should have_http_status(:ok)
      response.body.should include("question-body")
      # The one form posts to the try, never to a real answer.
      response.body.scan(/<form[^>]*action="([^"]+)"/).flatten.should eq([ "/overseer/questions/#{question.id}/try" ])
      response.body.should_not include(question_answer_path(question))
    end
  end

  it "answers a frame request with the frame alone" do
    question = create(:question)

    sign_in admin
    get "/overseer/questions/#{question.id}/preview", headers: { "Turbo-Frame" => "question_preview" }

    response.body.should include('<turbo-frame id="question_preview"')
    response.body.should_not include("<html")
  end

  it "plays the problem on the real practice screen, answerable only as a try" do
    question = create(:question, :interactive)

    sign_in admin
    get "/overseer/questions/#{question.id}/play"

    response.should have_http_status(:ok)
    response.body.should include("practice-shell")
    response.body.should include('<turbo-frame id="question_play"')
    response.body.scan(/<form[^>]*action="([^"]+)"/).flatten.should eq([ "/overseer/questions/#{question.id}/try" ])

    post "/overseer/questions/#{question.id}/try", params: { view: "play", state: { value: 7 }.to_json },
                                                    headers: { "Accept" => "text/vnd.turbo-stream.html" }
    response.body.should include('target="question_play"')
    response.body.should include("practice-feedback")
    response.body.should include(I18n.t("preview.try_correct"))
  end

  describe "trying an answer" do
    let(:stream) { { "Accept" => "text/vnd.turbo-stream.html" } }

    it "grades it with the real grader and stores nothing" do
      question = create(:question, answer: "3/4")
      student = create(:user)
      elo = question.elo

      sign_in admin

      expect {
        post "/overseer/questions/#{question.id}/try", params: { value: "0,75" }, headers: stream
      }.not_to change { [ UserAnswer.count, XpEvent.count, Skill.count, admin.reload.total_xp, admin.elo ] }

      response.media_type.should eq("text/vnd.turbo-stream.html")
      response.body.should include(I18n.t("preview.try_correct"))
      question.reload.elo.should eq(elo)
      student.reload.total_xp.should eq(0)

      post "/overseer/questions/#{question.id}/try", params: { value: "5" }, headers: stream
      response.body.should include(I18n.t("preview.try_wrong"))
    end

    it "grades a picked option and a widget" do
      choice = create(:question, :multiple_choice, answer: "12")
      widget = create(:question, :interactive)

      sign_in admin

      post "/overseer/questions/#{choice.id}/try", params: { selected_ids: [ choice.possible_answers.find_by(correct: true).id ] }, headers: stream
      response.body.should include(I18n.t("preview.try_correct"))

      post "/overseer/questions/#{widget.id}/try", params: { state: { value: 4 }.to_json }, headers: stream
      response.body.should include(I18n.t("preview.try_wrong"))
    end

    it "says so when nothing was given" do
      question = create(:question, :interactive)

      sign_in admin
      post "/overseer/questions/#{question.id}/try", params: { state: "" }, headers: stream

      response.body.should include(CGI.escapeHTML(I18n.t("answers.widget_unset")))
    end

    it "is closed to non-admins" do
      question = create(:question)

      sign_in create(:user)
      post "/overseer/questions/#{question.id}/try", params: { value: "42" }, headers: stream

      response.should redirect_to("/")
    end
  end

  it "shows the correct answer and metadata only to the reviewer" do
    question = create(:question, answer: "42", explanation: "Защото е така.")

    sign_in admin
    get "/overseer/questions/#{question.id}/preview"

    response.body.should include("42")
    response.body.should include("Защото е така.")
    response.body.should include(I18n.t("preview.reviewer_only"))
  end

  it "reveals an approved hint ladder but not an unapproved one" do
    approved = create(:question)
    approved.create_hint!(ladder: [ "Първа подсказка" ], reviewed_at: Time.current)
    draft = create(:question)
    draft.create_hint!(ladder: [ "Чернова подсказка" ])

    sign_in admin

    get "/overseer/questions/#{approved.id}/preview"
    response.body.should include('data-controller="hints"')

    get "/overseer/questions/#{draft.id}/preview"
    # Still listed in the reviewer panel, but not offered as a student hint.
    response.body.should include("Чернова подсказка")
    response.body.should_not include('data-controller="hints"')
  end

  it "is closed to non-admins" do
    question = create(:question)

    sign_in create(:user)
    get "/overseer/questions/#{question.id}/preview"

    response.should redirect_to("/")
  end
end
