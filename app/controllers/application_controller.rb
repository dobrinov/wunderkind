class ApplicationController < ActionController::Base
  include SeoPage
  include TrackedEvents

  before_action :close_broken_impersonation
  before_action :refuse_writes_while_impersonating

  helper_method :current_user, :signed_in_user, :acting_as_child?, :impersonator, :impersonating?, :unseen_changelog, :home_path_for, :visibility, :sprint_energy?, :signup_competition

  private

  # Who typed the password. Only the account screens and profile switching care
  # about the difference; everything else wants current_user.
  #
  # An admin viewing the app as someone else is *not* an exception to that: the
  # whole point is that every line of the app reads the same user it would read
  # if that person had signed in themselves, so impersonation swaps the id in
  # this slot and parks the admin's own in session[:impersonator_id]. Nothing
  # below this line has to know, and the layers compose — an admin viewing a
  # parent can step into that parent's child profiles exactly as the parent can.
  def signed_in_user
    @signed_in_user ||= User.find_by(id: session[:user_id])
  end

  # Who the app is for on this request. A parent who has switched into a child's
  # profile *is* that child from here on — the practice, the rating, the XP and
  # the streak all belong to the child — and gets back to their own account only
  # through ChildSessionsController#destroy.
  def current_user
    acting_child || signed_in_user
  end

  # Re-read from the session on every request rather than trusted once at the
  # switch: if this login stops being linked to the child, the door closes at
  # once. Any parent linked to a managed child may hold it, not only the one
  # who created it — see User#switchable_children.
  def acting_child
    return @acting_child if defined?(@acting_child)

    id = session[:child_id]
    @acting_child = id.present? ? signed_in_user&.switchable_children&.find_by(id: id) : nil
  end

  def acting_as_child?
    acting_child.present?
  end

  # The admin behind an impersonated session, re-read and re-checked on every
  # request for the same reason acting_child is: the role is the whole of the
  # permission, so a demotion has to close the door on the next click rather
  # than whenever the browser is next closed.
  def impersonator
    return @impersonator if defined?(@impersonator)

    id = session[:impersonator_id]
    @impersonator = id.present? ? User.find_by(id: id, role: :admin) : nil
  end

  def impersonating?
    impersonator.present?
  end

  # Either end of a borrowed session can disappear while it is open, and
  # neither may be left to be discovered by a view calling `.name` on nothing.
  #
  # No admin behind it — deleted, or demoted — and there is no safe way to
  # carry on at all: the browser is signed in as someone it was lent, with
  # nobody left to hand it back to. So the session goes. No *target* is the
  # milder half: hand the browser back to the admin, who is still there.
  def close_broken_impersonation
    return if session[:impersonator_id].blank?

    if impersonator.nil?
      reset_session
      redirect_to sign_in_path, alert: t("impersonation.expired")
    elsif signed_in_user.nil?
      restore_impersonator
      redirect_to overseer_users_path, alert: t("impersonation.gone")
    end
  end

  # Shared with ImpersonationsController#destroy: an open child profile belongs
  # to whoever opened it and must not greet the identity coming back.
  def restore_impersonator
    session[:user_id] = session.delete(:impersonator_id)
    session.delete(:child_id)
  end

  # Impersonation is a window, not a seat. An admin looking at a child's screen
  # must not be able to answer a question from it: a graded answer moves that
  # child's rating, spends their XP-earning attempt and burns the question out
  # of their assignment, and none of it can be told apart afterwards from
  # something the child did. The app measures children; it must not measure the
  # adult looking over their shoulder.
  #
  # So every request that is not a read is refused. The three exceptions write
  # to the session and never to the database: signing out (which ends the
  # impersonation along with everything else), switching child profile (which
  # is part of the parent's view being looked at), and the stop button itself.
  SESSION_ONLY_CONTROLLERS = %w[impersonations sessions child_sessions].freeze
  # A POST that writes nowhere at all: trying a reported problem's controls
  # (ReportTriesController), which an admin viewing the child wants to do.
  WRITES_NOTHING_CONTROLLERS = %w[report_tries].freeze

  def refuse_writes_while_impersonating
    return unless impersonating?
    return if request.get? || request.head?
    return if controller_name.in?(SESSION_ONLY_CONTROLLERS) || controller_name.in?(WRITES_NOTHING_CONTROLLERS)

    # Not flash.now: the answer form posts by fetch and reloads when the post
    # is refused, so the message has to survive to the request after this one.
    flash[:alert] = t("impersonation.blocked")

    if request.format.json?
      head :forbidden
    else
      redirect_back fallback_location: root_path
    end
  end

  # The release notes this user has not been shown, for the dialog in the
  # `application` layout. Empty while an admin is viewing someone else's
  # account: the notes are addressed to that person, the dialog's only button
  # is a write an impersonated session refuses, and an unanswerable dialog over
  # the screen you came to look at is the opposite of a window onto it.
  #
  # Keyed to the login, not to the profile open on it: inside a managed
  # child's profile `current_user` is the child, who has no login of their own,
  # so a parent who had just dismissed the notes switched in and was shown the
  # same notes again as the child. The person at the screen is whoever signed
  # in — see #acknowledge_changelog! for the other half.
  def unseen_changelog
    return [] if impersonating?

    @unseen_changelog ||= Changelog.unseen_for(signed_in_user)
  end

  # How loudly each secondary feature speaks to this student — see
  # FeatureVisibility. One per request: the nav, the page and the home sheet
  # all ask it.
  def visibility
    @visibility ||= FeatureVisibility.for(current_user)
  end

  # Whether this student is shown steps and energy (Steps): from the first
  # week raced on them, once the Sprint is presented or the student is racing
  # in it. A student can join before FeatureVisibility presents the Sprint
  # (Monday's invitation asks everybody), and one who races without seeing the
  # energy just watches the XP climb while the place on the board stands still.
  def sprint_energy?
    return @sprint_energy if defined?(@sprint_energy)

    @sprint_energy = current_user&.student? && Steps.live? &&
      (current_user.on_leaderboard? || visibility.presented?(:leaderboards))
  end

  # Answers the dialog for the login and for every profile reached through it,
  # so neither the parent's own account nor a child's profile opened on the
  # same device asks again about a release that has already been read.
  def acknowledge_changelog!(version)
    signed_in_user.changelog_seen!(version)
    signed_in_user.switchable_children.each { |child| child.changelog_seen!(version) }
  end

  # Where signing in or registering lands: the role's home screen.
  def post_auth_path(user)
    home_path_for(user)
  end

  # The competition or exam whose public page this account was made from,
  # while this sign-in lasts (UsersController#enter_competition) — what caught
  # the person's attention, so the first steps can lead to it.
  def signup_competition
    slug = session[:signup_competition]
    slug.presence && Competitions.find(slug)
  end

  def home_path_for(user)
    case user.role
    when "admin" then admin_home_path(user)
    when "parent" then parents_children_path
    else home_path
    end
  end

  # An admin can be somebody's parent as well, and the app is two places for
  # them — „Моето семейство" and „Администрация" (ApplicationHelper#admin_workspace). Which
  # one the logo and signing in open is theirs to choose in the account menu;
  # by default it is whichever they were last in, kept in a cookie rather than
  # a column because it changes on every visit to either side and is a note
  # about this browser, not about the person.
  WORKSPACE_COOKIE = :workspace

  def admin_home_path(user)
    workspace = user.opens_in_last? ? cookies[WORKSPACE_COOKIE] : user.admin_landing
    workspace == "family" ? parents_children_path : overseer_root_path
  end

  def remember_workspace(workspace)
    cookies.permanent[WORKSPACE_COOKIE] = workspace if current_user&.admin?
  end
end
