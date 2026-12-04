require "rails_helper"

# The weekly board's medals and cups: the top three of a finished week, once,
# and a cup for every ten gold medals — gold only.
RSpec.describe LeaderboardAwards do
  let(:first_week) { Time.zone.local(2026, 12, 7) } # a Monday
  let(:gold) { create(:user, nickname: "Звездичка") }
  let(:silver) { create(:user, nickname: "Ники") }
  let(:bronze) { create(:user, nickname: "Пи-Ракета") }
  let(:fourth) { create(:user, nickname: "Мълния") }

  # Steps from Steps::START, XP in the weeks before it.
  def earn(user, amount, at) = Leaderboards.ledger(at).create!(user: user, amount: amount, reason: "answer", created_at: at)

  def week_of(start, scores)
    scores.each { |user, xp| earn(user, xp, start + 1.day) }
  end

  it "gives the week's top three a medal each, with what it was for" do
    week_of(first_week, gold => 300, silver => 200, bronze => 100, fourth => 50)

    travel_to(first_week + 7.days + 1.hour) { described_class.settle! }

    medals = Award.medals.order(:tier).to_a
    medals.map { |medal| [ medal.user, medal.tier ] }.should eq([ [ gold, 1 ], [ silver, 2 ], [ bronze, 3 ] ])
    # A week raced on steps keeps its steps; one before Steps::START kept XP.
    medals.first.attributes.slice("place", "participants", "steps", "xp").should eq("place" => 1, "participants" => 4, "steps" => 300, "xp" => nil)
    medals.first.period_start.should eq(first_week.to_date)
    medals.first.period_end.should eq(first_week.to_date + 6)
  end

  it "pays a week once, however many times it is asked" do
    week_of(first_week, gold => 300)

    travel_to(first_week + 7.days + 1.hour) do
      3.times { described_class.settle! }
    end

    Award.medals.count.should eq(1)
  end

  it "leaves out students who left the board, and weeks before the medals" do
    week_of(first_week - 7.days, gold => 300)
    week_of(first_week, gold => 300, silver => 200)
    gold.update!(leaderboard_name: nil)

    travel_to(first_week + 7.days + 1.hour) { described_class.settle! }

    Award.medals.pluck(:user_id, :tier).should eq([ [ silver.id, 1 ] ])
  end

  it "settles a week nobody looked at on its Monday" do
    week_of(first_week, gold => 300)

    travel_to(first_week + 15.days) { described_class.settle! }

    Award.medals.where(user: gold).count.should eq(1)
  end

  it "makes a cup of ten gold medals, and silver never counts towards one" do
    10.times { |n| week_of(first_week + n.weeks, gold => 300, silver => 200) }

    travel_to(first_week + 10.weeks + 1.hour) { described_class.settle! }

    # The lookback reaches only four weeks; settle the rest week by week.
    10.times { |n| travel_to(first_week + (n + 1).weeks + 1.hour) { described_class.settle! } }

    cup = gold.awards.cups.sole
    cup.number.should eq(1)
    cup.period_start.should eq(first_week.to_date)
    gold.awards.gold.where(cup: cup).count.should eq(10)
    silver.awards.cups.should be_empty
    described_class.loose_golds(gold).should eq(0)
  end

  it "celebrates a cup before the medal that made it" do
    10.times { |n| week_of(first_week + n.weeks, gold => 300) }
    10.times { |n| travel_to(first_week + (n + 1).weeks + 1.hour) { described_class.settle! } }
    gold.awards.where.not(kind: "cup").update_all(celebrated_at: nil)

    headline, waiting = described_class.to_celebrate(gold)

    headline.should be_cup
    waiting.size.should eq(11)
  end
end
