# Taking part in the weekly board — „Влез в класацията“. Being on it used to
# mean having a nickname (AuthenticatedController#require_nickname), and most
# students never picked one, so most were never on the board. Now a student
# chooses how to be shown: by name (User#short_name, „Мария П.“), if the board
# may show it (User#may_show_name_on_leaderboard?), or by a nickname, offered
# ready-made (NicknameSuggestions) so joining is one tap. Leaving is from
# here too, and `later` is the invitation's „Не сега“ (leaderboards/_invite).
class LeaderboardJoinsController < AuthenticatedController
  before_action :require_student

  def new
    @mode = params[:mode].presence_in(User::LEADERBOARD_NAMES) || current_user.leaderboard_name ||
      (current_user.may_show_name_on_leaderboard? ? "name" : "nickname")
    @suggested = params[:suggest].present? || current_user.nickname.blank?
    @nickname = @suggested ? NicknameSuggestions.pick : current_user.nickname
  end

  def create
    @mode = params[:mode] == "name" && current_user.may_show_name_on_leaderboard? ? "name" : "nickname"
    @nickname = params[:nickname].to_s.strip

    if @mode == "nickname"
      if @nickname.blank?
        flash.now[:alert] = t("nicknames.blank")
        return render :new, status: :unprocessable_content
      end
      current_user.nickname = @nickname
    end
    current_user.leaderboard_name = @mode
    current_user.leaderboard_invite_dismissed_at = nil

    if current_user.save
      redirect_to leaderboard_path, notice: t("leaderboard_join.joined", name: current_user.leaderboard_display_name)
    else
      flash.now[:alert] = current_user.errors.full_messages.to_sentence
      render :new, status: :unprocessable_content
    end
  end

  def destroy
    current_user.update!(leaderboard_name: nil)
    redirect_to leaderboard_path, notice: t("leaderboard_join.left")
  end

  # „Не сега“ on the invitation: it stays away for Leaderboards::INVITE_PAUSE.
  def later
    current_user.update_column(:leaderboard_invite_dismissed_at, Time.current)
    redirect_back_or_to home_path
  end

  private

  def require_student
    redirect_to home_path_for(current_user) unless current_user.student?
  end
end
