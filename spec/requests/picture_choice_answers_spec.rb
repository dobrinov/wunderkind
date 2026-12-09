require "rails_helper"

# The preschool widget: a picture to look at and pictures to tap.
describe "A picture choice", type: :request do
  let(:student) { create(:user, elo: 400, feedback_after_answer: true) }
  let(:params) do
    { "scene" => [ { "k" => "dice", "n" => 5, "s" => 72 } ], "layout" => "row",
      "tiles" => [ 4, 5, 6 ].each_with_index.map { |n, i| { "id" => "t#{i}", "say" => n.to_s, "pic" => [ { "k" => "num", "v" => n.to_s } ] } } }
  end
  let(:question) do
    create(:question, answer_type: :interactive, grading: { "widget" => "picture_choice", "params" => params, "solution" => { "tile" => "t1" } })
  end
  let(:assignment) { Assignment.create!(user: student, kind: :practice) }
  let!(:assignment_question) { assignment.assignment_questions.create!(question: question, position: 1) }

  before { sign_in student }

  def token(id) = Widgets.mask_state("picture_choice", { "tile" => id }, question.id)["tile"]

  it "draws the picture and one button per tile, with the tile ids masked" do
    get "/questions/#{assignment_question.id}"

    response.should have_http_status(:ok)
    response.body.should include('data-controller="widget-picture-choice"')
    response.body.scan('data-action="widget-picture-choice#choose"').size.should eq(3)
    response.body.should include('aria-label="5"')
    response.body.should_not include('data-tile="t1"')
    response.body.should include(%(data-tile="#{token('t1')}"))
  end

  it "grades the tapped tile" do
    post "/questions/#{assignment_question.id}/answer", params: { state: { tile: token("t1") }.to_json }

    student.user_answers.last.should be_correct
  end

  it "draws a wrong answer back as the pictures, the right tile and the tapped one marked" do
    post "/questions/#{assignment_question.id}/answer", params: { state: { tile: token("t2") }.to_json }
    follow_redirect!

    student.user_answers.last.should_not be_correct
    response.body.should include("pic-review")
    response.body.scan("is-right").size.should be >= 1
    response.body.scan("is-wrong").size.should be >= 1
  end

  it "draws the pictures inside a report's thread, the right tile marked" do
    report = QuestionReport.file!(question: question, user: student, reason: :misleading)
    report.team_reply!(by: create(:user, role: :admin), body: "Готово!", corrected_question: question)

    get "/reports/#{report.id}"

    response.body.should include("pic-review")
    response.body.should include("is-right")
  end

  it "is on the design system" do
    allow(Rails.env).to receive(:development?).and_return(true)

    get "/design-system"

    response.should have_http_status(:ok)
    response.body.should include('data-controller="widget-picture-choice"')
  end
end
