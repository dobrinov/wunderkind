require "rails_helper"

RSpec.describe Leaderboards do
  let(:monday) { Time.zone.local(2026, 12, 7, 9) }

  def earn(user, amount) = StepEvent.create!(user: user, amount: amount, reason: "answer")

  around { |example| travel_to(monday + 2.days) { example.run } }

  describe "who is on the board" do
    it "is the students who chose to be, by name or by a nickname they still have" do
      by_name = create(:user, name: "Мария Петрова", leaderboard_name: "name")
      by_nickname = create(:user, nickname: "Сова")
      cleared = create(:user, nickname: "Пчела")
      cleared.update_columns(nickname: nil)
      outside = create(:user, nickname: "Кит", leaderboard_name: nil)
      [ by_name, by_nickname, cleared, outside ].each { |user| earn(user, 10) }

      described_class.standings.map { |entry| entry.user.leaderboard_display_name }.should contain_exactly("Мария П.", "Сова")
    end
  end

  describe ".overtaken" do
    it "names the runners a correct answer carried the student past, and stamps the new place" do
      me = create(:user)
      ahead = create(:user, nickname: "Бърз")
      far = create(:user, nickname: "Далеч")
      earn(ahead, 50)
      earn(far, 500)
      earn(me, 40)
      earn(me, 20)

      pass = described_class.overtaken(me, gained: 20)

      pass.names.should eq([ "Бърз" ])
      pass.rank.should eq(2)
      me.reload.leaderboard_seen_rank.should eq(2)
    end

    it "is nothing when nobody was passed, or for a student not on the board" do
      me = create(:user)
      earn(create(:user), 500)
      earn(me, 20)

      described_class.overtaken(me, gained: 20).should be_nil
      me.update!(leaderboard_name: nil)
      described_class.overtaken(me, gained: 20).should be_nil
    end
  end

  describe ".note_change!" do
    it "tells places gained or lost since the board was last seen this week, once" do
      me = create(:user)
      rival = create(:user, nickname: "Ники")
      earn(me, 50)
      earn(rival, 40)
      described_class.note_change!(me, described_class.standings).should be_nil

      earn(rival, 30)
      change = described_class.note_change!(me, described_class.standings)

      change.places.should eq(-1)
      change.rank.should eq(2)
      change.ahead.user.should eq(rival)
      described_class.note_change!(me, described_class.standings).should be_nil
    end
  end

  describe Leaderboards::Race do
    it "shows the first five, a gap, the runner to beat and the student" do
      runners = Array.new(8) { |n| create(:user).tap { |user| earn(user, 100 - n * 10) } }
      me = runners.last

      race = described_class.new(Leaderboards.standings, viewer: me)

      race.lanes.map { |lane| lane&.rank }.should eq([ 1, 2, 3, 4, 5, nil, 7, 8 ])
      race.hidden.should eq(1)
      race.target.rank.should eq(7)
      race.gap.should eq(10)
      race.lanes.last.me.should be(true)
    end

    it "puts the leader on today's line and the rest behind by points" do
      leader = create(:user)
      half = create(:user)
      earn(leader, 100)
      earn(half, 50)

      race = described_class.new(Leaderboards.standings, viewer: half)

      race.position(100).should eq(race.today)
      race.position(50).should be_within(0.02).of(race.today / 2)
      race.target.user.should eq(leader)
    end
  end

  describe "what a week is raced on" do
    it "is XP before Steps::START and steps from it, never a mix" do
      me = create(:user, nickname: "Аз")
      XpEvent.create!(user: me, amount: 70, reason: "answer", created_at: monday - 3.days)
      StepEvent.create!(user: me, amount: 20, reason: "answer", created_at: monday + 1.hour)
      XpEvent.create!(user: me, amount: 500, reason: "answer", created_at: monday + 1.hour)

      described_class.standings(from: described_class.week_start(monday - 3.days), to: monday).map(&:points).should eq([ 70 ])
      described_class.standings.map(&:points).should eq([ 20 ])
      described_class.unit_key.should eq("steps.count")
      described_class.unit_key(monday - 3.days).should eq("steps.xp_count")
    end
  end
end
