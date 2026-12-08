require "rails_helper"

# Steps, the Sprint's currency, and the daily energy that limits them: an
# answer spends energy and pays its XP in steps while there is energy; a bonus
# is paid only for what spent energy; practice itself is never limited.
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

  def answer(assignment, value = "5")
    AnswerSubmission.call(assignment_question: assignment.next_assignment_question, user:, raw: { value: })
  end

  it "pays a practice answer its XP in steps and spends one energy" do
    outcome = answer(session_of(2))

    outcome.steps_earned.should eq(outcome.xp_earned)
    user.step_events.sole.should have_attributes(amount: outcome.xp_earned, energy: 1, reason: "answer")
    described_class.energy_left(user).should eq(Steps::ENERGY_PER_DAY - 1)
  end

  it "pays the session bonus in steps when the session spent energy" do
    assignment = session_of(1)
    outcome = answer(assignment)

    outcome.assignment_completed.should be(true)
    user.step_events.pluck(:reason).should contain_exactly("answer", "session_completed")
    described_class.for_assignment(assignment).should eq(outcome.steps_earned)
    outcome.steps_earned.should eq(outcome.xp_earned)
  end

  it "pays a quarter of the steps once the day's energy is spent, spends nothing, and leaves XP alone" do
    StepEvent.create!(user:, amount: 300, energy: Steps::ENERGY_PER_DAY, reason: "answer")
    assignment = session_of(1)

    outcome = answer(assignment)

    outcome.xp_earned.should be > Xp::SESSION_BONUS
    answer_xp = outcome.xp_earned - Xp::SESSION_BONUS
    outcome.steps_earned.should eq((answer_xp * Steps::TIRED_RATE).round)
    tired = user.step_events.order(:id).last
    tired.should have_attributes(reason: "answer", energy: 0, amount: outcome.steps_earned)
    # No bonus: the session it is for spent no energy.
    user.step_events.where(reason: "session_completed").should be_empty
    described_class.energy_left(user).should eq(0)
  end

  it "spends the last energy at the full rate and only the answer after it tired" do
    StepEvent.create!(user:, amount: 300, energy: Steps::ENERGY_PER_DAY - 1, reason: "answer")
    assignment = session_of(3)

    first = answer(assignment)
    second = answer(assignment)

    first.steps_earned.should eq(first.xp_earned)
    second.steps_earned.should eq((second.xp_earned * Steps::TIRED_RATE).round)
    described_class.energy_left(user).should eq(0)
  end

  it "refills at midnight in Sofia" do
    StepEvent.create!(user:, amount: 300, energy: Steps::ENERGY_PER_DAY, reason: "answer")

    described_class.energy_left(user).should eq(0)
    travel_to(wednesday.end_of_day + 1.minute)
    described_class.energy_left(user).should eq(Steps::ENERGY_PER_DAY)
  end

  it "pays nothing before the first week raced on steps" do
    travel_to(Time.zone.local(2026, 12, 6, 12))

    answer(session_of(1)).steps_earned.should eq(0)
    user.step_events.should be_empty
  end

  it "spends no energy on an answer that pays no XP" do
    assignment = Assignment.create!(user:, kind: :mistakes)
    question = create(:question, answer: "5", elo: user.elo, topics: [ topic ])
    assignment.assignment_questions.create!(question:, position: 1)

    answer(assignment, "4")

    described_class.energy_left(user).should eq(Steps::ENERGY_PER_DAY)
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

    it "pays its answers and the result in steps, and the result only to a player who spent energy on it" do
      StepEvent.create!(user: guest, amount: 300, energy: Steps::ENERGY_PER_DAY, reason: "answer")
      play(challenge.participant_for(user), "42")
      play(challenge.participant_for(guest), "41")

      mine = challenge.participant_for(user).reload
      described_class.for_participant(mine).should eq(mine.xp_earned)
      user.step_events.where(reason: "challenge_won").count.should eq(1)
      # The tired guest's answers pay a quarter and spend nothing, so the result pays no bonus.
      guest.step_events.where(reason: "challenge_answer").pluck(:energy).uniq.should eq([ 0 ])
      guest.step_events.where(reason: %w[challenge_won challenge_drawn challenge_played]).should be_empty
    end
  end
end
