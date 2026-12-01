require "rails_helper"

# The parent's redesigned child page: „Преглед" (ChildInsights), the side
# navigation with each child's mode, and the four tabs.
describe "A parent's overview of one child", type: :request do
  let(:parent) { create(:user, role: :parent, verified_at: Time.current) }
  let(:child) { create(:user, name: "Мила Петрова") }
  let(:exercise) { Exercises.find("add_carry") }

  before { parent.parent_links.create!(child: child) }

  around do |example|
    travel_to(Time.zone.today.beginning_of_week.in_time_zone + 3.days + 18.hours) { example.run }
  end

  # Measured answers on one exercise's first family, `right` of `count` correct.
  def answer!(on:, count:, right:, family: exercise.families.first)
    assignment = Assignment.create!(user: child, created_at: on)
    count.times do |index|
      question = create(:question, status: :draft, family: family)
      assignment.assignment_questions.create!(question: question, position: index + 1).
        create_user_answer!(user: child, value: "42", correct: index < right, response: { "value" => "42" },
                            duration_ms: 30_000, created_at: on)
    end
  end

  describe ChildInsights do
    it "sets each exercise's share against the three weeks before it" do
      answer!(on: 30.days.ago, count: 10, right: 5)
      answer!(on: 2.days.ago, count: 10, right: 8)

      trend = ChildInsights.new(child).trends.find { |entry| entry.exercise == exercise }
      [ trend.accuracy, trend.before_accuracy, trend.delta ].should eq([ 80, 50, 30 ])
      trend.rising?.should be(true)
      ChildInsights.new(child).best_climb.should eq(trend)
    end

    it "says nothing about an exercise played too little to tell" do
      answer!(on: 2.days.ago, count: ChildInsights::MIN_ANSWERS - 1, right: 0)

      ChildInsights.new(child).trends.should be_empty
    end

    it "offers a weak spot as an assignment, until the parent has assigned it" do
      answer!(on: 2.days.ago, count: 10, right: 4)

      ChildInsights.new(child).ideas.map(&:kind).should eq([ :weak ])

      ParentAssignment.create!(child: child, parent: parent, exercises: [ exercise.slug ], question_count: 5,
                               schedule: :daily, starts_on: Time.zone.today)
      ChildInsights.new(child).ideas.should be_empty
    end

    it "suggests a goal to a child who keeps practising only a day or two a week" do
      monday = Time.zone.today.beginning_of_week
      [ monday - 7, monday - 14 ].each { |date| answer!(on: date.in_time_zone + 9.hours, count: 2, right: 2) }

      ChildInsights.new(child).ideas.map(&:kind).should include(:goal)
    end

    it "calls a child with nothing added automatic" do
      ChildInsights.new(child).automatic?.should be(true)
      Goal.create!(parent: parent, child: child, period: :week, starts_on: Time.zone.today, reward: "Кино",
                   criteria: { "total" => { "problems" => 20 } })
      ChildInsights.new(child).automatic?.should be(false)
    end
  end

  it "shows the week, the exercises and the ideas under „Статистика“" do
    answer!(on: 1.day.ago, count: 10, right: 4)
    sign_in parent

    get parents_child_path(child, tab: "stats")

    response.body.should include(I18n.t("parents.overview.week_title"))
    response.body.should include(exercise.name)
    response.body.should include(I18n.t("parents.overview.ideas.weak.kind"))
    response.body.should include(new_parents_child_parent_assignment_path(child, exercise: [ exercise.slug ]))
    response.body.should include(I18n.t("stats.subtitle"))
  end

  it "opens on the four things a parent comes to do, and what is running" do
    ParentAssignment.create!(child: child, parent: parent, exercises: [ exercise.slug ], question_count: 5, schedule: :daily, starts_on: Time.zone.today)
    sign_in parent

    get parents_child_path(child)

    page = Nokogiri::HTML(response.body)
    page.at_css("#action-quick")["href"].should eq(new_parents_child_parent_assignment_path(child, quick: 1))
    page.at_css("#action-special")["href"].should eq(new_parents_child_parent_assignment_path(child))
    page.at_css("#action-goal")["href"].should eq(new_parents_child_goal_path(child))
    page.at_css("#action-stats")["href"].should eq(parents_child_path(child, tab: "stats"))
    page.at_css("#running").text.should include(exercise.name)
    page.at_css("#child-settings")["href"].should eq(parents_child_path(child, tab: "settings"))
  end

  it "lists every child in the side navigation with its mode, keeping the section when switching" do
    sibling = create(:user, name: "Боян")
    parent.parent_links.create!(child: sibling)
    Goal.create!(parent: parent, child: sibling, period: :week, starts_on: Time.zone.today, reward: "Кино",
                 criteria: { "total" => { "problems" => 20 } })
    sign_in parent

    get parents_child_path(child, tab: "goals")

    response.body.should include(I18n.t("parents.shell.automatic"))
    response.body.should include(I18n.t("parents.shell.steered"))
    response.body.should include(%(href="#{parents_child_path(sibling, tab: "goals")}"))
  end

  it "keeps the old tab names working, and puts the profile and features under „Настройки“" do
    sign_in parent

    get parents_child_path(child, tab: "settings")
    response.body.should include(I18n.t("parents.shell.profile_title"))
    response.body.should include(I18n.t("parents.features.title"))

    get parents_child_path(child, tab: "progress")
    response.body.should include(I18n.t("stats.subtitle"))
  end
end
