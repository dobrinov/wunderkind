# Measuring a goal, and paying out when it is met.
#
# Nothing about progress is stored. A goal is a question asked of
# `user_answers` — "how many days last week did this child practise fifteen
# minutes" — and it is asked fresh every time anybody looks, exactly the way
# PracticeHistory is. The only rows written are the awards, and those are
# written because a promise that was kept has to survive the goal being edited
# afterwards.
#
# Paying out happens on read rather than on answer. The moment a child finishes
# a session they land back on the home page, which is where the card saying they
# have earned something lives — a better moment for it than the feedback screen
# of whichever problem happened to tip the total, and it keeps AnswerSubmission
# out of this entirely. `refresh!` is idempotent: the unique index on
# (goal_id, period_start) is what makes a second look cost nothing.
module Goals
  # How far back a refresh will look for periods nobody ever collected. A
  # parent who has not opened the app in two months should still find the weeks
  # their child earned; a goal running since spring should not make every page
  # view walk the year.
  BACKFILL_DAYS = 70

  # A share of right answers means nothing over three problems: 3 of 3 is not
  # a child who has mastered anything. Until this many measured answers the
  # accuracy condition waits, and says so.
  MIN_ACCURACY_ANSWERS = 20

  # How one condition of a goal stands in one period. `key` is :days, :total
  # or :accuracy; for accuracy `done` is the per cent so far and `answered`
  # the measured answers it rests on.
  Check = Struct.new(:key, :done, :target, :answered, keyword_init: true) do
    def accuracy? = key == :accuracy
    def waiting? = accuracy? && answered.to_i < MIN_ACCURACY_ANSWERS
    def complete? = !waiting? && done >= target
    def fraction = target.positive? ? [ done.to_f / target, 1.0 ].min : 0.0
    def percent = (fraction * 100).round
  end

  # A goal's standing in one period: every condition, all of which must hold.
  # `done`/`target`/`percent` are the main one's — the bar every screen draws —
  # and `complete?` is the whole goal's, so a bar can be full while the goal
  # still waits on its accuracy, which the screens then say.
  Progress = Struct.new(:checks) do
    def headline = checks.find { |check| !check.accuracy? } || checks.first
    def done = headline.done
    def target = headline.target
    def fraction = headline.fraction
    def percent = headline.percent
    def complete? = checks.all?(&:complete?)
    def accuracy = checks.find(&:accuracy?)
  end

  # One query's worth of a child's daily numbers, so a refresh that has to
  # evaluate ten periods still only asks once. Mirrors PracticeHistory#tally,
  # and groups in Ruby for the same reason: the window is small, and a DATE()
  # cast would have to carry the app's zone into SQL to agree with Time.zone.
  #
  # Effort (minutes, problems, correct) counts every attempted answer, a
  # mistakes session included; the accuracy condition reads only the measured
  # ones, so a child redoing yesterday's mistakes is not marked down for them.
  # With `parent_assignment_id` only the sessions of that assignment count.
  class Tally
    Day = Struct.new(:minutes, :problems, :correct, :measured, :measured_correct)
    # pluck reads the joined column through the enum, so these are names.
    UNMEASURED = Assignment::UNMEASURED_KINDS

    def initialize(child, from, to, parent_assignment_id: nil)
      scope = child.user_answers.attempted.joins(assignment_question: :assignment).
        where(created_at: from.beginning_of_day..to.end_of_day)
      scope = scope.where(assignments: { parent_assignment_id: parent_assignment_id }) if parent_assignment_id

      @days = scope.pluck(:created_at, :correct, :duration_ms, "assignments.kind").
        each_with_object({}) do |(created_at, correct, duration_ms, kind), acc|
          day = acc[created_at.in_time_zone.to_date] ||= Day.new(0.0, 0, 0, 0, 0)
          day.minutes += duration_ms.to_i / 60_000.0
          day.problems += 1
          day.correct += 1 if correct
          next if UNMEASURED.include?(kind.to_s)

          day.measured += 1
          day.measured_correct += 1 if correct
        end
    end

    def on(date) = @days[date] || Day.new(0.0, 0, 0, 0, 0)

    # Nothing done yet — the form's preview of a goal not yet set.
    def self.blank = allocate.tap { |tally| tally.instance_variable_set(:@days, {}) }
  end

  module_function

  # The periods of this goal that have begun, newest first — the current one
  # and however many finished ones are still inside BACKFILL_DAYS.
  def periods(goal, today: Time.zone.today)
    return [] if goal.starts_on > today

    case goal.period
    when "once" then [ [ goal.starts_on, goal.ends_on ] ]
    else walk_periods(goal, today)
    end
  end

  def current_period(goal, today: Time.zone.today)
    periods(goal, today: today).find { |(_, finish)| finish >= today } || periods(goal, today: today).first
  end

  def period_length(goal)
    case goal.period
    when "week" then 7
    when "month" then 31
    else goal.ends_on && goal.starts_on ? (goal.ends_on - goal.starts_on).to_i + 1 : nil
    end
  end

  # How `period` stands, condition by condition. Days before today count;
  # today counts as far as it has gone.
  def progress(goal, period, tally, today: Time.zone.today)
    start, finish = period
    days = (start..finish).select { |date| date <= today }
    conditions = goal.conditions
    checks = []

    if conditions.days
      bars = conditions.day_bars
      done = days.count { |date| bars.all? { |metric, bar| value_on(metric, tally, date) >= bar } }
      checks << Check.new(key: :days, done: done, target: target_for(goal, period, conditions.days["count"], days: true))
    end
    if conditions.total
      metric, amount = conditions.total.first
      done = days.sum { |date| value_on(metric, tally, date) }.floor
      checks << Check.new(key: :total, done: done, target: target_for(goal, period, amount, days: false))
    end
    if conditions.accuracy
      answered = days.sum { |date| tally.on(date).measured }
      correct = days.sum { |date| tally.on(date).measured_correct }
      percent = answered.positive? ? (correct * 100.0 / answered).floor : 0
      checks << Check.new(key: :accuracy, done: percent, target: conditions.accuracy, answered: answered)
    end

    Progress.new(checks)
  end

  # The target of one period. A weekly or monthly goal set midway starts with
  # a shorter period — Thursday to Sunday, the 30th to the 31st — and asking
  # the full week of it was a goal the child could see was lost the moment it
  # appeared (5 days wanted, 4 left). That first period asks for its share: a
  # count of days never more than the days it has, a total in proportion.
  def target_for(goal, period, full_target = nil, days: goal.daily?)
    full_target ||= goal.target
    return full_target if goal.once?

    start, finish = period
    full_start = period_start_for(goal, start)
    return full_target if start == full_start

    length = (finish - start).to_i + 1
    full_length = (period_finish_for(goal, full_start) - full_start).to_i + 1
    if days
      [ full_target, length ].min
    else
      [ (full_target * length.to_f / full_length).ceil, 1 ].max
    end
  end

  def value_on(metric, tally, date)
    tally.on(date).public_send(metric)
  end

  # Pays out every period this child has completed and not yet been paid for,
  # across all their active goals. Safe to call on any read.
  def refresh!(child, today: Time.zone.today)
    goals = Goal.active.where(child: child).to_a
    return [] if goals.empty?

    tallies = tallies_for(child, goals, today)

    goals.flat_map { |goal| award_completed(goal, tallies[goal.parent_assignment_id], today) }
  end

  # One Tally per scope the goals use: all practice, or one assignment's.
  def tallies_for(child, goals, today)
    goals.map(&:parent_assignment_id).uniq.index_with do |assignment_id|
      Tally.new(child, today - BACKFILL_DAYS, today, parent_assignment_id: assignment_id)
    end
  end

  def award_completed(goal, tally, today)
    paid = goal.awards.pluck(:period_start)

    periods(goal, today: today).filter_map do |period|
      start, finish = period
      next if paid.include?(start)
      next unless progress(goal, period, tally, today: today).complete?

      create_award(goal, start, finish)
    end
  end

  # The unique index is the real guard: two tabs open on the same child would
  # otherwise both see a finished period and both pay for it.
  def create_award(goal, start, finish)
    goal.awards.create!(period_start: start, period_end: finish, reward: goal.reward, earned_at: Time.current)
  rescue ActiveRecord::RecordNotUnique
    nil
  end

  # Everything a screen needs about one goal: the period in play and how far
  # through it the child is.
  Standing = Struct.new(:goal, :period, :progress, keyword_init: true)

  def standings(child, today: Time.zone.today)
    goals = Goal.active.where(child: child).includes(:parent, :parent_assignment).order(:created_at).to_a
    return [] if goals.empty?

    tallies = tallies_for(child, goals, today)

    goals.filter_map do |goal|
      period = current_period(goal, today: today)
      next if period.nil?

      Standing.new(goal: goal, period: period, progress: progress(goal, period, tallies[goal.parent_assignment_id], today: today))
    end
  end

  # How the period of an award went — the numbers its celebration shows.
  def result_for(award)
    goal = award.goal
    tally = Tally.new(goal.child, award.period_start, award.period_end, parent_assignment_id: goal.parent_assignment_id)
    progress(goal, [ award.period_start, award.period_end ], tally, today: award.period_end)
  end

  # „Последните 4 седмици щеше да я спечели 2 пъти“: the goal as it is being
  # written, measured against the child's last whole weeks or months, so a
  # parent can see a goal nobody could win — or one already won without
  # trying — before promising it. Only for a goal over all practice and a
  # repeating period; nil otherwise.
  HINDSIGHT = { "week" => 4, "month" => 2 }.freeze

  def hindsight(goal, child, today: Time.zone.today)
    count = HINDSIGHT[goal.period]
    return if count.nil? || goal.parent_assignment_id || !goal.conditions.effort?

    periods = []
    finish = period_start_for(goal, today) - 1
    count.times do
      start = period_start_for(goal, finish)
      periods << [ start, finish ]
      finish = start - 1
    end

    tally = Tally.new(child, periods.last.first, periods.first.last)
    probe = goal.dup.tap { |copy| copy.starts_on = periods.last.first }
    won = periods.count { |period| progress(probe, period, tally, today: period.last).complete? }
    [ won, count ]
  end

  # Weeks start on Monday and months on the 1st — a goal's week has to be the
  # week a family talks about, not a rolling seven days from whenever the
  # parent happened to set it up.
  def walk_periods(goal, today)
    first = [ goal.starts_on, today - BACKFILL_DAYS ].max
    cursor = period_start_for(goal, first)
    result = []

    while cursor <= today
      finish = period_finish_for(goal, cursor)
      result << [ [ cursor, goal.starts_on ].max, finish ]
      cursor = finish + 1
    end

    result.reverse
  end

  def period_start_for(goal, date)
    goal.week? ? date.beginning_of_week : date.beginning_of_month
  end

  def period_finish_for(goal, start)
    goal.week? ? start.end_of_week : start.end_of_month
  end
end
