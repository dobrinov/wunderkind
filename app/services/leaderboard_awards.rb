# The weekly board's medals and cups. When a week ends its first three get a
# gold, silver and bronze medal (Award), with the numbers that say what each
# was for; every GOLDS_PER_CUP gold medals not yet in a cup make one. Only gold
# counts towards a cup — ten weeks in first place, not ten weeks on a podium.
#
# Paid out on read, not by a scheduler: `settle!` runs on „Днес“, „Спринт“
# and „Награди“, costs one query once a week is done, and is made idempotent by
# AwardSettlement's unique row, so two requests racing on Monday morning pay
# once. It settles every finished week since FIRST_WEEK that nobody has, so a
# quiet Monday loses nothing; weeks before the medals existed are never paid.
module LeaderboardAwards
  GAME = "weekly_leaderboard"
  MEDALS = 3
  GOLDS_PER_CUP = 10
  # The first week the medals were announced on the board.
  FIRST_WEEK = Date.new(2026, 11, 30)
  # How far back a settle looks for a week nobody paid.
  LOOKBACK_WEEKS = 4

  module_function

  def settle!(at: nil)
    current = Leaderboards.week_start(at)
    weeks = (1..LOOKBACK_WEEKS).map { |back| (current - back.weeks).to_date }.select { |week| week >= FIRST_WEEK }
    return if weeks.empty?

    done = AwardSettlement.where(game: GAME, period_start: weeks).pluck(:period_start)
    (weeks - done).sort.each { |week| settle_week!(week) }
  end

  def settle_week!(week)
    Award.transaction(requires_new: true) do
      AwardSettlement.create!(game: GAME, period_start: week)
      start = Time.use_zone(Leaderboards::ZONE) { Time.zone.local(week.year, week.month, week.day) }
      standings = Leaderboards.standings(from: start, to: start + Leaderboards::WEEK)
      standings.first(MEDALS).each do |entry|
        medal = entry.user.awards.create!(
          game: GAME, kind: "medal", tier: entry.rank, place: entry.rank,
          period_start: week, period_end: week + 6, participants: standings.size,
          **(Leaderboards.steps?(start) ? { steps: entry.points } : { xp: entry.points })
        )
        make_cup!(entry.user) if medal.gold?
      end
    end
  rescue ActiveRecord::RecordNotUnique
    # Another request settled this week first.
    nil
  end

  def make_cup!(user)
    loose = user.awards.gold.where(game: GAME, cup_id: nil).order(:period_start).to_a
    return if loose.size < GOLDS_PER_CUP

    golds = loose.first(GOLDS_PER_CUP)
    cup = user.awards.create!(
      game: GAME, kind: "cup", number: user.awards.cups.where(game: GAME).count + 1,
      period_start: golds.first.period_start, period_end: golds.last.period_end
    )
    Award.where(id: golds.map(&:id)).update_all(cup_id: cup.id)
    cup
  end

  # Gold medals towards the next cup.
  def loose_golds(user) = user.awards.gold.where(game: GAME, cup_id: nil).count

  # What is waiting to be celebrated, best first: a cup outranks the medal
  # that made it. Nil when there is nothing.
  def to_celebrate(user)
    waiting = user.awards.where(game: GAME).uncelebrated.to_a
    return if waiting.empty?

    [ waiting.select(&:cup?).max_by(&:number), waiting.select(&:medal?).max_by(&:period_start) ].compact.first.then do |headline|
      [ headline, waiting ]
    end
  end
end
