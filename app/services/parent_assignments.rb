# What a parent asked for, day by day (ParentAssignment).
#
# A day it is due shows on the child's „Днес" under the daily session; opening
# it builds that day's session — `kind: :parent`, linked to the assignment —
# and opening it again resumes the same one. Measured like any practice: these
# are fresh problems and an answer is evidence. Nothing is stored about
# progress beyond the sessions themselves; Report reads it back.
#
# A day nobody opened just passes. There is no backlog: a child who finds three
# days of homework waiting on Monday is a child who stops opening the app.
module ParentAssignments
  # How far either side of the usual target „по-лесно" and „по-трудно" aim —
  # a third of the band the target sits in, enough to feel without tipping
  # a session into problems the child cannot read.
  LIFT = { "easier" => -100, "at" => 0, "harder" => 100 }.freeze
  # Candidates drawn per problem wanted, so the session can be spread across
  # the exercises' families instead of the first family filling it.
  OVERDRAW = 3

  NothingToPractise = Class.new(StandardError)

  # One assignment's state today, for the child's card and the parent's list.
  Today = Data.define(:assignment, :session, :answered, :total, :open) do
    def started? = session.present?
    def done? = session.present? && session.complete?
    def remaining = total - answered
  end

  module_function

  # The assignments due today, with today's session if one was started.
  # Not while it is closed for the time of day — those come back as `open:
  # false`, so the card can say „от 14:00" rather than vanish.
  def today(child, now: Time.current)
    date = now.to_date
    due = child.parent_assignments.active.order(:created_at).select { |assignment| assignment.due_on?(date) }
    return [] if due.empty?

    sessions = child.assignments.parent.where(parent_assignment_id: due.map(&:id), created_at: date.all_day).
      includes(assignment_questions: :user_answer).index_by(&:parent_assignment_id)

    due.map do |assignment|
      session = sessions[assignment.id]
      answered = session ? session.assignment_questions.count { |row| row.user_answer.present? } : 0
      Today.new(assignment: assignment, session: session, answered: answered,
                total: session ? session.assignment_questions.size : assignment.question_count,
                open: assignment.open_at?(now))
    end
  end

  # Today's session of this assignment: the one already started, else a new
  # one. Raises NothingToPractise when the exercises have nothing left near
  # the child at all.
  def start!(assignment, now: Time.current)
    child = assignment.child
    existing = child.assignments.parent.where(parent_assignment: assignment, created_at: now.to_date.all_day).order(:created_at).last
    return existing if existing

    questions = compose(assignment)
    raise NothingToPractise if questions.empty?

    session = Assignment.build(user: child, kind: :parent, parent_assignment: assignment)
    ActiveRecord::Base.transaction do
      questions.each_with_index do |question, index|
        session.assignment_questions.build(question: question, position: index + 1)
      end
      session.save!
    end
    session
  end

  # The day's problems: fresh ones near the child's rating in what is asked,
  # dealt round the families so one family does not fill the session; topped
  # up with problems answered a while ago when the fresh ones run out.
  def compose(assignment)
    child = assignment.child
    families = Exercises.families(assignment.exercises)
    count = assignment.question_count
    lift = LIFT.fetch(assignment.level, 0)

    picked = Dispatcher.pick(child, count: count * OVERDRAW, families: families, lift: lift)
    picked = deal(picked, count)
    if picked.size < count
      more = Dispatcher.pick(child, count: (count - picked.size) * OVERDRAW, families: families, lift: lift, fresh: false, excluding: picked)
      picked += deal(more, count - picked.size)
    end
    picked.first(count)
  end

  # Round-robin over the families, nearest-first within each, so eight
  # problems of two exercises are not seven of one family and one of another.
  def deal(questions, count)
    queues = questions.group_by(&:family).values
    dealt = []
    while dealt.size < count && queues.any?(&:any?)
      queues.each do |queue|
        dealt << queue.shift if queue.any? && dealt.size < count
      end
    end
    dealt
  end

  # How an assignment went, for the parent: day by day, overall, per exercise
  # against how the child did on it before, and the answers that went wrong.
  class Report
    Day = Data.define(:date, :session, :answered, :correct, :skipped, :total, :minutes) do
      def started? = session.present?
      def done? = session.present? && answered >= total
    end
    ExerciseResult = Data.define(:exercise, :answered, :correct, :before_answered, :before_correct) do
      def accuracy = answered.positive? ? (correct * 100.0 / answered).round : nil
      def before_accuracy = before_answered.positive? ? (before_correct * 100.0 / before_answered).round : nil
    end

    attr_reader :assignment, :today

    def initialize(assignment, today: Time.zone.today)
      @assignment = assignment
      @today = today
    end

    # Every day it was due up to today, newest first. Today is included even
    # when not done yet: it is still in play.
    def days
      @days ||= begin
        finish = [ assignment.last_day, today, assignment.archived_at&.to_date ].compact.min
        dates = (assignment.starts_on..finish).select { |date| assignment.due_on?(date) }
        sessions_by_day = sessions.group_by { |session| session.created_at.to_date }

        dates.reverse.map do |date|
          session = sessions_by_day[date]&.last
          rows = session ? answers.select { |answer| answer.assignment_question.assignment_id == session.id } : []
          attempted = rows.reject(&:skipped?)
          Day.new(date: date, session: session, answered: rows.size, correct: attempted.count(&:correct?),
                  skipped: rows.count(&:skipped?), total: session ? session.assignment_questions.size : assignment.question_count,
                  minutes: (rows.sum { |answer| answer.duration_ms.to_i } / 60_000.0).round)
        end
      end
    end

    # Days that counted: due and over (not today, unless today is done).
    def days_due = days.count { |day| day.date < today || day.done? }
    def days_done = days.count(&:done?)

    def attempted = answers.reject(&:skipped?)
    def correct_count = attempted.count(&:correct?)
    def skipped_count = answers.count(&:skipped?)

    def accuracy
      attempted.any? ? (correct_count * 100.0 / attempted.size).round : nil
    end

    def average_seconds
      timed = attempted.filter_map(&:duration_ms)
      timed.any? ? (timed.sum / timed.size / 1000.0).round : nil
    end

    def minutes_per_day
      played = days.select(&:started?)
      played.any? ? (played.sum(&:minutes).to_f / played.size).round : nil
    end

    # Per exercise: how the child did inside this assignment, against the same
    # families over the RECENT_DAYS before it started.
    def by_exercise
      before = Exercises.recent_results(assignment.child, since: assignment.starts_on.beginning_of_day - Exercises::RECENT_DAYS.days,
                                                          before: assignment.starts_on.beginning_of_day)

      assignment.exercise_records.map do |exercise|
        mine = attempted.select { |answer| exercise.families.include?(answer.assignment_question.question.family) }
        before_answered, before_correct = exercise.families.each_with_object([ 0, 0 ]) do |family, sums|
          answered_in, correct_in = before[family] || [ 0, 0 ]
          sums[0] += answered_in
          sums[1] += correct_in
        end
        ExerciseResult.new(exercise: exercise, answered: mine.size, correct: mine.count(&:correct?),
                           before_answered: before_answered, before_correct: before_correct)
      end
    end

    # Wrong and skipped answers, for the folded list with the worked solution.
    def misses = answers.select { |answer| answer.skipped? || !answer.correct? }

    def answers
      @answers ||= UserAnswer.where(assignment_question: AssignmentQuestion.where(assignment_id: sessions.map(&:id))).
        where(AnswerStats::NOT_PENDING).
        includes(assignment_question: { question: :topics }).
        order(:created_at).to_a
    end

    def sessions
      @sessions ||= assignment.assignments.parent.includes(:assignment_questions).order(:created_at).to_a
    end
  end
end
