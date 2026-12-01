require "rails_helper"

describe "Assignments a parent gives, which replace the daily session on their days", type: :request do
  let(:parent) { create(:user, role: :parent, verified_at: Time.current) }
  let(:child) { create(:user, name: "Мила", elo: 1000, placed_at: Time.current, toured_at: Time.current) }
  let(:target) { Dispatcher.target_rating(child.elo) }

  before do
    parent.parent_links.create!(child: child)
    Array.new(Exercises::MIN_NEAR + 5) { |index| create(:question, family: "add.column_carry", elo: target, text: "задача #{index}") }
  end

  def params(**overrides)
    { parent_assignment: { exercises: %w[add_carry], question_count: 8, level: "at", schedule: "daily",
                           starts_on: Time.zone.today.iso8601, ends_on: "", available_from: "" }.merge(overrides) }
  end

  it "offers the exercises near the child and saves an assignment" do
    sign_in parent

    get new_parents_child_parent_assignment_path(child)
    response.body.should include("Събиране с преминаване")

    expect { post parents_child_parent_assignments_path(child), params: params }.to change(ParentAssignment, :count).by(1)
    assignment = ParentAssignment.last
    assignment.should have_attributes(parent: parent, child: child, exercises: %w[add_carry], schedule: "daily", question_count: 8)
    response.should redirect_to(parents_child_parent_assignment_path(child, assignment))
  end

  describe "„Задачи за днес“" do
    it "ticks an exercise near the child and gives it for today only" do
      sign_in parent

      get new_parents_child_parent_assignment_path(child, quick: 1)
      page = Nokogiri::HTML(response.body)
      page.at_css("#exercise_add_carry")["checked"].should be_present
      page.at_css("#when_today")["checked"].should be_present

      post parents_child_parent_assignments_path(child), params: { quick: 1, when: "today", parent_assignment: { exercises: %w[add_carry], question_count: 10 } }
      ParentAssignment.last.should have_attributes(schedule: "once", starts_on: Time.zone.today, ends_on: nil, question_count: 10, level: "at")
      response.should redirect_to(parents_child_path(child))
    end

    it "gives it every day to Sunday, and keeps the short form on a mistake" do
      sign_in parent

      post parents_child_parent_assignments_path(child), params: { quick: 1, when: "week", parent_assignment: { exercises: %w[add_carry], question_count: 5 } }
      ParentAssignment.last.should have_attributes(schedule: "daily", starts_on: Time.zone.today, ends_on: Time.zone.today.end_of_week)

      expect {
        post parents_child_parent_assignments_path(child), params: { quick: 1, when: "today", parent_assignment: { question_count: 5 } }
      }.not_to change(ParentAssignment, :count)
      response.should have_http_status(:unprocessable_content)
      response.body.should include(I18n.t("parent_assignments.quick.title"))
    end
  end

  it "keeps weekdays only for chosen days and reads the time of day" do
    sign_in parent

    post parents_child_parent_assignments_path(child), params: params(schedule: "chosen_days", weekdays: %w[1 3 5], available_from: "14:30")

    ParentAssignment.last.should have_attributes(weekdays: [ 1, 3, 5 ], available_from_minute: 14 * 60 + 30)
  end

  it "shows the form again with what went wrong" do
    sign_in parent

    post parents_child_parent_assignments_path(child), params: params(exercises: [])

    response.status.should eq(422)
    ParentAssignment.count.should eq(0)
  end

  it "does not let a parent assign to somebody else's child" do
    stranger = create(:user)
    sign_in parent

    post parents_child_parent_assignments_path(stranger), params: params
    response.status.should eq(404)
  end

  it "lists it on the practice tab, shows how it went and stops it" do
    assignment = ParentAssignment.create!(child: child, parent: parent, exercises: %w[add_carry], question_count: 8, schedule: :daily, starts_on: Time.zone.today)
    sign_in parent

    get parents_child_path(child, tab: "practice")
    response.body.should include("Задачи от теб")
    response.body.should include("Събиране с преминаване")

    get parents_child_parent_assignment_path(child, assignment)
    response.should be_successful
    response.body.should include("По дни")

    delete parents_parent_assignment_path(assignment)
    assignment.reload.should be_archived
  end

  describe "the child's side" do
    let(:child) { create(:user, name: "Мила", elo: 1000, placed_at: Time.current, toured_at: Time.current, email: "mila@example.com", password: "secret123") }

    it "shows the card on „Днес“ and opens today's session from it" do
      assignment = ParentAssignment.create!(child: child, parent: parent, exercises: %w[add_carry], question_count: 5, schedule: :daily, starts_on: Time.zone.today)
      sign_in child

      get home_path
      response.body.should include("parent-assignment-#{assignment.id}")

      post start_parent_assignment_path(assignment)
      session = child.assignments.parent.sole
      response.should redirect_to(question_path(session.next_assignment_question))

      post start_parent_assignment_path(assignment)
      child.assignments.parent.count.should eq(1)
    end

    it "takes the daily session's place on „Днес“ until it is done" do
      assignment = ParentAssignment.create!(child: child, parent: parent, exercises: %w[add_carry], question_count: 5, schedule: :daily, starts_on: Time.zone.today)
      sign_in child

      get home_path
      response.body.should include(start_parent_assignment_path(assignment))
      response.body.should_not include(daily_assignment_path)

      post start_parent_assignment_path(assignment)
      session = child.assignments.parent.sole
      session.assignment_questions.each do |row|
        UserAnswer.create!(user: child, assignment_question: row, value: "1", correct: true, duration_ms: 5_000, response: { "value" => "1" })
      end
      session.update!(completed_at: Time.current)

      get home_path
      response.body.should include(daily_assignment_path)
      response.body.should include("Готово за днес")
    end

    it "leaves the daily session in place before its time of day" do
      travel_to(Time.zone.today.in_time_zone.change(hour: 9)) do
        ParentAssignment.create!(child: child, parent: parent, exercises: %w[add_carry], question_count: 5, schedule: :daily,
                                 starts_on: Time.zone.today, available_from_minute: 14 * 60)
        sign_in child

        get home_path
        response.body.should include(daily_assignment_path)
      end
    end

    it "does not open before its time of day" do
      travel_to(Time.zone.today.in_time_zone.change(hour: 9)) do
        assignment = ParentAssignment.create!(child: child, parent: parent, exercises: %w[add_carry], question_count: 5, schedule: :daily,
                                              starts_on: Time.zone.today, available_from_minute: 14 * 60)
        sign_in child

        post start_parent_assignment_path(assignment)
        response.should redirect_to(home_path)
        child.assignments.parent.should be_empty
      end
    end
  end
end
