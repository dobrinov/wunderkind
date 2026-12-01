require "rails_helper"

# The family page is two tabs: „Деца", a card per child and nothing else, and
# „Родители", the grown-ups. Everything a parent does for a child happens on
# the child's page, one tap away.
describe "The family page", type: :request do
  let(:parent) { create(:user, role: :parent, verified_at: Time.current) }

  def children(count)
    Array.new(count) { |index| User.create_managed_child!(parent: parent, name: "Дете#{index} Петрово") }
  end

  it "is a card per child that opens the child, with no actions of its own" do
    kids = children(5)
    sign_in parent
    get parents_children_path

    page = Nokogiri::HTML(response.body)
    page.css("a.child-card").map { |card| card["href"] }.should eq(kids.sort_by(&:name).map { |kid| parents_child_path(kid) })
    response.body.should_not include(I18n.t("goals.new"))
    page.at_css("#parents").should be_nil
  end

  it "says on the card what is owed" do
    first, = children(2)
    goal = Goal.create!(parent: parent, child: first, metric: :problems, mode: :total, period: :week, target: 1,
                        starts_on: 2.weeks.ago.to_date, reward: "Кино")
    GoalAward.create!(goal: goal, period_start: 1.week.ago.to_date.beginning_of_week,
                      period_end: 1.week.ago.to_date.end_of_week, earned_at: 3.days.ago, reward: "Кино")
    sign_in parent
    get parents_children_path

    card = Nokogiri::HTML(response.body).at_css("#child-#{first.id}")
    card.text.should include(I18n.t("goals.owed", count: 1))
  end

  it "keeps the grown-ups on their own tab" do
    children(1)
    sign_in parent
    get parents_children_path(tab: "parents")

    response.body.should include(I18n.t("family.parents.title"))
    Nokogiri::HTML(response.body).css("a.child-card").should be_empty
  end

  it "folds a big family into one menu in the header" do
    children(4)
    sign_in parent
    get parents_children_path

    Nokogiri::HTML(response.body).css(".child-switcher-button").should be_empty
    response.body.should include("child-switcher-menu")
  end
end
