# Drawing the weekly board as a race (leaderboards/_race) and its medals.
module LeaderboardsHelper
  # Opponents' colours, picked by user id so a runner keeps its colour from
  # page to page. Never indigo: that is the student's own runner.
  RUNNER_TINTS = %w[#0d9488 #db2777 #0284c7 #ea580c #7c3aed #475569].freeze
  # gold, silver, bronze: face, edge, the number's ink.
  MEDAL_COLOURS = {
    1 => %w[#fbbf24 #b45309 #92400e],
    2 => %w[#e5e5ef #666680 #3b3b55],
    3 => %w[#e8b77a #9a5a1c #6b3d10]
  }.freeze

  # A number of the week's points in their unit: „120 крачки“, or „120 XP“
  # for a week raced before steps (Leaderboards.unit_key).
  def board_points(count, from: Leaderboards.week_start) = points_text(Leaderboards.unit_key(from), count)

  # „1 105 крачки“: the count for the plural, the number spaced in thousands.
  def points_text(key, count) = t(key, count: count, n: number_with_delimiter(count, delimiter: " "))

  # The unit alone, for a table whose numbers stand in their own column.
  def board_unit(count) = Leaderboards.steps? ? t("steps.unit", count: count) : "XP"

  def runner_tint(user) = RUNNER_TINTS[user.id % RUNNER_TINTS.size]

  def runner_kind(lane)
    if lane.leader then lane.me ? :leader_me : :leader
    else lane.me ? :me : :other
    end
  end

  # Where a runner `size` px wide stands for a position in percent: its front
  # foot on the line, never off either end of the track.
  def race_at(percent, size)
    "calc(#{percent}% - #{(size * percent / 100.0).round(1)}px)"
  end

  # The front of that runner — where the gap line and the target flag start.
  def race_front(percent, size, extra = 0)
    "calc(#{percent}% + #{(size * (1 - percent / 100.0) + extra).round(1)}px)"
  end

  # Only the student's own lane is highlighted: gold, silver or bronze on the
  # podium, indigo anywhere else.
  def race_lane_class(lane)
    return "race-lane" unless lane.me

    metal = { 1 => "is-gold", 2 => "is-silver", 3 => "is-bronze" }[lane.rank]
    [ "race-lane", "is-me", metal ].compact.join(" ")
  end

  # Days and hours to the finish, „4 дни 5 ч“.
  def race_countdown(at = Time.current)
    left = (Leaderboards.week_end(at) - at).to_i
    days, rest = left.divmod(1.day)
    hours = rest / 1.hour
    days.positive? ? t("leaderboard_page.countdown_days", days: days, hours: hours) : t("leaderboard_page.countdown_hours", hours: hours, minutes: (rest % 1.hour) / 60)
  end

  # „30 ноем – 6 дек“ for a week (or any span) of dates.
  def award_span(from, to)
    "#{l(from, format: :short)} – #{l(to, format: :short)}"
  end

  # What a medal was for, in a sentence a child can recall it by.
  def award_description(award)
    if award.cup?
      t("awards.cup_description", count: LeaderboardAwards::GOLDS_PER_CUP, span: award_span(award.period_start, award.period_end),
        year: award.period_end.year, given: l(award.period_end + 1, format: :short))
    else
      t("awards.medal_description", span: award_span(award.period_start, award.period_end), year: award.period_end.year,
        place: award.place, of: award.participants,
        points: award.steps ? points_text("steps.count", award.steps) : points_text("steps.xp_count", award.xp.to_i))
    end
  end

  def award_title(award)
    award.cup? ? t("awards.cup_title", number: award.number) : t("awards.medal_title.#{award.tier}", week: award.period_start.cweek)
  end
end
