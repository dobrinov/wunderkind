# Steps („крачки“) — what the Sprint (Leaderboards) is raced on from START —
# and the energy („Енергия“ ⚡) that limits them.
#
# The board used to be raced on XP, and XP has no ceiling: a child with two
# free hours a day ran away with the week, and the ones behind stopped looking.
# Steps are paid out of a daily allowance of energy instead. Every answer that
# earns steps spends energy; ENERGY_PER_DAY of it is there each Sofia day,
# refilled at midnight and never banked, so the most a week can be worth is
# seven days of it. What wins a Sprint is coming back every day and doing that
# day's problems well, not sitting longest.
#
# Energy limits the Sprint and nothing else. Once it has run out practice goes
# on exactly as before, XP, streaks, coins and goals included, and an answer
# still moves the student on the board, but tired: it pays TIRED_RATE of its
# steps and spends nothing. A hard stop at the last energy told the students
# who practise most that the rest of their evening did not count (in the first
# week one gave 64 answers after it with nothing to show on the board); a
# quarter still counts, and is too little for a long sitting to run away with
# the week.
#
# Every activity that pays steps has a rule in RULES. An answer (`energy`
# positive) spends energy and pays its XP at the rule's rate, which already
# carries every fairness rule XP has: harder relative to the student pays
# more, a hint halves it, a mistake redone the same day pays half. A bonus
# (`energy` zero) — finishing a session, the end of a duel, a regrade — spends
# nothing, and is paid only when what it is a bonus for spent energy, so a
# finished session with no energy left pays no steps for being finished. A
# reason with no rule (a topic mastered) pays XP only. A new game adds its
# rules here.
#
# Nothing is stored about energy: a day's energy is ENERGY_PER_DAY less what
# that day's step_events spent.
module Steps
  # The first week raced on steps, Monday 7 December 2026. Before it nothing is
  # earned or shown, and the board stays on XP (Leaderboards.ledger).
  START = Date.new(2026, 12, 7)
  ENERGY_PER_DAY = 30
  # What an answer pays, as a share of its steps, once the day's energy is spent.
  TIRED_RATE = 0.25

  Rule = Struct.new(:energy, :rate, keyword_init: true)
  RULES = {
    # An answer in any practice session, mistakes and mock exams included.
    "answer" => Rule.new(energy: 1, rate: 1.0),
    # An answer in a duel.
    "challenge_answer" => Rule.new(energy: 1, rate: 1.0),
    # Bonuses for what spent the energy.
    "session_completed" => Rule.new(energy: 0, rate: 1.0),
    "challenge_won" => Rule.new(energy: 0, rate: 1.0),
    "challenge_drawn" => Rule.new(energy: 0, rate: 1.0),
    "challenge_played" => Rule.new(energy: 0, rate: 1.0),
    # A wrongly graded answer put right: what it should have paid, if it was
    # paid in steps at all.
    "regrade" => Rule.new(energy: 0, rate: 1.0)
  }.freeze

  module_function

  def live?(at = nil) = Leaderboards.week_start(at).to_date >= START

  # Today in Sofia, the span a day's energy is counted over.
  def today(at = nil)
    Time.use_zone(Leaderboards::ZONE) { (at || Time.current).in_time_zone.all_day }
  end

  def energy_spent(user, at: nil) = user.step_events.where(created_at: today(at)).sum(:energy)

  def energy_left(user, at: nil) = [ ENERGY_PER_DAY - energy_spent(user, at: at), 0 ].max

  # Pays the steps `reason` is worth for `xp` XP, spending its energy; returns
  # the steps (0 when nothing was paid).
  def earn!(user, reason:, xp:, source:)
    rule = RULES[reason]
    return 0 unless rule && xp.positive? && live?

    rate, energy = rule.rate, rule.energy
    if energy.positive?
      rate, energy = rate * TIRED_RATE, 0 if energy_left(user) < energy
    else
      return 0 unless charged?(user, source)
    end

    amount = (xp * rate).round
    return 0 unless amount.positive?

    user.step_events.create!(amount: amount, energy: energy, reason: reason, source: source)
    amount
  end

  # Whether the answers a bonus is for spent energy. Tired answers spent none,
  # so a session or duel played wholly on them pays no bonus.
  def charged?(user, source)
    scope = user.step_events.charged
    case source
    when Assignment
      scope.where(source_type: "UserAnswer", source_id: source.user_answers.select(:id)).exists?
    when Challenge
      answers = ChallengeAnswer.joins(:challenge_participant).
        where(challenge_participants: { challenge_id: source.id, user_id: user.id })
      scope.where(source_type: "ChallengeAnswer", source_id: answers.select(:id)).exists?
    when UserAnswer, ChallengeAnswer
      scope.where(source: source).exists?
    else
      false
    end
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
