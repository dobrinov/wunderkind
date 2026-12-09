# Orchestrates everything that happens when a student answers a question:
# grading, per-topic skill and question Elo updates, spaced-review scheduling,
# topic mastery, XP, streaks, badges, and session completion. The single entry
# point for the answer flow.
module AnswerSubmission
  AlreadyAnswered = Class.new(StandardError)
  BlankResponse = Class.new(StandardError)

  # steps_earned: what the answer and any bonus paid towards the Sprint (Steps).
  # speed_bonus: the share added for a quick answer, when it was paid.
  Outcome = Struct.new(:answer, :result, :xp_earned, :steps_earned, :speed_bonus, :new_coins, :assignment_completed, :mastered_topics, keyword_init: true)

  RECENT_GAMES_WINDOW = 6.months

  # SM-2-style ladder: each correct answer moves the topic's next review
  # further out; a wrong answer resets it to tomorrow.
  REVIEW_INTERVALS_DAYS = [ 1, 3, 7, 16, 35 ].freeze

  MASTERY_RATING = 1400
  MASTERY_MIN_GAMES = 10
  MASTERY_XP_BONUS = 50

  # A wrong answer quicker than this is a guess, not a measurement: only 18% of
  # answers under 3 s are right. It moves neither the student's rating nor the
  # question's. Timed by the server (AssignmentQuestion#served_at).
  GUESS_MS = 3_000

  module_function

  def call(assignment_question:, user:, raw:, duration_ms: nil)
    raise AlreadyAnswered if assignment_question.user_answer.present?

    # Counted by HintRevealsController as it served each rung — never taken
    # from the request, because the halving below makes the number worth lying
    # about.
    hints_used = assignment_question.hints_revealed

    question = assignment_question.question
    raise BlankResponse if Grading.blank_response?(question: question, raw: raw)

    assignment = assignment_question.assignment
    result = Grading.grade(question: question, raw: raw, user: user)
    served_ms = assignment_question.served_ms
    measured = assignment.measured? && !(!result.correct && served_ms && served_ms < GUESS_MS)

    skills = question.topics.map { |topic| user.skill_for(topic) }
    user_rating = skills.any? ? (skills.sum(&:rating).to_f / skills.size).round : user.elo
    question_rating_before = question.elo
    # Both counts are of *games*, which is what the K-factor is a function of,
    # so both read the measured scope — a mistakes session plays none.
    player_games = user.user_answers.measured.where(created_at: RECENT_GAMES_WINDOW.ago..).count
    task_games = question.user_answers.measured.where(created_at: RECENT_GAMES_WINDOW.ago..).count

    new_user_rating, new_question_elo = Elo.calculate_ratings(
      user_rating,
      question.elo,
      player_won: result.correct,
      player_games: player_games,
      task_games: task_games
    )
    rating_delta = new_user_rating - user_rating

    # The overall rating plays the same game, but from its own baseline. It
    # must not take the per-topic delta above: that one is measured against the
    # topics' skill average, and an improving student's stale skills sit low,
    # so against them every win looks like an upset — adding those subsidized
    # deltas to user.elo inflated it without bound (~500 points over ten
    # simulated weeks) while the skills themselves stayed honest.
    new_user_elo, _ = Elo.calculate_ratings(
      user.elo,
      question.elo,
      player_won: result.correct,
      player_games: player_games,
      task_games: task_games
    )

    answer = assignment_question.build_user_answer(
      user: user,
      value: result.display_value,
      response: result.response.merge("hints_used" => hints_used),
      correct: result.correct,
      duration_ms: duration_ms,
      # The two ratings at the moment of the answer, before this answer moves
      # either: what „Над нивото" and „Чиста серия" are judged against (Coins).
      rating_before: user.elo,
      question_rating_before: question_rating_before
    )

    xp_earned = Xp.amount_for_answer(
      correct: result.correct,
      user_rating: user_rating,
      question_rating: question_rating_before
    )
    # Hints are for learning, not farming: a hinted correct answer pays half.
    xp_earned = [ xp_earned / 2, Xp::ATTEMPT_AMOUNT ].max if result.correct && hints_used.positive?
    # Nor is a mistakes session. Xp::ATTEMPT_AMOUNT buys the risk of
    # attempting — in an ordinary session a wrong answer costs rating, and the
    # two points are what that costs. An unmeasured session risks nothing, and
    # a wrong answer leaves the question on the list it came from, so the same
    # ten could be answered wrong and re-served without limit. A correct answer
    # pays in full and takes the question off the list, which is the only loop
    # worth paying for.
    xp_earned = 0 if !result.correct && !assignment.measured?
    xp_earned = Xp.for_mistake_redone(xp_earned, last_mistake_at(user, question)) if result.correct && assignment.mistakes?

    new_coins = []
    mastered_topics = []
    assignment_completed = false
    steps_earned = 0
    speed_bonus = nil

    # The AlreadyAnswered check above reads before this writes, so two racing
    # requests (a double-click, a replayed form) can both get past it. The
    # unique index on user_answers.assignment_question_id makes the loser's
    # save fail instead of double-moving Elo and double-awarding XP, and the
    # failure wears the same error the check raises, so callers see one
    # condition, not two.
    ActiveRecord::Base.transaction do
      save_answer!(answer)

      # Everything in this block is the measurement; everything after it is the
      # teaching. A mistakes session runs the second half only — see
      # Assignment#measured? for why re-answering a question whose explanation
      # you have already read is not evidence about you — and so does a wrong
      # guess (GUESS_MS).
      if measured
        skills.each do |skill|
          mastered_topics << update_skill(skill, rating_delta, result.correct)
        end
        mastered_topics.compact!

        question.update!(elo: new_question_elo)

        user.elo = new_user_elo
      end

      Xp.award!(user, amount: xp_earned, reason: "answer", source: answer) if xp_earned.positive?
      # Every answer tires, so every answer goes to the Sprint's ledger, a
      # wrong one for no steps (Steps).
      speed = result.correct && hints_used.zero? && assignment.measured? && !assignment.mistakes? ?
        Steps.speed_bonus(user, topic_ids: question.topic_ids, duration_ms: served_ms) : 0.0
      steps_earned += Steps.earn!(user, reason: "answer", xp: xp_earned, source: answer, correct: result.correct, speed: speed)
      speed_bonus = speed if steps_earned.positive? && speed.positive?
      mastered_topics.each do |topic|
        xp_earned += Xp.award!(user, amount: MASTERY_XP_BONUS, reason: "topic_mastered", source: topic)
      end
      Streaks.record(user)

      if complete_if_finished(assignment)
        assignment_completed = true
        if session_bonus_due?(user, assignment)
          xp_earned += Xp.award!(user, amount: Xp::SESSION_BONUS, reason: "session_completed", source: assignment)
          steps_earned += Steps.earn!(user, reason: "session_completed", xp: Xp::SESSION_BONUS, source: assignment)
        end
      end

      user.save!

      new_coins = Coins.refresh_after_answer!(user)
    end

    Outcome.new(
      answer: answer,
      result: result,
      xp_earned: xp_earned,
      steps_earned: steps_earned,
      speed_bonus: speed_bonus,
      new_coins: new_coins,
      assignment_completed: assignment_completed,
      mastered_topics: mastered_topics
    )
  end

  # "I haven't been taught this yet." Deliberately not a wrong answer: the
  # student's own rating, XP and streak are left alone, because a gap in what
  # school has covered says nothing about how good they are. What it does say
  # is that the question sits outside their curriculum so far, so the question
  # rating rises a little and the topic is parked for a while.
  def skip(assignment_question:, user:, duration_ms: nil)
    raise AlreadyAnswered if assignment_question.user_answer.present?

    question = assignment_question.question
    assignment = assignment_question.assignment

    skills = question.topics.map { |topic| user.skill_for(topic) }
    user_rating = skills.any? ? (skills.sum(&:rating).to_f / skills.size).round : user.elo

    answer = assignment_question.build_user_answer(
      user: user,
      value: "",
      response: { "skipped" => true },
      correct: false,
      skipped: true,
      duration_ms: duration_ms
    )

    xp_earned = 0
    steps_earned = 0
    new_coins = []
    assignment_completed = false

    ActiveRecord::Base.transaction do
      save_answer!(answer)

      # The two things a skip does move, and an unmeasured session moves
      # neither: nudging the question's Elo and parking the topic both say
      # "this sits outside what this student has been taught", which a session
      # the student assembled from their own mistakes cannot be evidence of.
      question.update!(elo: question.elo + Elo.skip_adjustment(user_rating: user_rating, question_rating: question.elo)) if assignment.measured?
      # Parking the topic is the exception: a placement is unmeasured too, but
      # a shrug there is the plainest „school has not reached this" there is —
      # a 2nd-grader who said so of perimeter on placement met perimeter twice
      # in the next two sessions. A mistakes session still parks nothing.
      skills.each { |skill| defer_skill(skill) } if assignment.measured? || assignment.placement?

      if complete_if_finished(assignment)
        assignment_completed = true

        # A session the student only shrugged their way through is not a
        # session completed: neither the bonus nor the session badges are due
        # until at least one question was really attempted.
        if assignment.user_answers.attempted.exists?
          xp_earned += Xp.award!(user, amount: Xp::SESSION_BONUS, reason: "session_completed", source: assignment)
          steps_earned += Steps.earn!(user, reason: "session_completed", xp: Xp::SESSION_BONUS, source: assignment)
          user.save!
          new_coins = Coins.refresh_after_answer!(user)
        end
      end
    end

    Outcome.new(
      answer: answer,
      result: nil,
      xp_earned: xp_earned,
      steps_earned: steps_earned,
      new_coins: new_coins,
      assignment_completed: assignment_completed,
      mastered_topics: []
    )
  end

  # Only this save translates the unique-index violation: coins carry a unique
  # index of their own, and a conflict there is not a double answer.
  # Every finished session pays its bonus, with one limit. A mistakes session
  # in which nothing was got right is still work, and is paid — but its
  # questions are all still on the list it was drawn from, so it can be started
  # again the moment it ends. That one is paid once a day; after it, a mistakes
  # session earns its bonus by taking at least one question off the list.
  def session_bonus_due?(user, assignment)
    return true unless assignment.mistakes?
    return true if assignment.user_answers.where(correct: true).exists?

    !user.xp_events.where(reason: "session_completed", source_type: "Assignment",
                          source_id: user.assignments.mistakes.select(:id),
                          created_at: Time.zone.today.all_day).exists?
  end

  def save_answer!(answer)
    answer.save!
  rescue ActiveRecord::RecordNotUnique
    raise AlreadyAnswered
  end

  def complete_if_finished(assignment)
    return false unless assignment.complete?

    assignment.update!(completed_at: Time.current)
    true
  end

  # How long a skipped topic stays out of the rotation. Long enough for school
  # to have moved on, short enough that a student who skipped once out of
  # nerves is not locked out of a topic for a term.
  DEFERRAL_DAYS = 21

  # Only park topics the student has barely met. Once there is real history on a
  # topic, a skip is far more likely to be one odd question — a stray tag, an
  # unfamiliar phrasing — than a gap in the curriculum, and pulling the whole
  # topic for three weeks would cost more than it saves.
  DEFERRAL_MAX_GAMES = 5

  # Deliberately leaves rating and games_count alone: a skip is not evidence
  # about the student, only about what they have been shown.
  def defer_skill(skill)
    return if skill.games_count >= DEFERRAL_MAX_GAMES

    deferred_until = DEFERRAL_DAYS.days.from_now
    skill.update!(
      deferred_until: deferred_until,
      review_due_at: [ skill.review_due_at, deferred_until ].compact.max
    )
  end

  # Returns the topic if this update crossed the mastery threshold.
  # When the student last got this question wrong, outside the answer being
  # graded now — what a mistakes session's XP is measured against.
  def last_mistake_at(user, question)
    UserAnswer.where(user: user, correct: false, skipped: false)
              .joins(:assignment_question).where(assignment_questions: { question_id: question.id })
              .maximum(:created_at)
  end

  def update_skill(skill, rating_delta, correct)
    new_rating = [ skill.rating + rating_delta, 0 ].max
    interval = correct ? next_review_interval(skill.review_interval_days) : REVIEW_INTERVALS_DAYS.first

    # Only on a correct answer: a red „Не е вярно" card that also said
    # „Усвои темата" (the 10th game landing on a rating already past 1400) was
    # the app contradicting itself in one screen.
    newly_mastered =
      correct &&
      skill.mastered_at.nil? &&
      new_rating >= MASTERY_RATING &&
      skill.games_count + 1 >= MASTERY_MIN_GAMES

    skill.update!(
      # Where „Тема напред" counts from: the topic's rating at its first
      # measured answer (Coins).
      base_rating: skill.base_rating || skill.rating,
      rating: new_rating,
      games_count: skill.games_count + 1,
      last_practiced_at: Time.current,
      review_interval_days: interval,
      review_due_at: interval.days.from_now,
      mastered_at: newly_mastered ? Time.current : skill.mastered_at
    )

    skill.topic if newly_mastered
  end

  def next_review_interval(current)
    REVIEW_INTERVALS_DAYS.find { |interval| interval > current } || REVIEW_INTERVALS_DAYS.last
  end
end
