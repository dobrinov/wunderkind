require "rails_helper"

# The global board lists only players with points this week, ranked among
# themselves, so its count agrees with the home page's card.
RSpec.describe "Leaderboard", type: :request do
  let(:me) { create(:user, role: :student, nickname: "Аз") }
  let(:ahead) { create(:user, role: :student, nickname: "Бърз") }
  let(:idle) { create(:user, role: :student, nickname: "Спящ") }

  def earn(user, amount) = StepEvent.create!(user: user, amount: amount, reason: "answer")

  around { |example| travel_to(Time.zone.local(2026, 12, 9, 12)) { example.run } }
  before { idle }

  it "leaves out students with no points this week" do
    earn(ahead, 40)
    earn(me, 10)
    sign_in me

    get leaderboard_path

    response.body.should include("Бърз", "Аз")
    response.body.should_not include("Спящ")
  end

  it "tells a student with no points yet that they are not on it" do
    earn(ahead, 40)
    sign_in me

    get leaderboard_path

    response.body.should include(I18n.t("leaderboard_page.no_points"))
  end
end

describe "The weekly board as a race", type: :request do
  def earn(user, amount) = StepEvent.create!(user: user, amount: amount, reason: "answer")

  around { |example| travel_to(Time.zone.local(2026, 12, 9, 12)) { example.run } }

  it "shows the runner to beat and how far it is" do
    me = create(:user, nickname: "Аз")
    rival = create(:user, nickname: "Бързо Зайче")
    earn(rival, 50)
    earn(me, 40)
    sign_in me

    get leaderboard_path

    response.body.should include(I18n.t("leaderboard_page.cta.beat", name: "Бързо Зайче"))
    # One more than the gap: level is not ahead.
    response.body.should include(I18n.t("leaderboard_page.gap", points: "11 крачки"))
  end

  it "shows a student by name when that is the choice" do
    me = create(:user, name: "Мария Петрова", nickname: "Тайна", leaderboard_name: "name")
    earn(me, 40)
    sign_in me

    get leaderboard_path

    race = response.body[/<section class="race".*?<\/section>/m]
    race.should include("Мария П.")
    race.should_not include("Тайна")
  end

  it "asks a student who is not on it in, with the place their points would give" do
    earn(create(:user, nickname: "Бърз"), 50)
    me = create(:user, nickname: nil)
    earn(me, 60)
    sign_in me

    get leaderboard_path

    response.body.should include(I18n.t("leaderboard_page.invite.would_be", rank: 1, count: 2))
  end
end
