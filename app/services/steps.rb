# Steps („крачки“) — what the Sprint (Leaderboards) is raced on from START —
# and fatigue („умора“), which decides how many an answer pays.
#
# The board used to be raced on XP, and XP has no ceiling: a child with two
# free hours a day ran away with the week. A daily allowance of energy came
# next (30 ⚡, then a quarter), and it capped the leaders and the children
# behind them alike: by evening nobody could catch anybody, and the ones behind
# gave up. Fatigue replaced it on 2026-12-09 (the owner's design):
#
# - Every answer tires: it adds FATIGUE_PER_ANSWER, right or wrong, in practice
#   and in a duel alike, so guessing costs as much as solving.
# - Fatigue drains while the student rests, one point every
#   RECOVERY_PER_POINT, so a long sitting tires and a break restores.
# - How tired the student is when they answer sets the share of the answer's
#   steps (LEVELS): full strength, winded, tired. At FATIGUE_MAX the student is
#   exhausted: answers pay nothing until fatigue has drained to RECOVERED,
#   which takes an hour of rest (the owner's number). Answering on while
#   exhausted keeps the student exhausted, which is the point: the Sprint asks
#   for a pause, practice itself goes on as always, XP, streaks and goals
#   included.
# - A wrong answer pays no steps (it still pays its attempt XP).
# - A quick correct answer pays up to SPEED_BONUS_MAX more, measured against
#   the student's own usual time for the topic (speed_bonus), only at full
#   strength or winded, never under SPEED_FLOOR_MS (guesses), never with a
#   hint and never in a mistakes session.
#
# Being behind earns nothing extra: one rule for every racer (the owner,
# 2026-12-09). What it changes is that a child behind can come back after a
# rest and race again the same day.
#
# Every activity that pays steps has a rule in RULES. An answer (`tires`)
# records a step event whether it paid or not, with `energy` holding the
# fatigue it added — the column kept its name from the energy days, since
# renaming it would break the release still serving during a deploy — so the
# ledger alone says how tired a student is. A bonus (finishing a session, a
# duel's result) adds no fatigue, is paid at the student's current share, and
# only when what it is a bonus for paid steps (paid?): a session answered
# wholly wrong or wholly exhausted pays no bonus. A regrade pays what the
# answer should have paid, when it was an answer the Sprint counted.
module Steps
  # The first week raced on steps, Monday 7 December 2026. Before it nothing is
  # earned or shown, and the board stays on XP (Leaderboards.ledger).
  START = Date.new(2026, 12, 7)

  FATIGUE_PER_ANSWER = 1
  RECOVERY_PER_POINT = 3.minutes
  FATIGUE_MAX = 35
  # Exhaustion lasts until fatigue drains this low: (35 - 15) × 3 min = 1 hour.
  RECOVERED = 15
  # How tired, and the share of steps a correct answer pays, by fatigue up to
  # and including `upto`.
  Level = Struct.new(:key, :upto, :rate, keyword_init: true)
  LEVELS = [
    Level.new(key: :fresh, upto: RECOVERED, rate: 1.0),
    Level.new(key: :winded, upto: 25, rate: 0.6),
    Level.new(key: :tired, upto: FATIGUE_MAX, rate: 0.3)
  ].freeze
  EXHAUSTED = Level.new(key: :exhausted, upto: FATIGUE_MAX, rate: 0.0)
  # Older answers cannot matter: fatigue drains from its maximum to zero in
  # FATIGUE_MAX × RECOVERY_PER_POINT (1h45).
  LOOKBACK = 6.hours

  SPEED_BONUS_MAX = 0.5
  SPEED_FLOOR_MS = 5_000
  SPEED_LEVELS = %i[fresh winded].freeze
  # The usual time is the median of the student's last SPEED_SAMPLE correct
  # answers in the topic, and there is no bonus until there are SPEED_MIN_SAMPLES.
  SPEED_SAMPLE = 30
  SPEED_MIN_SAMPLES = 5

  Rule = Struct.new(:tires, keyword_init: true)
  RULES = {
    # An answer in any practice session, mistakes and mock exams included.
    "answer" => Rule.new(tires: true),
    # An answer in a duel.
    "challenge_answer" => Rule.new(tires: true),
    # Bonuses for what paid steps.
    "session_completed" => Rule.new(tires: false),
    "challenge_won" => Rule.new(tires: false),
    "challenge_drawn" => Rule.new(tires: false),
    "challenge_played" => Rule.new(tires: false),
    # A wrongly graded answer put right: what it should have paid.
    "regrade" => Rule.new(tires: false)
  }.freeze

  # How tired a student is at a moment: the fatigue points, the level they
  # fall in, and when the student is back at full strength if they rest.
  State = Struct.new(:points, :exhausted, :at, keyword_init: true) do
    def level
      return EXHAUSTED if exhausted

      LEVELS.find { |level| points <= level.upto } || LEVELS.last
    end

    def key = level.key
    def rate = level.rate
    def exhausted? = exhausted
    def fresh? = key == :fresh
    def speed_bonus? = SPEED_LEVELS.include?(key)

    # When resting from `at` brings the student back to full strength; nil when
    # they are there already.
    def rested_at
      return nil if points <= RECOVERED && !exhausted

      at + ((points - RECOVERED) * RECOVERY_PER_POINT).ceil
    end

    # The share of the meter that is filled, 0-100.
    def percent = (points / FATIGUE_MAX * 100).clamp(0, 100).round
  end

  module_function

  def live?(at = nil) = Leaderboards.week_start(at).to_date >= START

  # Fatigue replayed from the answers of the last LOOKBACK: each one drains
  # what the rest before it allowed, then adds its own.
  def fatigue(user, at: nil)
    at ||= Time.current
    times = user.step_events.where(created_at: (at - LOOKBACK)..at).where("energy > 0").order(:created_at).pluck(:created_at, :energy)
    replay(times, at: at)
  end

  def replay(events, at:)
    points = 0.0
    exhausted = false
    last = nil
    events.each do |time, added|
      points, exhausted = rest(points, exhausted, last ? time - last : 0)
      points = [ points + added, FATIGUE_MAX ].min
      exhausted ||= points >= FATIGUE_MAX
      last = time
    end
    points, exhausted = rest(points, exhausted, last ? at - last : 0)
    State.new(points: points, exhausted: exhausted, at: at)
  end

  def rest(points, exhausted, seconds)
    points = [ points - seconds / RECOVERY_PER_POINT.to_f, 0.0 ].max
    [ points, exhausted && points > RECOVERED ]
  end

  # Pays the steps `reason` is worth for `xp` XP; returns the steps (0 when
  # nothing was paid). An answer records its fatigue whatever it pays, and is
  # paid only when correct, at the share the student's fatigue allows, plus
  # any speed bonus.
  def earn!(user, reason:, xp:, source:, correct: true, speed: 0.0)
    rule = RULES[reason]
    return 0 unless rule && live?

    state = fatigue(user)
    if rule.tires
      amount = correct ? (xp * state.rate * (1 + (state.speed_bonus? ? speed : 0))).round : 0
      user.step_events.create!(amount: amount, energy: FATIGUE_PER_ANSWER, reason: reason, source: source)
      return amount
    end

    return 0 unless xp.positive? && paid?(user, source)

    amount = reason == "regrade" ? xp : (xp * state.rate).round
    return 0 unless amount.positive?

    user.step_events.create!(amount: amount, energy: 0, reason: reason, source: source)
    amount
  end

  # Whether what a bonus is for paid steps: a session or duel whose answers
  # paid some, or, for a regrade, an answer the Sprint counted at all (a wrong
  # one paid nothing, which is what is being put right).
  def paid?(user, source)
    scope = user.step_events
    case source
    when Assignment
      scope.where("amount > 0").where(source_type: "UserAnswer", source_id: source.user_answers.select(:id)).exists?
    when Challenge
      answers = ChallengeAnswer.joins(:challenge_participant).
        where(challenge_participants: { challenge_id: source.id, user_id: user.id })
      scope.where("amount > 0").where(source_type: "ChallengeAnswer", source_id: answers.select(:id)).exists?
    when UserAnswer, ChallengeAnswer
      scope.where(source: source, reason: %w[answer challenge_answer]).exists?
    else
      false
    end
  end

  # The speed bonus a correct practice answer earns, as a share (0 to
  # SPEED_BONUS_MAX): how much faster than the student's usual time for the
  # topic it was. Half the usual time earns the whole bonus.
  def speed_bonus(user, topic_ids:, duration_ms:)
    return 0.0 if duration_ms.nil? || duration_ms < SPEED_FLOOR_MS || topic_ids.empty?

    usual = usual_ms(user, topic_ids)
    return 0.0 if usual.nil?

    (1 - duration_ms.to_f / usual).clamp(0.0, SPEED_BONUS_MAX).round(2)
  end

  # The median time of the student's recent correct answers in these topics.
  def usual_ms(user, topic_ids)
    times = user.user_answers.where(correct: true, skipped: false).where.not(duration_ms: nil).
      joins(assignment_question: { question: :topics }).where(topics: { id: topic_ids }).
      order(created_at: :desc).limit(SPEED_SAMPLE).pluck(:duration_ms)
    return nil if times.size < SPEED_MIN_SAMPLES

    times.sort[times.size / 2]
  end

  # What a practice session paid in steps: its answers and the bonus for
  # finishing it, read off the ledger like Assignment#xp_earned.
  def for_assignment(assignment)
    StepEvent.where(user_id: assignment.user_id).
      where(source_type: "UserAnswer", source_id: assignment.user_answers.select(:id)).
      or(StepEvent.where(user_id: assignment.user_id, source_type: "Assignment", source_id: assignment.id)).
      sum(:amount)
  end

  # What one player's duel paid in steps.
  def for_participant(participant)
    StepEvent.where(user_id: participant.user_id).
      where(source_type: "ChallengeAnswer", source_id: participant.challenge_answers.select(:id)).
      or(StepEvent.where(user_id: participant.user_id, source_type: "Challenge", source_id: participant.challenge_id)).
      sum(:amount)
  end
end
