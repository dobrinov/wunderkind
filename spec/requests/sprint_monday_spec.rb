require "rails_helper"

# Monday is when every Sprint starts from zero, so it is the day the app asks
# everybody in: a child on „Днес“ (whatever FeatureVisibility says, and even
# after „Не сега“), a parent on „Семейство“ — and „Игри“ opens on „Спринт“.
describe "The Sprint on a Monday", type: :request do
  let(:monday) { Time.find_zone("Europe/Sofia").local(2026, 12, 14, 10) }
  let(:wednesday) { monday + 2.days }

  def at(time, &) = travel_to(time, &)

  describe "a child's „Днес“" do
    # A new child: the board is not presented yet (no friends, no duels).
    let(:child) { create(:user, nickname: nil, placed_at: 1.day.ago, toured_at: 1.day.ago) }

    it "asks a new child in on a Monday, even after „Не сега“" do
      at(monday) do
        child.update!(leaderboard_invite_dismissed_at: 1.day.ago)
        sign_in child

        get home_path

        response.body.should include(I18n.t("leaderboard_page.invite.monday_title"), new_leaderboard_join_path)
      end
    end

    it "shows last week's podium under the pitch" do
      at(monday) do
        winner = create(:user, nickname: "Мълния")
        Award.create!(user: winner, game: LeaderboardAwards::GAME, kind: "medal", tier: 1, place: 1,
                      period_start: monday.to_date - 7, period_end: monday.to_date - 1, participants: 5, steps: 100)
        sign_in child

        get home_path

        response.body.should include(I18n.t("leaderboard_page.invite.monday_title"), "Мълния")
      end
    end

    it "leaves a new child alone on other days" do
      at(wednesday) do
        sign_in child

        get home_path

        response.body.should_not include(I18n.t("leaderboard_page.invite.monday_title"))
        response.body.should_not include(I18n.t("leaderboard_page.invite.title"))
      end
    end

    it "is not shown to a child already racing" do
      at(monday) do
        sign_in create(:user, placed_at: 1.day.ago, toured_at: 1.day.ago)

        get home_path

        response.body.should_not include(I18n.t("leaderboard_page.invite.monday_title"))
      end
    end
  end

  describe "„Игри“" do
    it "opens on „Спринт“, listed first, for a child in the Sprint" do
      at(wednesday) do
        sign_in create(:user, placed_at: 1.day.ago, toured_at: 1.day.ago)

        get home_path

        response.body.should match(/href="#{Regexp.escape(leaderboard_path)}"[^>]*>.*?#{I18n.t("nav.duel")}/m)
        get leaderboard_path
        tabs = response.body[/<nav class="segmented segmented-fill".*?<\/nav>/m]
        tabs.index(I18n.t("nav.leaderboard")).should be < tabs.index(I18n.t("duel.tabs.rooms"))
      end
    end

    it "opens where a friend request waits" do
      at(wednesday) do
        me = create(:user, placed_at: 1.day.ago, toured_at: 1.day.ago)
        Friendship.create!(requester: create(:user), addressee: me)
        sign_in me

        get home_path

        response.body.should match(/href="#{Regexp.escape(friends_path)}"[^>]*>.*?#{I18n.t("nav.duel")}/m)
      end
    end
  end

  describe "a parent's „Семейство“" do
    let(:parent) { create(:user, role: :parent, verified_at: Time.current) }
    let!(:mira) { User.create_managed_child!(parent: parent, name: "Мира") }

    it "says why on a Monday and switches a child straight to the join page" do
      at(monday) do
        sign_in parent

        get parents_children_path

        response.body.should include(I18n.t("parents.sprint_pitch.title"), I18n.t("parents.sprint_pitch.why"))
        response.body.should include(switch_child_path(mira, to: "sprint"))

        post switch_child_path(mira, to: "sprint")

        response.should redirect_to(new_leaderboard_join_path)
      end
    end

    it "is gone once every child races, on other days, and after „Не сега“" do
      at(wednesday) do
        sign_in parent
        get parents_children_path
        response.body.should_not include(I18n.t("parents.sprint_pitch.title"))
      end

      at(monday) do
        sign_in parent
        post parents_later_sprint_pitch_path
        get parents_children_path
        response.body.should_not include(I18n.t("parents.sprint_pitch.title"))
      end

      at(monday + 7.days) do
        sign_in parent
        get parents_children_path
        response.body.should include(I18n.t("parents.sprint_pitch.title"))

        mira.update!(nickname: "Смела Сова", leaderboard_name: "nickname")
        get parents_children_path
        response.body.should_not include(I18n.t("parents.sprint_pitch.title"))
      end
    end
  end
end
