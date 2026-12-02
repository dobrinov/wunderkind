require "rails_helper"

# Medals and cups from the weekly board: celebrated once on „Днес“, and kept
# on „Награди“ with what each was for.
describe "Awards", type: :request do
  let(:student) { create(:user, nickname: "Звездичка") }
  let(:week) { Date.new(2026, 11, 30) }

  def medal(tier, week_start)
    student.awards.create!(game: LeaderboardAwards::GAME, kind: "medal", tier: tier, place: tier,
      period_start: week_start, period_end: week_start + 6, participants: 41, xp: 1105)
  end

  before do
    AwardSettlement.create!(game: LeaderboardAwards::GAME, period_start: week)
    sign_in student
  end

  it "lists every medal with the week, the place and the XP" do
    medal(2, week)

    get awards_path

    response.should have_http_status(:ok)
    response.body.should include(I18n.t("awards.medal_title.2", week: week.cweek))
    response.body.should include("2. място от 41 с 1 105 XP")
  end

  it "celebrates a new medal on „Днес“ once" do
    travel_to(Time.zone.local(2026, 12, 7, 9)) do
      medal(1, week)

      get home_path
      response.body.should include(I18n.t("awards.celebration.medal_1"))

      get home_path
      response.body.should_not include(I18n.t("awards.celebration.medal_1"))
    end
  end
end
