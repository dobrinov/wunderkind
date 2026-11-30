require "rails_helper"

RSpec.describe Exercises do
  it "names only families the ladder corpus has, under areas it declares" do
    families = Dir[Rails.root.join("db/seeds/ladders/*.yml")].flat_map do |file|
      YAML.safe_load_file(file).fetch("problems").filter_map { |problem| problem["family"] }
    end.to_set
    areas = Exercises.areas.map(&:slug)

    Exercises.all.each do |exercise|
      exercise.families.should all(be_in(families)), exercise.slug
      areas.should include(exercise.area)
      exercise.name.should be_present
      exercise.example.should be_present
    end
    Exercises.all.map(&:slug).uniq.size.should eq(Exercises.all.size)
  end

  # A parent who asks for three-digit numbers should never get 12 + 99: the
  # older families reach three digits only on their upper rungs.
  it "keeps „Трицифрени числа до 1000“ to three-digit numbers and results within 1000" do
    families = Exercises.find("three_digit").families.to_set
    problems = Dir[Rails.root.join("db/seeds/ladders/*.yml")].flat_map { |file| YAML.safe_load_file(file).fetch("problems") }.
      select { |problem| families.include?(problem["family"]) }

    problems.size.should be >= 400
    problems.each do |problem|
      numbers = problem["text"].scan(/\d+/).map(&:to_i)
      numbers.should all(be_between(100, 1000)), problem["text"]
      result = problem["answer"] || problem.dig("widget", "solution", "result")
      result.to_i.should be_between(100, 1000), problem["text"] if result
    end
  end

  it "offers the exercises with enough problems near the child, with how the child did on them" do
    child = create(:user, elo: 1000, placed_at: Time.current)
    target = Dispatcher.target_rating(child.elo)
    questions = Array.new(Exercises::MIN_NEAR) { |index| create(:question, family: "add.column_carry", elo: target, text: "a #{index}") }
    create(:question, family: "sub.column_borrow", elo: target)

    session = Assignment.create!(user: child)
    questions.first(4).each_with_index do |question, index|
      session.assignment_questions.create!(question: question, position: index + 1).
        create_user_answer!(user: child, value: "42", correct: index.zero?, response: { "value" => "42" })
    end

    entries = Exercises.offer(child).flat_map(&:entries)

    entries.map { |entry| entry.exercise.slug }.should include("add_carry")
    entries.map { |entry| entry.exercise.slug }.should_not include("sub_borrow")
    entries.find { |entry| entry.exercise.slug == "add_carry" }.accuracy.should eq(25)
    Exercises.offer(child, keep: %w[sub_borrow]).flat_map(&:entries).map { |entry| entry.exercise.slug }.should include("sub_borrow")
  end
end
