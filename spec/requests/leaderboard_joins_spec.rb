require "rails_helper"

# Taking part in the weekly board is a choice, by name or by a nickname
# offered ready-made — a nickname used to be required, and most students never
# picked one.
describe "Joining the weekly board", type: :request do
  let(:student) { create(:user, name: "Мария Петрова", nickname: nil) }

  before { sign_in student }

  it "offers a ready-made nickname" do
    get new_leaderboard_join_path

    response.should have_http_status(:ok)
    response.body.should include(I18n.t("leaderboard_join.by_name", name: "Мария П."))
    response.body.should match(/name="nickname"[^>]*value="[^"]+"/)
  end

  it "joins by name" do
    post leaderboard_join_path, params: { mode: "name" }

    response.should redirect_to(leaderboard_path)
    student.reload.leaderboard_name.should eq("name")
    student.leaderboard_display_name.should eq("Мария П.")
  end

  it "joins by a nickname, checked like any other" do
    post leaderboard_join_path, params: { mode: "nickname", nickname: "Админ" }
    response.should have_http_status(:unprocessable_content)
    student.reload.on_leaderboard?.should be(false)

    post leaderboard_join_path, params: { mode: "nickname", nickname: "Смел Делфин" }
    student.reload.leaderboard_display_name.should eq("Смел Делфин")
  end

  it "takes a nickname instead of a name the board may not show" do
    parent = create(:user, role: :parent)
    # A child in a parent's account, whose parent has not let friends'
    # leagues show the name — the board asks the same.
    child = create(:user, name: "Ема Иванова", nickname: nil, managed_by: parent, leagues_allowed: false)
    sign_in child

    get new_leaderboard_join_path
    response.body.should_not include("Ема И.")

    post leaderboard_join_path, params: { mode: "name", nickname: "Весела Пчела" }
    child.reload.leaderboard_name.should eq("nickname")
    child.leaderboard_display_name.should eq("Весела Пчела")
  end

  it "leaves, and puts the invitation off" do
    student.update!(nickname: "Сова", leaderboard_name: "nickname")
    delete leaderboard_join_path
    student.reload.on_leaderboard?.should be(false)

    post later_leaderboard_join_path
    student.reload.leaderboard_invite_dismissed_at.should be_present
  end
end
