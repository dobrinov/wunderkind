# The exercises a parent can give (config/exercises.yml): one idea a parent can
# name — „изваждане със заемане“ — standing for a few ladder families that
# practise it. Topics are too broad for this: „Събиране и изваждане“ holds
# 2 + 3 and 504 − 278 alike.
#
# `offer` is what the parent's form lists for one child: the exercises with
# enough published problems near the child to carry a session (MIN_NEAR within
# REACH of the child's target, inside the grade hold the sessions draw
# through), each with how the child has done on it lately, so the parent can
# see a weak spot before choosing it.
module Exercises
  # Problems within REACH of the child's target before an exercise is listed:
  # enough for a fortnight of a daily five without the session repeating
  # itself every other day.
  MIN_NEAR = 15
  REACH = DuelCategories::REACH
  # How far back „how has the child done on it" looks.
  RECENT_DAYS = 28

  Area = Data.define(:slug, :name)
  Exercise = Data.define(:slug, :name, :area, :example, :families)
  Group = Data.define(:area, :entries)
  # `near` is the published problems near the child; `answered` and `correct`
  # are the child's measured answers on it in the last RECENT_DAYS.
  Entry = Data.define(:exercise, :near, :answered, :correct) do
    def accuracy = answered.positive? ? (correct * 100.0 / answered).round : nil
  end

  module_function

  def catalogue
    @catalogue ||= begin
      data = YAML.load_file(Rails.root.join("config/exercises.yml"))
      areas = data.fetch("areas").map { |row| Area.new(slug: row["slug"], name: row["name"]) }
      exercises = data.fetch("exercises").map do |row|
        Exercise.new(slug: row["slug"], name: row["name"], area: row["area"], example: row["example"], families: Array(row["families"]).freeze)
      end
      { areas: areas.freeze, exercises: exercises.index_by(&:slug).freeze }.freeze
    end
  end

  def all = catalogue[:exercises].values
  def areas = catalogue[:areas]
  def find(slug) = catalogue[:exercises][slug.to_s]

  # The exercises of these slugs, in the order given, unknown ones dropped.
  def find_all(slugs) = Array(slugs).filter_map { |slug| find(slug) }

  def families(slugs) = find_all(slugs).flat_map(&:families).uniq

  # The published problems of these exercises.
  def questions(slugs)
    Dispatcher.practice_pool.where(family: families(slugs))
  end

  def offer(child, keep: [])
    near = near_counts(child)
    results = recent_results(child)
    kept = Array(keep).map(&:to_s)

    entries = all.filter_map do |exercise|
      count = exercise.families.sum { |family| near[family].to_i }
      next if count < MIN_NEAR && !kept.include?(exercise.slug)

      answered, correct = exercise.families.each_with_object([ 0, 0 ]) do |family, sums|
        answered_in, correct_in = results[family] || [ 0, 0 ]
        sums[0] += answered_in
        sums[1] += correct_in
      end
      Entry.new(exercise: exercise, near: count, answered: answered, correct: correct)
    end

    by_area = entries.group_by { |entry| entry.exercise.area }
    areas.filter_map { |area| (list = by_area[area.slug]) && Group.new(area: area, entries: list) }
  end

  # The child's weakest exercises on offer — played enough to say, and the
  # lowest share right — for the „Слаби места“ line above the list.
  def weakest(offer, limit: 2, min_answers: 6)
    offer.flat_map(&:entries).
      select { |entry| entry.answered >= min_answers }.
      sort_by(&:accuracy).
      first(limit)
  end

  # Published problems per family within REACH of the child's target, in one
  # query, counted inside the grade hold because the sessions draw through it.
  def near_counts(child)
    target = Dispatcher.target_rating(child.elo)

    Dispatcher.within_grade(Dispatcher.practice_pool, [ child ]).
      where.not(family: nil).
      where(elo: (target - REACH)..(target + REACH)).
      group(:family).
      count
  end

  # family => [answered, correct] over the child's measured answers of the
  # last RECENT_DAYS. Measured, not merely attempted: a mistakes session is
  # recall of an answer already read, and would flatter the share.
  def recent_results(child, since: RECENT_DAYS.days.ago, before: nil)
    scope = child.user_answers.measured.where(user_answers: { created_at: since.. })
    scope = scope.where(user_answers: { created_at: ...before }) if before

    scope.joins(assignment_question: :question).
      where.not(questions: { family: nil }).
      group("questions.family").
      pluck(Arel.sql("questions.family, COUNT(*), COUNT(*) FILTER (WHERE user_answers.correct)")).
      to_h { |family, answered, correct| [ family, [ answered, correct ] ] }
  end
end
