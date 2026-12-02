# The weekly board — „Класация на седмицата“. A query over the append-only
# xp_events, never separate state, drawn as a race (Leaderboards::Race): the
# track runs from Monday 00:00 to Sunday 23:59 in Sofia, the leader stands on
# today's line and everybody else sits behind in proportion to their XP.
#
# Who is on it is the student's choice (User#leaderboard_name, the join page —
# LeaderboardJoinsController); only those with points this week are ranked,
# among themselves. The top three of a finished week get medals
# (LeaderboardAwards).
module Leaderboards
  Entry = Struct.new(:user, :xp, :rank, keyword_init: true)
  # A place gained or lost since the student last looked (#note_change!).
  Change = Struct.new(:places, :rank, :ahead, keyword_init: true) do
    def gained? = places.positive?
  end
  # The board places the student just ran past on a correct answer (#overtaken).
  Pass = Struct.new(:names, :rank, keyword_init: true)

  ZONE = "Europe/Sofia"
  WEEK = 7.days
  # „Не сега“ on the invitation keeps it away this long (the Monday podium
  # card still shows).
  INVITE_PAUSE = 14.days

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

  # Everybody on the board, ranked by the week's XP (points or none).
  def global(from: week_start, to: nil)
    weekly_xp(User.on_leaderboard.to_a, from: from, to: to)
  end

  # The board as shown: only those with points, ranked among themselves.
  def standings(from: week_start, to: nil)
    global(from: from, to: to).select { |entry| entry.xp.positive? }
  end

  def weekly_xp(users, from: Time.current.beginning_of_week, to: nil)
    totals = XpEvent.where(user: users, created_at: from...to).group(:user_id).sum(:amount)

    entries = users.map { |user| Entry.new(user: user, xp: totals.fetch(user.id, 0)) }
    entries.sort_by! { |entry| [ -entry.xp, entry.user.name.to_s ] }
    entries.each_with_index { |entry, index| entry.rank = index + 1 }
    entries
  end

  # Where a student who is not on the board would be with this week's XP —
  # what the invitation shows („щеше да си 12.“). Nil with no points yet.
  def would_be_rank(user, standings)
    xp = XpEvent.where(user: user, created_at: week_start..).sum(:amount)
    return if xp.zero?

    standings.count { |entry| entry.xp > xp } + 1
  end

  # The students a correct answer just carried this one past: on the board,
  # with at least a point, and now behind where they used to be ahead or
  # level. Best first, so the toast names the one just passed. Stamps the new
  # place as seen, so „Днес“ does not announce it a second time.
  def overtaken(user, gained:)
    return unless gained.positive? && user.on_leaderboard?

    from = week_start
    after = XpEvent.where(user: user, created_at: from..).sum(:amount)
    before = after - gained
    others = XpEvent.where(created_at: from.., user_id: User.on_leaderboard.where.not(id: user.id).select(:id)).group(:user_id)
    passed = others.having("SUM(amount) >= ? AND SUM(amount) < ?", [ before, 1 ].max, after).sum(:amount)
    return if passed.empty?

    rank = others.having("SUM(amount) > ?", after).count.size + 1
    user.update_columns(leaderboard_seen_rank: rank, leaderboard_seen_week: from.to_date)
    names = User.where(id: passed.sort_by { |_, xp| -xp }.map(&:first)).index_by(&:id)
    Pass.new(names: passed.sort_by { |_, xp| -xp }.map { |id, _| names[id].leaderboard_display_name }, rank: rank)
  end

  # Places gained or lost since the student last saw the board this week —
  # on „Днес“ or „Класация“, whichever comes first. A new week starts from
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

  # What „Днес“ invites a student who is not on the board with: the race
  # with a ghost lane for them, or — on a Monday, and even after „Не сега“ —
  # last week's podium. Nil when the student is on the board, may not see it
  # yet (FeatureVisibility) or there is nothing to show.
  def invitation(user, visibility:, at: nil)
    return unless user.student? && !user.on_leaderboard? && visibility.presented?(:leaderboards)

    at ||= Time.current
    paused = user.leaderboard_invite_dismissed_at && user.leaderboard_invite_dismissed_at > INVITE_PAUSE.ago
    if Time.use_zone(ZONE) { at.in_time_zone.monday? }
      podium = Award.medals.where(game: LeaderboardAwards::GAME, period_start: (week_start(at) - WEEK).to_date).
        includes(:user).order(:tier).select { |medal| medal.user.on_leaderboard? }
      return [ :podium, podium ] if podium.any?
    end
    return if paused

    standings = self.standings
    standings.any? ? [ :race, standings ] : nil
  end

  # About how many correct answers a number of XP is for this student: their
  # own average XP per answer over two weeks, so the call to action speaks in
  # problems rather than points.
  def answers_for(user, xp)
    average = user.xp_events.where(reason: "answer", created_at: 14.days.ago..).average(:amount).to_f
    average = 10.0 if average < 1
    [ (xp / average).ceil, 1 ].max
  end
end
