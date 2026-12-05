# Switching profiles inside one login. A child too young for an email has no way
# to sign in, so the parent's account is the door: the session carries both
# identities — session[:user_id] is who signed in and is never changed here,
# session[:child_id] is who is playing — and only managed accounts the signed-in
# user is linked to as a parent can be stepped into (User#switchable_children).
class ChildSessionsController < AuthenticatedController
  # Leaving a child's profile asks for the parent's PIN, when there is one.
  rate_limit to: 10, within: 1.minute, only: [ :create, :destroy ],
             with: -> { redirect_to home_path, alert: t("child_session.pin_too_many") }
  before_action :require_pin, only: [ :create, :destroy ]

  def create
    child = signed_in_user.switchable_children.find_by(id: params[:id])

    if child.nil?
      redirect_to home_path_for(signed_in_user), alert: t("child_session.unavailable")
    else
      session[:child_id] = child.id
      remember_admin_page
      # A managed child has no sign-in of their own; this is it. Not while an
      # admin is looking on, though — the child did not come back, the admin did.
      child.logged_in!(via: "switch") unless impersonating?
      # The managed child's sign-in, as far as analytics is concerned.
      track :login, role: child.role, via: "switch"
      # The Monday card on „Семейство“ hands the device over straight to the
      # Sprint's join page, where the child picks how to be shown.
      destination = params[:to] == "sprint" ? new_leaderboard_join_path : home_path
      redirect_to destination, notice: t("child_session.switched", name: child.name)
    end
  end

  def destroy
    session.delete(:child_id)
    back = session.delete(:admin_return_to)
    destination =
      case params[:to]
      when "admin" then signed_in_user.admin? ? (back || overseer_root_path) : home_path_for(signed_in_user)
      # The child bar's „Семейство" says where it goes. Left to home_path_for,
      # an admin-parent who had handed the tablet over from an admin page was
      # taken back to the admin side (the workspace cookie said so).
      when "family" then parents_children_path
      else home_path_for(signed_in_user)
      end
    redirect_to destination, notice: t("child_session.left")
  end

  private

  # Only on the way *out* of a child's profile, and not while an admin is
  # looking on (the session is theirs to inspect, not the child's to keep).
  # A missing PIN shows the form; a wrong one shows it again with a word.
  # Both answer 422: the request is a Turbo form submission, and Turbo throws
  # away a 200 that is not a redirect — the button would simply do nothing.
  def require_pin
    return unless acting_as_child? && signed_in_user.profile_pin? && !impersonating?
    return if signed_in_user.profile_pin_matches?(params[:pin])

    @wrong = params[:pin].present?
    @target = action_name == "create" ? switch_child_path(params[:id]) : switch_back_path(to: params[:to])
    @method = action_name == "create" ? :post : :delete
    render :pin, status: :unprocessable_content
  end

  # An admin who is also a parent hands the tablet over from wherever they
  # were — often the middle of a ticket — and the child bar offers the way
  # back to exactly that page as well as to the family.
  def remember_admin_page
    return unless signed_in_user.admin?

    path = URI.parse(request.referer.to_s).path.to_s
    session[:admin_return_to] = helpers.internal_path(path) if path.start_with?("/overseer")
  rescue URI::InvalidURIError
    nil
  end
end
