require "rails_helper"

# Goals v2: several conditions at once, the accuracy floor, a goal counting
# one assignment's sessions, the estimate of how it would have gone, and the
# celebration a child sees once when it is won.
describe "Goals of several conditions, and their celebration", type: :request do
  let(:parent) { create(:user, role: :parent, verified_at: Time.current) }
  let(:child) { create(:user, name: "Мила") }

  before { parent.parent_links.create!(child: child) }

  # Thursday, as in goals_spec: three days of the week behind, three ahead.
  around do |example|
    travel_to(Time.zone.today.beginning_of_week.in_time_zone + 3.days + 9.hours) { example.run }
  end

  let(:monday) { Time.zone.today.beginning_of_week }

  def practise!(on:, problems: 1, minutes: 20, right: problems, kind: :practice, parent_assignment: nil)
    assignment = Assignment.create!(user: child, kind: kind, parent_assignment: parent_assignment, created_at: on)

    problems.times do |index|
      question = create(:question, status: :draft)
      assignment.assignment_questions.create!(question: question, position: index + 1).
        create_user_answer!(
          user: child, value: "42", correct: index < right, response: { "value" => "42" },
          duration_ms: (minutes * 60_000 / problems), created_at: on
        )
    end
  end

  def set_goal(criteria, **overrides)
    Goal.create!({ parent: parent, child: child, period: :week, starts_on: 3.weeks.ago.to_date,
                   reward: "Кино в неделя", criteria: criteria }.merge(overrides))
  end

  def standing = Goals.standings(child).first

  it "wants every condition: the days alone do not win a goal that also asks for accuracy" do
    goal = set_goal({ "days" => { "minutes" => 10, "count" => 2 }, "accuracy" => 70 })
    practise!(on: monday.in_time_zone + 9.hours, problems: 12, minutes: 15, right: 6)
    practise!(on: (monday + 1).in_time_zone + 9.hours, problems: 12, minutes: 15, right: 6)

    progress = standing.progress
    progress.headline.complete?.should be(true)
    progress.accuracy.done.should eq(50)
    progress.complete?.should be(false)
    Goals.refresh!(child).should be_empty

    practise!(on: (monday + 2).in_time_zone + 9.hours, problems: 30, minutes: 5, right: 30)
    Goals.refresh!(child).map(&:goal).should eq([ goal ])
  end

  it "waits for enough answers before a share of right ones can win anything" do
    set_goal({ "total" => { "problems" => 3 }, "accuracy" => 70 })
    practise!(on: monday.in_time_zone + 9.hours, problems: 3)

    check = standing.progress.accuracy
    check.done.should eq(100)
    check.waiting?.should be(true)
    standing.progress.complete?.should be(false)
  end

  it "counts a day only when it clears every bar in it" do
    set_goal({ "days" => { "minutes" => 10, "problems" => 8, "count" => 3 } })
    practise!(on: monday.in_time_zone + 9.hours, problems: 8, minutes: 12)
    practise!(on: (monday + 1).in_time_zone + 9.hours, problems: 4, minutes: 30)

    standing.progress.done.should eq(1)
  end

  # Mistakes are real work, so they count as effort, but they are problems
  # whose solution the child has already read: they say nothing about accuracy.
  it "leaves a mistakes session out of the accuracy, and in the effort" do
    set_goal({ "total" => { "problems" => 30 }, "accuracy" => 70 })
    practise!(on: monday.in_time_zone + 9.hours, problems: 20, right: 20)
    practise!(on: (monday + 1).in_time_zone + 9.hours, problems: 10, right: 0, kind: :mistakes)

    progress = standing.progress
    progress.done.should eq(30)
    progress.accuracy.done.should eq(100)
    progress.complete?.should be(true)
  end

  it "counts only the named assignment's sessions" do
    assignment = ParentAssignment.create!(child: child, parent: parent, exercises: [ Exercises.all.first.slug ],
                                          question_count: 5, schedule: :daily, starts_on: monday)
    set_goal({ "total" => { "problems" => 10 } }, parent_assignment: assignment)
    practise!(on: monday.in_time_zone + 9.hours, problems: 5, kind: :parent, parent_assignment: assignment)
    practise!(on: monday.in_time_zone + 10.hours, problems: 20)

    standing.progress.done.should eq(5)
  end

  it "fills the older columns from the main condition, for the release still serving" do
    goal = set_goal({ "days" => { "problems" => 8, "count" => 4 }, "accuracy" => 70 })
    [ goal.metric, goal.mode, goal.threshold, goal.target ].should eq([ "problems", "daily", 8, 4 ])

    total = set_goal({ "total" => { "problems" => 50 } })
    [ total.metric, total.mode, total.threshold, total.target ].should eq([ "problems", "total", nil, 50 ])
  end

  it "reads a goal saved before conditions as the one condition it had" do
    goal = Goal.create!(parent: parent, child: child, metric: :correct, mode: :total, period: :week,
                        target: 40, starts_on: monday, reward: "Сладолед")
    goal.conditions.total.should eq("correct" => 40)
    goal.conditions.accuracy.should be_nil
  end

  it "says how the goal would have gone over the last four weeks" do
    3.times { |weeks| practise!(on: (monday - (weeks + 1) * 7).in_time_zone + 9.hours, problems: 25, minutes: 15) }
    goal = Goal.new(parent: parent, child: child, period: :week, starts_on: Time.zone.today, reward: "Кино",
                    criteria: { "days" => { "minutes" => 10, "count" => 1 }, "accuracy" => 70 })

    Goals.hindsight(goal, child).should eq([ 3, 4 ])
  end

  describe "the celebration" do
    let!(:goal) { set_goal({ "days" => { "minutes" => 10, "count" => 1 } }, celebration: "rocket") }

    before { practise!(on: monday.in_time_zone + 9.hours) }

    it "plays once for the child, in the goal's theme, with the parent's words" do
      sign_in child
      get "/home"

      response.body.should include("celebration-rocket")
      response.body.should include(I18n.t("goals.celebration.rocket.title", name: "Мила"))
      response.body.should include("Кино в неделя")
      goal.awards.first.celebrated_at.should be_present

      get "/home"
      response.body.should_not include("celebration-rocket")
    end

    it "waits for the child when an admin looks through the child's eyes" do
      sign_in create(:user, role: :admin)
      post "/impersonate/#{child.id}"
      get "/home"

      response.body.should include("celebration-rocket")
      goal.reload.awards.first.celebrated_at.should be_nil
    end

    it "can be played for a parent without being used up" do
      Goals.refresh!(child)
      award = goal.awards.first
      sign_in parent

      get parents_reward_path(award)

      response.should have_http_status(:ok)
      response.body.should include("celebration-rocket")
      response.body.should include(I18n.t("goals.celebration.replay"))
      award.reload.celebrated_at.should be_nil
    end

    it "picks the theme by age when the parent chose none" do
      goal.update!(celebration: nil)
      child.update!(birth_year: Time.zone.today.year - 16)
      goal.reload.celebration_theme.should eq("level")
    end
  end
end
