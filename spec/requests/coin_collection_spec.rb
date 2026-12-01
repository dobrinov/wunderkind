require "rails_helper"

describe "The coin collection", type: :request do
  let(:parent) { create(:user, role: :parent, verified_at: Time.current) }
  let(:child) { User.create_managed_child!(parent: parent, name: "Ния Петрова") }

  it "shows a row per visible track on „Аз“, with a dialog each" do
    child.update!(climb_base_elo: child.elo - 60)
    sign_in parent
    post switch_child_path(child)
    get profile_path

    page = Nokogiri::HTML(response.body)
    page.css(".coin-row").size.should eq(Coins.visible_tracks(child).size)
    page.css("dialog.coin-dialog").size.should eq(Coins.visible_tracks(child).size)
    page.at_css("[aria-label='#{I18n.t("coins.materials.bronze")} · #{I18n.t("coins.tracks.climb.name")}']").should be_present
  end
end
