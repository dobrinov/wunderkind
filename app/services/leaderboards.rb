# The weekly board — „Спринт“. A query over an append-only ledger, never
# separate state, drawn as a race (Leaderboards::Race): the track runs from
# Monday 00:00 to Sunday 23:59 in Sofia, the leader stands on today's line and
# everybody else sits behind in proportion to their points.
#
# The points are steps (Steps, step_events) from Steps::START, and XP
# (xp_events) in the weeks before it (#ledger): steps shrink as a student tires
# and grow back with rest, so the week cannot be won by grinding. A week is one or
# the other, never a mix, because the switch falls on a Monday.
#
# Who is on it is the student's choice (User#leaderboard_name, the join page —
# LeaderboardJoinsController); only those with points this week are ranked,
# among themselves. The top three of a finished week get medals
# (LeaderboardAwards).
module Leaderboards
  Entry = Struct.new(:user, :points, :rank, keyword_init: true)
  # A place gained or lost since the student last looked (#note_change!).
  Change = Struct.new(:places, :rank, :ahead, keyword_init: true) do
    def gained? = places.positive?
  end
  # The board places the student just ran past on a correct answer (#overtaken).
  Pass = Struct.new(:names, :rank, keyword_init: true)

  ZONE = "Europe/Sofia"
  WEEK = 7.days
  # „Не сега“ on the invitation keeps it away this long (the Monday card
  # still shows).
  INVITE_PAUSE = 14.days
  # A parent's „Не сега“ on the Monday card (sprint_pitch_for_parent) keeps
  # it away for the rest of that Monday only: the next week is a new race.
  PARENT_PITCH_PAUSE = 6.days

  module_function

  # Monday 00:00 in Sofia, which is when every board resets.
  def week_start(at = nil)
    Time.use_zone(ZONE) { (at || Time.current).in_time_zone.beginning_of_week }
  end

  # The finish line: the next Monday 00:00, shown as Sunday 23:59.
  def week_end(at = nil) = week_start(at) + WEEK

  # How much of the week has run, 0 to 1 — where today's line is drawn.
  def elapsed(at = nil)
    at ||= Time.current
    ((at - week_start(at)) / WEEK).clamp(0.0, 1.0)
  end

  # What the week starting at `from` is raced on: steps from Steps::START,
  # XP before it.
  def ledger(from = week_start) = steps?(from) ? StepEvent : XpEvent
  def steps?(from = week_start) = Steps.live?(from)

  # Everybody on the board, ranked by the week's points (some or none).
  def global(from: week_start, to: nil)
    weekly_points(User.on_leaderboard.to_a, ledger: ledger(from), from: from, to: to)
  end

  # The board as shown: only those with points, ranked among themselves.
  def standings(from: week_start, to: nil)
    global(from: from, to: to).select { |entry| entry.points.positive? }
  end

  # The week's XP, whatever the board is raced on — the friends' leagues
  # break their ties on it.
  def weekly_xp(users, from: week_start, to: nil) = weekly_points(users, ledger: XpEvent, from: from, to: to)

  def weekly_points(users, ledger:, from:, to: nil)
    totals = ledger.where(user: users, created_at: from...to).group(:user_id).sum(:amount)

    entries = users.map { |user| Entry.new(user: user, points: totals.fetch(user.id, 0)) }
    entries.sort_by! { |entry| [ -entry.points, entry.user.name.to_s ] }
    entries.each_with_index { |entry, index| entry.rank = index + 1 }
    entries
  end

  # The student's points this week, on or off the board.
  def points_for(user) = ledger.where(user: user, created_at: week_start..).sum(:amount)

  # Where a student who is not on the board would be with this week's points —
  # what the invitation shows („щеше да си 12.“). Nil with no points yet.
  def would_be_rank(user, standings)
    points = points_for(user)
    return if points.zero?

    standings.count { |entry| entry.points > points } + 1
  end

  # The students an answer just carried this one past (`gained` in the week's
  # points — steps, or XP before Steps::START): on the board,
  # with at least a point, and now behind where they used to be ahead or
  # level. Best first, so the toast names the one just passed. Stamps the new
  # place as seen, so „Днес“ does not announce it a second time.
  def overtaken(user, gained:)
    return unless gained.positive? && user.on_leaderboard?

    from = week_start
    after = points_for(user)
    before = after - gained
    others = ledger(from).where(created_at: from.., user_id: User.on_leaderboard.where.not(id: user.id).select(:id)).group(:user_id)
    passed = others.having("SUM(amount) >= ? AND SUM(amount) < ?", [ before, 1 ].max, after).sum(:amount)
    return if passed.empty?

    rank = others.having("SUM(amount) > ?", after).count.size + 1
    user.update_columns(leaderboard_seen_rank: rank, leaderboard_seen_week: from.to_date)
    names = User.where(id: passed.sort_by { |_, xp| -xp }.map(&:first)).index_by(&:id)
    Pass.new(names: passed.sort_by { |_, xp| -xp }.map { |id, _| names[id].leaderboard_display_name }, rank: rank)
  end

  # Places gained or lost since the student last saw the board this week —
  # on „Днес“ or „Спринт“, whichever comes first. A new week starts from
  # nothing; `stamp: false` (an admin looking) leaves the note for the child.
  def note_change!(user, standings, stamp: true)
    week = week_start.to_date
    entry = standings.find { |candidate| candidate.user.id == user.id }
    return unless entry

    previous = user.leaderboard_seen_week == week ? user.leaderboard_seen_rank : nil
    user.update_columns(leaderboard_seen_rank: entry.rank, leaderboard_seen_week: week) if stamp && previous != entry.rank
    return if previous.nil? || previous == entry.rank

    Change.new(places: previous - entry.rank, rank: entry.rank, ahead: entry.rank > 1 ? standings[entry.rank - 2] : nil)
  end

  # What „Днес“ invites a student who is not on the board with: on a Monday,
  # the new week's pitch (with last week's podium when there is one), shown
  # whatever FeatureVisibility says and even after „Не сега“; any other day
  # the race with a ghost lane for them. Nil when the student is on the
  # board, may not see it yet, said „Не сега“ or there is nothing to show.
  def invitation(user, visibility:, at: nil)
    return unless user.student? && !user.on_leaderboard?

    at ||= Time.current
    # Monday is when everybody starts from zero, so every student hears
    # about it then — a child who has not met the Sprint yet and one who
    # said „Не сега“ alike (asked for by the owner, 2026-12-05) — with last
    # week's podium when there is one.
    if monday?(at)
      podium = Award.medals.where(game: LeaderboardAwards::GAME, period_start: (week_start(at) - WEEK).to_date).
        includes(:user).order(:tier).select { |medal| medal.user.on_leaderboard? }
      return [ :monday, podium ]
    end
    return unless visibility.presented?(:leaderboards)
    return if user.leaderboard_invite_dismissed_at && user.leaderboard_invite_dismissed_at > INVITE_PAUSE.ago

    standings = self.standings
    standings.any? ? [ :race, standings ] : nil
  end

  def monday?(at = nil) = Time.use_zone(ZONE) { (at || Time.current).in_time_zone.monday? }

  # The parent's Monday card on „Семейство“: the children who are not in the
  # Sprint, or nil when there is nothing to say (not a Monday, every child in,
  # or the parent said „Не сега“ today).
  def pitch_children_for(parent, at: nil)
    at ||= Time.current
    return unless monday?(at)
    return if parent.leaderboard_invite_dismissed_at && parent.leaderboard_invite_dismissed_at > PARENT_PITCH_PAUSE.ago(at)

    children = parent.children.where(role: :student).order(:name).reject(&:on_leaderboard?)
    children.presence
  end

  # About how many correct answers a number of points is for this student:
  # their own average per answer over two weeks, so the call to action speaks
  # in problems rather than points. An answer pays its XP in steps, so the XP
  # average stands in until there are steps to average.
  def answers_for(user, points)
    recent = { reason: "answer", created_at: 14.days.ago.. }
    average = (steps? && user.step_events.where(recent).exists? ? user.step_events : user.xp_events).where(recent).average(:amount).to_f
    average = 10.0 if average < 1
    [ (points / average).ceil, 1 ].max
  end

  # The week's points as words: „120 крачки“, or „120 XP“ before steps.
  def unit_key(from = week_start) = steps?(from) ? "steps.count" : "steps.xp_count"
end
