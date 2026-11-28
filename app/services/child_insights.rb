# What „Преглед" on a child's page tells a parent: how the week went, how
# each exercise is going against the three weeks before, and — only if they
# want to steer — a few ideas, each of which becomes an assignment or a goal
# in one tap. Also whether the child runs on Wunderkind alone („Автоматично")
# or with something a parent added, and what that is.
#
# Exercises rather than topics, because they are what a parent can act on:
# „Изваждане със заемане" opens „Нова задача" with it ticked, where a topic
# like „Събиране и изваждане" holds both 2 + 3 and 504 − 278. Read from
# measured answers (Exercises.recent_results), so a mistakes session does not
# flatter a share. Nothing is stored; it is asked afresh on each visit.
class ChildInsights
  WINDOW_DAYS = 21
  MIN_ANSWERS = 6
  # How far a share has to move over a window to count as moving.
  STEADY = 4
  SHOWN = 6

  Trend = Data.define(:exercise, :answered, :correct, :before_answered, :before_correct) do
    def accuracy = (correct * 100.0 / answered).round
    def before_accuracy = before_answered >= MIN_ANSWERS ? (before_correct * 100.0 / before_answered).round : nil
    def delta = before_accuracy && accuracy - before_accuracy
    def rising? = delta.present? && delta >= STEADY
    def falling? = delta.present? && delta <= -STEADY
    def steady? = delta.present? && delta.abs < STEADY
  end

  # One suggestion: `kind` is :weak, :steady or :goal; `exercise` for the two
  # that become an assignment.
  Idea = Data.define(:kind, :exercise, :trend)

  attr_reader :child

  def initialize(child, today: Time.zone.today)
    @child = child
    @today = today
  end

  # This week, Monday to today, from PracticeHistory's days.
  def week = @week ||= PracticeHistory.new(child, weeks: 1, today: @today).week
  def week_days_practised = week.count { |day| day.count.positive? }
  def week_problems = week.sum(&:count)
  def week_minutes = (week.sum { |day| day.duration_ms.to_i } / 60_000.0).round

  def week_accuracy
    graded = week.sum { |day| day.count - day.skipped.to_i }
    graded.positive? ? (week.sum(&:correct) * 100.0 / graded).round : nil
  end

  def streak = Streaks.current(child, on: @today)

  # The exercises the child has played enough lately to say anything about,
  # the most played first.
  def trends
    @trends ||= begin
      now = Exercises.recent_results(child, since: (@today - WINDOW_DAYS).beginning_of_day)
      before = Exercises.recent_results(child, since: (@today - 2 * WINDOW_DAYS).beginning_of_day,
                                               before: (@today - WINDOW_DAYS).beginning_of_day)
      Exercises.all.filter_map { |exercise| trend_for(exercise, now, before) }.
        sort_by { |trend| -trend.answered }.first(SHOWN)
    end
  end

  # The one worth a sentence in the week's summary: the biggest climb.
  def best_climb = trends.select(&:rising?).max_by(&:delta)

  # Up to three, in the order a parent would act on them: a weak spot, one
  # that is not moving, and a goal for a child who keeps missing days — each
  # only when nothing the parent set already covers it.
  def ideas
    @ideas ||= begin
      covered = covered_exercises
      open = trends.reject { |trend| covered.include?(trend.exercise.slug) }
      weak = open.select { |trend| trend.accuracy < 70 }.min_by(&:accuracy)
      steady = (open - [ weak ]).select { |trend| trend.steady? && trend.accuracy < 80 }.min_by(&:accuracy)

      list = []
      list << Idea.new(kind: :weak, exercise: weak.exercise, trend: weak) if weak
      list << Idea.new(kind: :steady, exercise: steady.exercise, trend: steady) if steady
      list << Idea.new(kind: :goal, exercise: nil, trend: nil) if goal_would_help?
      list
    end
  end

  # What a parent has added on top of Wunderkind's own sessions.
  def focus = @focus ||= PracticeFocuses.current(child).then { |focus| focus if focus&.active? }
  def assignments = @assignments ||= child.parent_assignments.active.order(:created_at).to_a.reject(&:finished?)
  def standings = @standings ||= Goals.standings(child, today: @today)

  def automatic? = focus.nil? && assignments.empty? && standings.empty?

  # The topic Wunderkind brings back on its own, for „Връща слабите места".
  def weak_topic = TopicPractice.weakest(child).first

  private

  def trend_for(exercise, now, before)
    answered, correct = sum_families(exercise, now)
    return if answered < MIN_ANSWERS

    before_answered, before_correct = sum_families(exercise, before)
    Trend.new(exercise:, answered:, correct:, before_answered:, before_correct:)
  end

  def sum_families(exercise, results)
    exercise.families.each_with_object([ 0, 0 ]) do |family, sum|
      answered, correct = results[family]
      sum[0] += answered.to_i
      sum[1] += correct.to_i
    end
  end

  def covered_exercises = assignments.flat_map(&:exercises)

  # A child who practised on fewer than four days in each of the last two
  # whole weeks, with no goal running: a reward is what a parent has that
  # Wunderkind does not.
  def goal_would_help?
    return false if standings.any?

    history = PracticeHistory.new(child, weeks: 3, today: @today)
    weeks = history.days.reject { |day| day.date >= @today.beginning_of_week }.group_by { |day| day.date.beginning_of_week }
    weeks.size >= 2 && weeks.values.last(2).all? { |days| days.count { |day| day.count.positive? }.between?(1, 3) }
  end
end
