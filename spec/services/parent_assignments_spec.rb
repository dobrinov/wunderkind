require "rails_helper"

RSpec.describe ParentAssignments do
  let(:parent) { create(:user, role: :parent, name: "Ивана") }
  let(:child) { create(:user, elo: 1000, placed_at: Time.current) }
  let(:target) { Dispatcher.target_rating(child.elo) }

  before { parent.parent_links.create!(child: child) }

  # Parked on a Wednesday morning, so „Mon–Fri" has days behind it and ahead.
  around do |example|
    travel_to(Time.zone.today.beginning_of_week.in_time_zone + 2.days + 9.hours) { example.run }
  end

  def publish(family, count, elo: target)
    Array.new(count) { |index| create(:question, family: family, elo: elo, text: "#{family} задача #{index} #{SecureRandom.hex(4)}") }
  end

  def assign(**overrides)
    ParentAssignment.create!({
      child: child, parent: parent, exercises: %w[add_carry], question_count: 8,
      schedule: :chosen_days, weekdays: [ 1, 2, 3, 4, 5 ], starts_on: Time.zone.today.beginning_of_week
    }.merge(overrides))
  end

  def answer_all!(session, correct: true)
    session.assignment_questions.each do |row|
      row.create_user_answer!(user: child, value: "42", correct: correct, response: { "value" => "42" }, duration_ms: 30_000)
    end
    session.update!(completed_at: Time.current)
  end

  describe "the schedule" do
    it "is due on its weekdays between its dates, and not after it is stopped" do
      assignment = assign(ends_on: Time.zone.today + 10)
      monday = Time.zone.today.beginning_of_week

      assignment.due_on?(monday).should be(true)
      assignment.due_on?(monday + 5).should be(false)
      assignment.due_on?(monday - 1).should be(false)
      assignment.due_on?(Time.zone.today + 11).should be(false)

      assignment.archive!
      assignment.due_on?(Time.zone.today + 1).should be(false)
    end

    it "lists today's assignments for the child, closed before its time of day" do
      publish("add.column_carry", 20)
      assign(available_from_minute: 14 * 60)

      entry = ParentAssignments.today(child).sole
      entry.open.should be(false)
      entry.started?.should be(false)
      ParentAssignments.today(child, now: Time.current.change(hour: 15)).sole.open.should be(true)
    end
  end

  describe "today's session" do
    it "is a measured parent session of the asked exercises, resumed when opened again" do
      asked = publish("add.column_carry", 10) + publish("working.column.addition", 10)
      publish("sub.column_borrow", 20)
      assignment = assign

      session = ParentAssignments.start!(assignment)

      session.should be_parent
      session.should be_measured
      session.should be_hints_allowed
      session.parent_assignment.should eq(assignment)
      session.questions.size.should eq(8)
      session.questions.should all(be_in(asked))
      ParentAssignments.start!(assignment).should eq(session)
    end

    it "deals the problems round the families instead of filling from one" do
      publish("add.column_carry", 20)
      publish("working.column.addition", 20)

      families = ParentAssignments.start!(assign).questions.map(&:family).tally

      families.values.should all(eq(4))
    end

    it "reuses problems answered a while ago rather than come up short" do
      old = publish("add.column_carry", 3)
      earlier = Assignment.create!(user: child, kind: :parent, created_at: 3.days.ago)
      old.each_with_index do |question, index|
        earlier.assignment_questions.create!(question: question, position: index + 1).
          create_user_answer!(user: child, value: "42", correct: true, response: { "value" => "42" }, created_at: 3.days.ago)
      end

      ParentAssignments.start!(assign(question_count: 5)).questions.should match_array(old)
    end

    it "refuses when the exercises have nothing near the child" do
      expect { ParentAssignments.start!(assign) }.to raise_error(ParentAssignments::NothingToPractise)
    end
  end

  describe "the report" do
    it "counts the days that were due, the share right and the misses" do
      publish("add.column_carry", 30)
      assignment = assign(starts_on: Time.zone.today - 2)

      earlier = ParentAssignments.start!(assignment, now: 2.days.ago)
      earlier.update_columns(created_at: 2.days.ago)
      answer_all!(earlier)
      session = ParentAssignments.start!(assignment)
      session.assignment_questions.first.create_user_answer!(user: child, value: "1", correct: false, response: { "value" => "1" }, duration_ms: 60_000)

      report = ParentAssignments::Report.new(assignment)

      report.days.map(&:date).should eq([ Time.zone.today, Time.zone.today - 1, Time.zone.today - 2 ])
      report.days_due.should eq(2)
      report.days_done.should eq(1)
      report.correct_count.should eq(8)
      report.attempted.size.should eq(9)
      report.misses.size.should eq(1)
      report.by_exercise.sole.answered.should eq(9)
    end
  end
end
