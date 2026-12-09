require "rails_helper"

# Steps, the Sprint's currency, and the fatigue that decides how many an
# answer pays: every answer tires, rest restores, a wrong answer pays nothing,
# a quick one pays a bonus; practice itself is never limited.
RSpec.describe Steps do
  let(:wednesday) { Time.zone.local(2026, 12, 9, 15) }
  let(:user) { create(:user) }
  let(:topic) { Topic.create!(name: "Дроби") }

  before { travel_to(wednesday) }
  after { travel_back }

  def session_of(count)
    questions = Array.new(count) { create(:question, answer: "5", elo: user.elo, topics: [ topic ]) }
    Assignment.create!(user:).tap do |assignment|
      questions.each.with_index(1) { |question, position| assignment.assignment_questions.create!(question:, position:) }
    end
  end

  def answer(assignment, value = "5", seconds: nil)
    assignment_question = assignment.next_assignment_question
    assignment_question.update!(served_at: seconds.seconds.ago) if seconds
    AnswerSubmission.call(assignment_question:, user:, raw: { value: })
  end

  # `count` answers given just now, as the ledger records them.
  def tire(count, at: Time.current)
    count.times { StepEvent.create!(user:, amount: 10, energy: 1, reason: "answer", created_at: at) }
  end

  describe ".replay" do
    it "adds a point an answer and drains one every three minutes of rest" do
      now = Time.current
      state = described_class.replay([ [ now - 9.minutes, 5 ], [ now - 3.minutes, 1 ] ], at: now)

      # 5, rested 6 min to 3, +1 = 4, rested 3 min to 3.
      state.points.should be_within(0.001).of(3)
      state.key.should eq(:fresh)
    end

    it "steps down the share as fatigue grows" do
      now = Time.current
      { 10 => [ :fresh, 1.0 ], 20 => [ :winded, 0.6 ], 30 => [ :tired, 0.3 ] }.each do |points, (key, rate)|
        state = described_class.replay([ [ now, points ] ], at: now)
        [ state.key, state.rate ].should eq([ key, rate ])
      end
    end

    it "keeps an exhausted student exhausted until an hour of rest brings full strength back" do
      now = Time.current
      events = [ [ now, Steps::FATIGUE_MAX ] ]

      described_class.replay(events, at: now).should have_attributes(key: :exhausted, rate: 0.0, rested_at: now + 1.hour)
      # Below the tired line, but not yet rested: still exhausted.
      described_class.replay(events, at: now + 40.minutes).key.should eq(:exhausted)
      described_class.replay(events, at: now + 1.hour).key.should eq(:fresh)
    end

    it "puts the rest off while an exhausted student keeps answering" do
      now = Time.current
      events = [ [ now - 30.minutes, Steps::FATIGUE_MAX ], [ now, 1 ] ]

      # 35 rested 30 min to 25, +1 = 26: three more minutes of rest, 33 in all.
      described_class.replay(events, at: now).should have_attributes(key: :exhausted, rested_at: now + 33.minutes)
    end
  end

  it "pays a correct practice answer its XP in steps and records the fatigue it added" do
    outcome = answer(session_of(2))

    outcome.steps_earned.should eq(outcome.xp_earned)
    user.step_events.sole.should have_attributes(amount: outcome.xp_earned, fatigue: 1, reason: "answer")
    described_class.fatigue(user).points.should eq(1)
  end

  it "pays a wrong answer no steps, but it still tires" do
    outcome = answer(session_of(2), "4")

    outcome.xp_earned.should eq(Xp::ATTEMPT_AMOUNT)
    outcome.steps_earned.should eq(0)
    user.step_events.sole.should have_attributes(amount: 0, fatigue: 1)
  end

  it "pays the session bonus in steps when the session's answers paid some" do
    assignment = session_of(1)
    outcome = answer(assignment)

    outcome.assignment_completed.should be(true)
    user.step_events.pluck(:reason).should contain_exactly("answer", "session_completed")
    described_class.for_assignment(assignment).should eq(outcome.steps_earned)
    outcome.steps_earned.should eq(outcome.xp_earned)
  end

  it "pays no session bonus for a session answered wholly wrong" do
    answer(session_of(1), "4")

    user.step_events.where(reason: "session_completed").should be_empty
  end

  it "pays a winded student 60% of the steps, and leaves XP alone" do
    tire(20)
    outcome = answer(session_of(2))

    outcome.steps_earned.should eq((outcome.xp_earned * 0.6).round)
  end

  it "pays an exhausted student no steps and no session bonus, while XP carries on" do
    tire(Steps::FATIGUE_MAX)
    outcome = answer(session_of(1))

    outcome.xp_earned.should be > Xp::SESSION_BONUS
    outcome.steps_earned.should eq(0)
    user.step_events.where(reason: "session_completed").should be_empty
  end

  it "pays in full again after an hour of rest" do
    tire(Steps::FATIGUE_MAX, at: 61.minutes.ago)
    outcome = answer(session_of(2))

    outcome.steps_earned.should eq(outcome.xp_earned)
  end

  it "pays nothing before the first week raced on steps" do
    travel_to(Time.zone.local(2026, 12, 6, 12))

    answer(session_of(1)).steps_earned.should eq(0)
    user.step_events.should be_empty
  end

  describe "the speed bonus" do
    # Five earlier correct answers in the topic, 40 s each: the usual time.
    before do
      assignment = session_of(5)
      5.times { answer(assignment, seconds: 40) }
      UserAnswer.update_all(duration_ms: 40_000)
    end

    it "pays a correct answer in half the usual time half as much again" do
      outcome = answer(session_of(2), seconds: 20)

      outcome.speed_bonus.should eq(0.5)
      outcome.steps_earned.should eq((outcome.xp_earned * 1.5).round)
    end

    it "pays a little more for a little faster" do
      outcome = answer(session_of(2), seconds: 30)

      outcome.speed_bonus.should eq(0.25)
    end

    it "pays nothing extra for an answer under five seconds, a slow one or one the server never timed" do
      answer(session_of(2), seconds: 3).speed_bonus.should be_nil
      answer(session_of(2), seconds: 60).speed_bonus.should be_nil
      answer(session_of(2)).speed_bonus.should be_nil
    end

    it "pays nothing extra to a tired student" do
      tire(30)
      answer(session_of(2), seconds: 20).speed_bonus.should be_nil
    end
  end

  it "moves no rating for a wrong answer under three seconds, but does for a considered one" do
    question_elo = user.elo
    answer(session_of(2), "4", seconds: 1)
    user.reload.elo.should eq(question_elo)
    Question.find(user.user_answers.last.assignment_question.question_id).elo.should eq(question_elo)

    answer(session_of(2), "4", seconds: 20)
    user.reload.elo.should be < question_elo
  end

  describe "a duel" do
    before { create_list(:question, Challenge::QUESTION_COUNT, elo: 1050) }

    let(:guest) { create(:user) }
    let(:challenge) { duel_between(user, guest) }

    def play(participant, value)
      challenge.challenge_questions.order(:position).each do |challenge_question|
        ChallengeSubmission.serve(participant)
        ChallengeSubmission.call(participant: participant.reload, challenge_question:, raw: { value: })
      end
    end

    it "tires both players, pays right answers and the result, and nothing for a duel answered wrong" do
      play(challenge.participant_for(user), "42")
      play(challenge.participant_for(guest), "41")

      mine = challenge.participant_for(user).reload
      described_class.for_participant(mine).should eq(mine.xp_earned)
      user.step_events.where(reason: "challenge_won").count.should eq(1)
      described_class.fatigue(guest).points.should eq(Challenge::QUESTION_COUNT)
      guest.step_events.where(reason: "challenge_answer").pluck(:amount).uniq.should eq([ 0 ])
      guest.step_events.where(reason: %w[challenge_won challenge_drawn challenge_played]).should be_empty
    end
  end
end
