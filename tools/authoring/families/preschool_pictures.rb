# Preschool picture problems: the question is a picture and the answer is a
# picture the child taps (the picture_choice widget). Shared pieces for the
# three files of families that follow it:
#
#   preschool_pictures_numbers.rb  counting, amounts, adding, sharing
#   preschool_pictures_shapes.rb   measuring, space, shapes and solids
#   preschool_pictures_six.rb      time, logic, data, and the year before school
#
# Why they exist: every earlier preschool family (preschool.rb) ended in the
# number pad or in a word to read („на втория ред“, „пиленце“), so a
# five-year-old who could count the apples could not answer. The types were
# chosen from the strands of kindergarten maths (quantity, measurement, space,
# time, shapes) and from abroad: Känguru's „Felix“ level for six-year-olds
# (counting one shape among others, cube buildings), the Russian kindergarten
# sorting game „Найди домик“ and matching halves, dominoes as Singapore maths
# uses them for number bonds, and IXL's pre-K skill groups as a checklist.
#
# Every family has six rungs in three bands, two rungs each: лесно, нормално,
# трудно, the hard band pitched at six-year-olds. The general families sit at
# Preschool::PRE (300-600). The six-year-old families (signs, numbers to 20,
# the clock, coins, sums told by a picture, making ten, the robot) run
# 360-660, a rung higher at each end, so their top rung reaches past the
# first grade's start at 600 (a ladder spans at least 300 points:
# spec/services/ladder_corpus_spec.rb).
#
# Topics are only the four the first grade has (Числа и редици, Събиране и
# изваждане, Текстови задачи, Логически задачи): any other would be held back
# from a preschool child by the grade hold (Dispatcher.held_topic_ids).
module PicFamilies
  module_function

  AREA = "preschool_pictures".freeze
  PRE = Preschool::PRE
  SIX = [ 360, 420, 480, 540, 600, 660 ].freeze
  VARIANTS = 8

  WORDS = %w[нула едно две три четири пет шест седем осем девет десет].freeze

  COLOURS = Pic::COLOURS

  def count_up(from, to) = (from..to).to_a.join(", ")

  def cap(text) = text[0].upcase + text[1..]

  def shuffle(ctx, list) = ctx.sample(list, list.size)

  # n and k - 1 other numbers in lo..hi, nearest first, in a random order.
  def near(ctx, n, k, lo: 0, hi: 10)
    found = [ n ]
    distance = 1
    while found.size < k && distance < 25
      shuffle(ctx, [ n - distance, n + distance ]).each do |value|
        found << value if value.between?(lo, hi) && found.size < k
      end
      distance += 1
    end
    shuffle(ctx, found)
  end

  # Number cards to tap, the right one among its neighbours.
  def number_tiles(ctx, n, lo: 0, hi: 10, k: 3)
    near(ctx, n, k, lo: lo, hi: hi).map { |value| { pic: Pic.num(value), ok: value == n, say: value.to_s } }
  end

  def squares(count) = count == 1 ? "едно квадратче" : "#{count} квадратчета"
end
