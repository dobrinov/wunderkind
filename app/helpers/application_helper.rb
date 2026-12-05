module ApplicationHelper
  def logo
    render "shared/logo"
  end

  # The one menu, the same on every screen size: a student's four places in
  # the header from 640px and on the phone's tab bar below it, in the same
  # words — „Днес" · „Упражнения" · „Двубой" · „Аз". „Днес" is today's
  # session and whatever is waiting on the child; „Упражнения" is every way to
  # practise in one list (the daily session, „За преговор", competition
  # preparation), which used to be a POST that started a session and left
  # the review list and competitions reachable only from home-page cards.
  # „Двубой" joins the menu once the child plays (FeatureVisibility); before
  # that it is a row under „Упражнения" and „Аз", there to be found but not
  # pushed at a child on their first day.
  # Friends and the leaderboard are tabs of the duel (challenges/_tabs);
  # settings, suggesting a problem and the changelog sit behind the avatar
  # (shared/_account_menu). A parent's one place is the family page. Icons are
  # names for shared/_icon, not emoji.
  def nav_items
    return [] unless current_user

    if admin_workspace
      admin_nav_items
    elsif current_user.student?
      [
        { key: :home, name: t("nav.home"), icon: :home, path: home_path, active: home_active? },
        { key: :practice, name: t("nav.practice"), icon: :practice, path: practice_path, active: practice_active? },
        duel_nav_item,
        { key: :me, name: t("nav.me"), icon: :me, path: profile_path, active: controller_name.in?(%w[profiles reports]),
          count: unseen_report_replies_count }
      ].compact
    elsif current_user.parent? || family_mode? || current_user.children.exists?
      [ { key: :family, name: t("nav.children"), icon: :family, path: parents_children_path, active: controller_path.start_with?("parents/") } ]
    else
      []
    end
  end

  # „Игри" is in the menu once the child plays, or races in the Sprint — or
  # whenever somebody is waiting on them there: a friend request or an
  # invitation from another child must not sit behind a tab the child has not
  # been shown yet. It opens on „Спринт" (the owner's call, 2026-12-05), except
  # while somebody is waiting, when it opens where they are waiting.
  def duel_nav_item
    waiting = duel_waiting_count
    return unless visibility.prominent?(:duel) || current_user.on_leaderboard? || waiting.positive?

    path =
      if waiting.zero? then leaderboard_path
      elsif Friendship.awaiting(current_user).count == waiting then friends_path
      else challenges_path
      end
    { key: :duel, name: t("nav.duel"), icon: :duel, path: path, active: duel_active?, count: waiting }
  end

  # Reports with something from the team this student has not read yet. On
  # „Аз", because „Моите сигнали" is reached from there — and on the nav at all
  # because a reply the child never notices is a reply never sent.
  def unseen_report_replies_count
    @unseen_report_replies_count ||= current_user.question_reports.unread.count
  end

  def home_active?
    controller_name.in?(%w[home stats])
  end

  # The sessions themselves (assignments, the question screens) are the
  # practice flow's own full-screen layout and have no nav; their day lists
  # and summaries belong here.
  def practice_active?
    controller_name.in?(%w[practices reviews competitions assignments handbook])
  end

  def duel_active?
    controller_name.in?(%w[challenges challenge_answers friendships leaderboards leagues])
  end

  # Somebody waiting on this student under „Двубой": a friend request to
  # answer or a friend's invitation to a duel. Both are things another child
  # is sitting in front of a screen for, so they ride on the nav item rather
  # than waiting to be found. A plain count rather than
  # ChallengeMatchmaker.invites_for, which sweeps expired rooms — a write this
  # runs on every page and must not.
  def duel_waiting_count
    Friendship.awaiting(current_user).count +
      Challenge.open_invites.where(invited_user_id: current_user.id).count
  end

  # Managed children the signed-in parent can hand the device to, for the
  # header's „Кой ще тренира?" switcher — a child without an email has no
  # login, so switching in is the only way they ever practise, and it should
  # be one tap from any screen rather than a button inside one card. Not while
  # a child's profile is already open: the child bar does that job there.
  def switchable_children
    return User.none if acting_as_child? || signed_in_user.nil?

    signed_in_user.switchable_children.order(:name)
  end

  # The other profiles inside this login, for the picker in the child bar: a
  # household hands one device around, so switching child should be one tap
  # rather than a trip back through the parent's own screens.
  def other_child_profiles
    signed_in_user.switchable_children.where.not(id: current_user.id).order(:name)
  end

  # An admin is often somebody's parent as well, and the app is two separate
  # modes for them. In admin mode („Администрация", /overseer) the header is
  # the admin menu. In family mode („Моето семейство", the parents' pages) the
  # admin sees exactly what any parent sees: no admin menu, no team counts, no
  # tickets on the children's cards. The account menu is the one way across
  # (shared/_account_menu); they used to share a header with a switch in it,
  # and the family side never stopped looking like the admin's. Which mode a
  # page that belongs to neither (settings, the changelog) is in comes from
  # the workspace cookie both sides write. :admin on the admin pages,
  # :neither on a neutral page in admin mode, nil in family mode, for
  # everybody else, and for an admin inside a child's profile.
  def admin_workspace
    return @admin_workspace if defined?(@admin_workspace)

    @admin_workspace =
      if !current_user&.admin? || acting_as_child?
        nil
      elsif controller_path.start_with?("overseer/") || controller_name == "design_system"
        :admin
      elsif controller_path.start_with?("parents/") || cookies[ApplicationController::WORKSPACE_COOKIE] == "family"
        nil
      else
        :neither
      end
  end

  # An admin looking at the app as a parent: the account menu offers the way
  # back to „Администрация" and nothing else about the role shows.
  def family_mode?
    current_user&.admin? && !acting_as_child? && admin_workspace.nil?
  end

  # The admin area's places, in the order the work comes: the dashboard, what
  # is waiting on the team, then the bank and the people. The design system
  # lives in the account menu — it is a reference, not a place work happens.
  def admin_nav_items
    [
      { key: :dashboard, name: t("overseer.nav.dashboard"), icon: :home, path: overseer_root_path,
        active: controller_name == "dashboard" },
      { key: :inbox, name: t("overseer.nav.inbox"), icon: :inbox, path: overseer_inbox_path,
        active: controller_name.in?(%w[inbox question_reports reviews]), count: team_waiting_count },
      { key: :questions, name: t("overseer.nav.questions"), icon: :questions, path: overseer_questions_path,
        active: controller_name.in?(%w[questions hints]) },
      { key: :users, name: t("overseer.nav.users"), icon: :family, path: overseer_users_path,
        active: controller_name == "users" },
      { key: :topics, name: t("overseer.nav.topics"), icon: :topics, path: overseer_topics_path,
        active: controller_name == "topics" },
      { key: :competitions, name: t("overseer.nav.competitions"), icon: :trophy, path: overseer_competitions_path,
        active: controller_name.in?(%w[competitions competition_editions]) },
      { key: :stats, name: t("overseer.nav.stats"), icon: :chart, path: overseer_stats_path,
        active: controller_name == "stats" }
    ]
  end

  # Everything waiting on the team — see TeamInbox. Once per request.
  def team_waiting_count
    @team_waiting_count ||= TeamInbox.waiting
  end

  # Rewards this admin's children have earned and not yet been given — the
  # one thing on the family side that is waiting on them, so it rides on
  # „Моето семейство" in the admin's account menu.
  def family_owed_count
    @family_owed_count ||= begin
      ids = current_user.children.ids
      GoalAward.unused.joins(:goal).where(goals: { child_id: ids }).count +
        PracticeFocus.completed.where(child_id: ids, reward_given_at: nil).where.not(reward: nil).count
    end
  end

  # Only accepts app-internal paths for redirect-style params (back_path,
  # close_path), so a crafted link can't smuggle in javascript: or external
  # URLs. Backslashes are rejected outright: browsers normalize "\" to "/" in
  # URLs, so "/\evil.com" would leave the site as the protocol-relative
  # "//evil.com" the leading-slash check exists to block.
  def internal_path(value, fallback = nil)
    value = value.to_s
    return fallback if value.blank? || value.include?("\\")

    value.match?(%r{\A/(?!/)}) ? value : fallback
  end

  # Widgets that are taller than they are wide. On a landscape tablet the
  # problem text beside them, instead of above, is what keeps „Провери" on
  # the screen — a coordinate plane or a balance under four lines of text
  # pushed the answer controls below the fold at 1024×768. A wide, short
  # widget (a number line, an ordering list) is better under its text.
  TALL_WIDGETS = %w[coordinate_plot balance_scale geoboard unit_circle clock_hands angle_dial grid_shade grid_fill equal_parts fraction_bars].freeze

  def split_prompt?(question)
    question.image.present? || (question.interactive? && TALL_WIDGETS.include?(question.grading.to_h["widget"]))
  end

  # Problems that are worked out rather than read off: a figure, or a word
  # problem long enough to need its numbers written down. On a landscape
  # screen „Чернова" opens beside these by itself (see scratchpad_controller),
  # because a child who has never seen the button will not go looking for it
  # — only 2 of 12 children in the family field test ever opened it. A widget
  # is left alone: it is its own working surface, and the paper would only
  # squeeze it.
  SCRATCHPAD_TEXT_LENGTH = 90

  def scratchpad_suggested?(question)
    return false if question.interactive?

    question.image.present? || question.body_text.to_s.size >= SCRATCHPAD_TEXT_LENGTH
  end

  def question_body(question, large: false)
    css = large ? "question-body question-body-large" : "question-body"
    content_tag :div, RichContent.render(question.body), class: css
  end

  # A bare "3/4" that came out of a widget or a grading key, set the way the
  # question body would set it. Deliberately narrow: only a whole string that is
  # nothing but one fraction, so "0,75" and "1 1/2" are left as typed rather
  # than half-rendered.
  FRACTION = %r{\A\s*([-−]?\d+)\s*/\s*(\d+)\s*\z}

  # Whether math_value will typeset this as a stacked fraction — the callers that
  # strike a wrong answer through need to know, because a line across a fraction
  # crosses its own bar.
  def fraction_value?(value)
    FRACTION.match?(value.to_s)
  end

  def math_value(value)
    match = FRACTION.match(value.to_s)
    return math_text(value) if match.nil?

    render "shared/frac", numerator: match[1], denominator: match[2]
  end

  # Running text with its fractions stacked: an explanation, or an answer that
  # is more than one fraction („1/2 → 1/4", a widget's ordering). The question
  # above them sets every fraction stacked (RichContent), and the explanation
  # under it used to print „27/36" a few centimetres lower — two notations on
  # one card, for a child who is still learning the one. Same rule as the
  # question bodies, so `km/h`, `0,5/2` and `1/2/3` stay as typed. Escaped
  # first, then the fractions put back as markup.
  def math_text(text)
    escaped = ERB::Util.html_escape(text.to_s)
    escaped.gsub(RichContent::FRACTION) { render("shared/frac", numerator: $1, denominator: $2) }.html_safe
  end

  # Opponents are shown by nickname only, like the leaderboard: a duel pairs a
  # child with a stranger, and the fact that they were matched is not a reason
  # to hand over their real name.
  def opponent_name(user)
    user.nickname.presence || t("challenges.anonymous_opponent")
  end

  # How close another child's rating is to the viewer's, in the one word a
  # child is shown about it. Other children's bands are not shown at all — a
  # list of friends labelled „Начинаещ" and „Силен" is a ranking — so a lobby
  # says only when a room is a good match, and nothing when it is not.
  NEAR_LEVEL = 150

  def near_level?(other)
    (other.elo.to_i - current_user.elo.to_i).abs <= NEAR_LEVEL
  end

  # The byline on a suggested problem. Nickname when there is one, for the
  # same reason duels and the leaderboard use it; a parent has no
  # nickname and is credited by name.
  def suggester_display_name(user)
    user.nickname.presence || user.name
  end

  # What a suggester sees happened to their problem. Internally a rejection
  # parks the question in draft or the private library, but to the suggester
  # both just mean "not taken" — the internal statuses are not their business.
  def suggestion_status(question)
    case question.status
    when "in_review" then "waiting"
    when "published", "retired" then "accepted"
    else "returned"
    end
  end

  def duel_clock(seconds)
    format("%d:%02d", seconds / 60, seconds % 60)
  end

  # How many correct answers in a row the student is on inside this session. A
  # feedback card that can say "4 верни отговора подред" tells them something;
  # one that only says "Вярно" tells them what they already knew.
  def correct_run_length(assignment)
    answers = assignment.assignment_questions.filter_map(&:user_answer)
    answers.reverse.take_while(&:correct?).size
  end

  def emoji_for_score(score)
    case score
    when 100 then "🏆"
    when 90..99 then "🎖️"
    when 80..89 then "🥇"
    when 70..79 then "🥈"
    when 60..69 then "🥉"
    when 50..59 then "😬"
    when 40..49 then "😕"
    when 30..39 then "😐"
    when 20..29 then "😳"
    when 10..19 then "😢"
    else "😭"
    end
  end

  def message_for_score(score)
    key =
      case score
      when 100 then :perfect
      when 90..99 then :excellent
      when 80..89 then :great
      when 70..79 then :good
      when 60..69 then :ok
      when 50..59 then :meh
      when 40..49 then :poor
      when 30..39 then :bad
      when 20..29 then :very_bad
      when 10..19 then :awful
      else :restart
      end

    t("summary.messages.#{key}")
  end

  def distance_in_time(from_time, to_time)
    duration_words((to_time - from_time).to_i)
  end

  # How long a session took: the time spent on its problems, each answer
  # counted for at most Leagues::ANSWER_CAP_MS — not the clock from the first
  # problem to the last, which counted a tab left open over lunch and told a
  # child their ten-minute session took „1 часа 40 минути". A session with no
  # timed answers falls back to the clock.
  def session_duration(assignment)
    cap = Leagues::ANSWER_CAP_MS
    timed = UserAnswer.joins(:assignment_question).
      where(assignment_questions: { assignment_id: assignment.id }).
      where.not(duration_ms: nil)
    return distance_in_time(assignment.created_at, assignment.completed_at) unless timed.exists?

    duration_words(timed.sum(Arel.sql("LEAST(user_answers.duration_ms, #{cap})")) / 1000)
  end

  # Whole numbers, so the plural forms work: the count used to be passed as a
  # string, and „1" never matched the `one` form — „1 часа".
  def duration_words(seconds_total)
    hours = seconds_total / 3600
    minutes = (seconds_total % 3600) / 60
    seconds = seconds_total % 60

    parts = []
    parts << I18n.t("datetime.distance_format.hours", count: hours) if hours > 0
    parts << I18n.t("datetime.distance_format.minutes", count: minutes) if minutes > 0
    # Seconds only for a short session; past an hour they are noise.
    parts << I18n.t("datetime.distance_format.seconds", count: seconds) if hours.zero? && (seconds > 0 || parts.empty?)

    parts.join(" ")
  end
end
