require "rails_helper"

# The question bank starts empty; this covers the machinery that fills it and
# writes it back out, plus the topic tree that does ship with the app.
describe ProblemSeeds do
  let(:topics_file) { Rails.root.join(ProblemSeeds::TOPICS_FILE) }
  let(:topic_data) { YAML.safe_load_file(topics_file) }

  describe "the shipped topic tree" do
    it "gives every child topic a root" do
      topic_data.fetch("topics").each do |root, children|
        root.to_s.should_not be_empty
        children.should be_present
      end
    end

    it "names only known topics in the prerequisite graph" do
      known = topic_data.fetch("topics").values.flatten

      topic_data.fetch("prerequisites").each do |topic, prerequisites|
        known.should include(topic)
        prerequisites.each { |prerequisite| known.should include(prerequisite) }
      end
    end

    it "loads into the topic hierarchy" do
      topics = ProblemSeeds.import_topics(topics_file)

      topics.size.should eq(topic_data.fetch("topics").size + topic_data.fetch("topics").values.flatten.size)
      Topic.roots.count.should eq(topic_data.fetch("topics").size)
      TopicPrerequisite.count.should eq(topic_data.fetch("prerequisites").values.flatten.size)
    end

    it "is idempotent" do
      ProblemSeeds.import_topics(topics_file)
      ProblemSeeds.import_topics(topics_file)

      Topic.count.should eq(topic_data.fetch("topics").size + topic_data.fetch("topics").values.flatten.size)
      TopicPrerequisite.count.should eq(topic_data.fetch("prerequisites").values.flatten.size)
    end
  end

  describe "shape_of" do
    it "collapses numbers so parameter-only variants group together" do
      ProblemSeeds.shape_of("Колко е 12 + 7?").should eq(ProblemSeeds.shape_of("Колко е 348 + 91?"))
      ProblemSeeds.shape_of("Колко е 12 + 7?").should_not eq(ProblemSeeds.shape_of("Колко е 12 - 7?"))
    end

    # The family field test met these back to back as different problems.
    it "reads a template through its names and its shapes" do
      ProblemSeeds.shape_of("Ива има 3 ябълки, а Мария — 5.").should eq(ProblemSeeds.shape_of("Ива има 7 ябълки, а Калина — 2."))
      ProblemSeeds.shape_of("Кое е следващото: звезда, квадрат, звезда?").should eq(ProblemSeeds.shape_of("Кое е следващото: кръг, сърце, кръг?"))
      ProblemSeeds.shape_of("Колко е 12 + 7?").should_not eq(ProblemSeeds.shape_of("Реши 12 + 7."))
    end

    it "is computed the same way in SQL" do
      texts = [ "Ива има 3 ябълки, а Мария — 5.", "Кое е следващото: звезда, квадрат, звезда?", "Колко е 12,5 + 7?\nОтговор:  Христо" ]
      texts.each do |text|
        question = create(:question, text: text)
        Question.where(id: question.id).pick(Arel.sql(SessionComposer::SHAPE_SQL)).should eq(ProblemSeeds.shape_of(question.body_text))
      end
    end
  end

  describe "importing" do
    let(:topics) { ProblemSeeds.import_topics(topics_file) }
    let(:problems) do
      [
        { "text" => "Колко е 12 + 7?", "topic" => "Събиране и изваждане", "answer" => "19",
          "elo" => 700, "explanation" => "12 + 7 = 19" },
        { "text" => "Кое число е просто?", "topic" => "Прости числа", "answer" => "7",
          "options" => [ "4", "7", "9" ], "elo" => 1100 },
        { "text" => "Подреди дробите.", "topic" => "Дроби", "answer" => "1/2 → 2/3",
          "widget" => {
            "widget" => "ordering",
            "params" => { "items" => [ { "id" => "b", "label" => "2/3" }, { "id" => "a", "label" => "1/2" } ] },
            "solution" => { "order" => [ "a", "b" ] }
          },
          "elo" => 1200 }
      ]
    end

    it "loads problems as published, gradable questions" do
      stats = ProblemSeeds.import(problems, topics)

      stats[:created].should eq(3)
      stats[:skipped].should eq(0)

      Question.published.count.should eq(3)
      Question.published.each do |question|
        raw = case question.answer_type
        when "exact_value" then { value: question.grading["expected"] }
        when "multiple_choice" then { selected_ids: question.correct_possible_answers.map(&:id) }
        when "interactive" then { state: Widgets.mask_state(question.widget_type, question.grading["solution"], question.id).to_json }
        end

        Grading.grade(question: question, raw: raw).correct.should be(true)
      end
    end

    it "files each problem under its topic" do
      ProblemSeeds.import(problems, topics)

      Question.find_by(body_text: "Колко е 12 + 7?").topics.map(&:name).should eq([ "Събиране и изваждане" ])
    end

    it "raises on an unknown topic" do
      expect { ProblemSeeds.import([ problems.first.merge("topic" => "Астрономия") ], topics) }.
        to raise_error(/Unknown topic/)
    end

    # Hints ship inside the problem file because the corpus is authored outside
    # the app; typing 22.6k ladders into the admin form was never going to
    # happen. They arrive reviewed, like the explanations beside them.
    it "loads a hint ladder and marks it reviewed" do
      ProblemSeeds.import([ problems.first.merge("hints" => [ "Раздели на десетки.", "12 + 7 е 10 + 2 + 7." ]) ], topics)

      hint = Question.find_by(body_text: "Колко е 12 + 7?").hint
      hint.ladder.should eq([ "Раздели на десетки.", "12 + 7 е 10 + 2 + 7." ])
      hint.should be_reviewed
    end

    it "replaces a ladder on re-import, and leaves it alone when the file has no hints" do
      ProblemSeeds.import([ problems.first.merge("hints" => [ "Първа." ]) ], topics)
      ProblemSeeds.import([ problems.first.merge("hints" => [ "Втора.", "Трета." ]) ], topics)

      question = Question.find_by(body_text: "Колко е 12 + 7?")
      question.hint.ladder.should eq([ "Втора.", "Трета." ])

      # A file that predates the key must not wipe what is already there.
      ProblemSeeds.import([ problems.first ], topics)
      question.reload.hint.ladder.should eq([ "Втора.", "Трета." ])

      # An empty list is how a file says "drop them".
      ProblemSeeds.import([ problems.first.merge("hints" => []) ], topics)
      question.reload_hint.should be_nil
    end

    it "round-trips a ladder through export" do
      ProblemSeeds.import([ problems.first.merge("hints" => [ "Раздели на десетки." ]) ], topics)

      Dir.mktmpdir do |dir|
        ProblemSeeds.export(problems_path: File.join(dir, "problems.yml"), topics_path: File.join(dir, "topics.yml"))
        row = YAML.safe_load_file(File.join(dir, "problems.yml")).fetch("problems").first

        row["hints"].should eq([ "Раздели на десетки." ])
      end
    end

    it "is idempotent, and does not stack multiple-choice options" do
      ProblemSeeds.import(problems, topics)
      second = ProblemSeeds.import(problems, topics)

      second[:created].should eq(0)
      second[:updated].should eq(3)
      Question.count.should eq(3)
      Question.find_by(answer_type: :multiple_choice).possible_answers.count.should eq(3)
    end

    # Every dice problem reads „Колко точки има на зарчето?“: a picture problem
    # is its text and its pictures, or the second variant would overwrite the first.
    it "keeps picture problems with the same text apart, and finds each again by its pictures" do
      dice = ->(n) do
        { "text" => "Колко точки има на зарчето?", "topic" => "Числа и редици", "elo" => 300, "explanation" => "Брой точките.",
          "widget" => { "widget" => "picture_choice",
                        "params" => { "scene" => [ { "k" => "dice", "n" => n, "s" => 72 } ], "layout" => "row",
                                      "tiles" => [ n, n + 1 ].each_with_index.map { |v, i| { "id" => "t#{i}", "say" => v.to_s, "pic" => [ { "k" => "num", "v" => v.to_s } ] } } },
                        "solution" => { "tile" => "t0" } } }
      end
      first = ProblemSeeds.import([ dice.(3), dice.(4) ], topics)
      again = ProblemSeeds.import([ dice.(3), dice.(4) ], topics)

      first[:created].should eq(2)
      again[:created].should eq(0)
      again[:updated].should eq(2)
      Question.where("grading->>'widget' = 'picture_choice'").count.should eq(2)
    end

    it "does not match a picture problem to a plain problem with the same text" do
      plain = { "text" => "Колко точки има на зарчето?", "topic" => "Числа и редици", "answer" => "3", "elo" => 300 }
      pictured = plain.except("answer").merge(
        "widget" => { "widget" => "picture_choice",
                      "params" => { "tiles" => [ { "id" => "t0", "pic" => [] }, { "id" => "t1", "pic" => [] } ] },
                      "solution" => { "tile" => "t1" } })

      ProblemSeeds.import([ plain ], topics)
      ProblemSeeds.import([ pictured ], topics)[:created].should eq(1)
      Question.count.should eq(2)
    end
  end

  # The starter bank is dev fixture data, but a broken one wastes an afternoon:
  # check it still imports and that every problem accepts its own answer.
  describe "the starter bank" do
    let(:starter) { YAML.safe_load_file(Rails.root.join("db/seeds/starter_problems.yml")).fetch("problems") }
    let(:shipped) do
      %w[starter_problems authored_problems authored_problems_8_12].flat_map do |name|
        path = Rails.root.join("db/seeds/#{name}.yml")
        path.exist? ? YAML.safe_load_file(path).fetch("problems") : []
      end
    end

    it "imports without skipping anything" do
      stats = ProblemSeeds.import(starter, ProblemSeeds.import_topics(topics_file))

      stats[:skipped].should eq(0)
      stats[:created].should eq(starter.size)
    end

    it "grades every problem correct when given its own answer" do
      ProblemSeeds.import(starter, ProblemSeeds.import_topics(topics_file))

      Question.published.where.not(answer_type: :free_text).each do |question|
        raw = case question.answer_type
        when "exact_value" then { value: question.grading["expected"] }
        when "multiple_choice" then { selected_ids: question.correct_possible_answers.map(&:id) }
        when "interactive" then { state: Widgets.mask_state(question.widget_type, question.grading["solution"], question.id).to_json }
        end

        Grading.grade(question: question, raw: raw).correct.should be(true), question.body_text
      end
    end

    # Coverage is a property of the shipped content as a whole, not of the
    # starter file alone: the hardest leaves are filled by the authored banks. A leaf with no questions is a dead end for the session composer's
    # frontier, so this guards every leaf, whichever file supplies it.
    # arithmetic_facts.yml is skipped — it only touches two topics and adds
    # thousands of rows to the import.
    it "covers every leaf topic, all four answer types and the hand-authored widgets" do
      ProblemSeeds.import(shipped, ProblemSeeds.import_topics(topics_file))

      Topic.where.not(parent_id: nil).joins(:questions).distinct.count.should eq(Topic.where.not(parent_id: nil).count)
      Question.distinct.pluck(:answer_type).sort.should eq(Question.answer_types.keys.sort)
      # These files are hand-written, so they use the widgets the authoring form
      # can build. The generated corpus covers the whole registry — see
      # spec/services/ladder_corpus_spec.rb.
      Question.interactive.map(&:widget_type).uniq.sort.should eq(QuestionFormParams::EDITABLE_WIDGETS.sort)
    end

    # Difficulty is the rating and nothing else — there are no school grades in
    # the model — so the starter bank has to span the range the dispatcher
    # searches, not a list of grades.
    it "spans the rating range without letting one shape dominate" do
      elos = starter.map { |problem| problem["elo"] }
      elos.min.should be <= 700
      elos.max.should be >= 1400
      elos.uniq.size.should be >= 20

      shapes = starter.group_by { |problem| ProblemSeeds.shape_of(problem["text"]) }
      shapes.values.map(&:size).max.should be <= ProblemSeeds::MAX_PER_SHAPE
    end
  end

  describe "exporting" do
    let(:dir) { Rails.root.join("tmp/problem_seeds_spec") }

    after { FileUtils.rm_rf(dir) }

    def export(max_per_shape: ProblemSeeds::MAX_PER_SHAPE)
      ProblemSeeds.export(
        problems_path: dir.join("problems.yml"),
        topics_path: dir.join("topics.yml"),
        max_per_shape: max_per_shape
      )
    end

    it "round-trips a question through the problem file" do
      topics = ProblemSeeds.import_topics(topics_file)
      ProblemSeeds.import([
        { "text" => "Колко е 12 + 7?", "topic" => "Събиране и изваждане", "answer" => "19",
          "elo" => 700 }
      ], topics)

      export

      YAML.safe_load_file(dir.join("problems.yml")).fetch("problems").should eq([
        { "text" => "Колко е 12 + 7?", "topic" => "Събиране и изваждане", "elo" => 700,
          "answer" => "19" }
      ])
    end

    it "writes the topic tree even when the bank is empty" do
      ProblemSeeds.import_topics(topics_file)

      export.should eq(0)

      written = YAML.safe_load_file(dir.join("topics.yml"))
      written.fetch("topics").should eq(YAML.safe_load_file(topics_file).fetch("topics"))
      written.fetch("prerequisites").should eq(YAML.safe_load_file(topics_file).fetch("prerequisites"))
    end

    it "thins near-identical problems down to max_per_shape" do
      topics = ProblemSeeds.import_topics(topics_file)
      ProblemSeeds.import((1..10).map do |n|
        { "text" => "Колко е #{n} + 7?", "topic" => "Събиране и изваждане", "answer" => (n + 7).to_s,
          "elo" => 700 + n }
      end, topics)

      export(max_per_shape: 3).should eq(3)

      YAML.safe_load_file(dir.join("problems.yml")).fetch("problems").size.should eq(3)
    end
  end

  it "writes the grade that first teaches a problem, rung by rung" do
    topics = { "Числа и редици" => Topic.find_or_create_by!(name: "Числа и редици") }
    rows = [ 660, 1000 ].map do |elo|
      { "text" => "Кое е по-голямо при #{elo}?", "topic" => "Числа и редици", "elo" => elo, "answer" => "1", "family" => "numbers.compare" }
    end

    ProblemSeeds.import(rows, topics)

    Question.find_by(body_text: "Кое е по-голямо при 660?").taught_from_grade.should eq(1)
    Question.find_by(body_text: "Кое е по-голямо при 1000?").taught_from_grade.should eq(4)
  end
end
