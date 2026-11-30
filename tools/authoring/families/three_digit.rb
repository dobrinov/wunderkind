# Събиране и изваждане на трицифрени числа, до 1000.
#
# Every family here is tagged by its name: `three_digit.*`, with both numbers
# three-digit and every result within 1000, so a parent's exercise
# („Трицифрени числа до 1000“, config/exercises.yml) can ask for exactly this
# and never get 12 + 99. The older families that reach three digits
# (add.column_carry, working.column.*) start two-digit on their low rungs.
#
# Every family climbs the same six steps of the written method, so a child who
# slips meets the same step in another form:
#
#   addition                       subtraction
#   0 no carry                     no borrow
#   1 a carry from the ones        a borrow in the ones
#   2 a carry from the tens        a borrow in the tens
#   3 a carry in both              a borrow in both
#   4 both, past a 0 digit         a borrow across a 0 in the tens
#   5 a sum of exactly 1000        from a round hundred or from 1000
#
# The explanations are written out here rather than through ColumnWork,
# because ColumnWork's lines join clauses with a dash.
module ThreeDigit
  RUNGS = [ 780, 850, 920, 990, 1060, 1130 ].freeze
  PLACES = %w[единици десетици стотици хиляди].freeze
  # Into which place a carry goes, or from which a borrow comes.
  INTO = %w[десетиците стотиците хилядите].freeze

  module_function

  def digits(number) = number.to_s.chars.reverse.map(&:to_i)

  # Carries out of the ones, tens and hundreds of a + b.
  def carries(a, b)
    da, db = digits(a), digits(b)
    carry = 0
    (0..2).map { |i| carry = (da.fetch(i, 0) + db.fetch(i, 0) + carry) >= 10 ? 1 : 0 }
  end

  # An addition a + b at this level of the ladder.
  def add_pair(c, level)
    if level == 5
      a = c.int(101..899)
      b = 1000 - a
      raise Authoring::Duplicate if b < 100 || (a % 10).zero?

      return [ a, b ]
    end

    a = c.int(100..899)
    b = c.int(100..899)
    # The last rung before 1000 has a 0 in the tens of one number and a 9 in
    # the other's, so the carry from the ones carries on: 408 + 297.
    if level == 4
      a = (a / 100) * 100 + (a % 10)
      b = (b / 100) * 100 + 90 + (b % 10)
      a, b = b, a if c.coin
    end
    sum = a + b
    raise Authoring::Duplicate if sum > 999
    raise Authoring::Duplicate if [ a, b ].any? { |n| (n % 100).zero? }

    ones, tens, = carries(a, b)
    wanted = [ [ 0, 0 ], [ 1, 0 ], [ 0, 1 ], [ 1, 1 ], [ 1, 1 ] ][level]
    raise Authoring::Duplicate unless [ ones, tens ] == wanted
    # The last rung before 1000 has a 0 in one of the numbers: 408 + 297.
    raise Authoring::Duplicate if level == 4 && ![ a, b ].any? { |n| digits(n)[0..1].include?(0) }
    raise Authoring::Duplicate if level == 3 && [ a, b ].any? { |n| digits(n)[0..1].include?(0) }

    [ a, b ]
  end

  # A subtraction a − b at this level of the ladder.
  def sub_pair(c, level)
    a = case level
    when 4 then c.int(2..9) * 100 + c.int(1..9) # 0 in the tens: 503
    when 5 then c.pick([ 1000, 1000, 900, 800, 700, 600, 500 ])
    else c.int(200..999)
    end
    raise Authoring::Duplicate if a < 200
    b = c.int(100..(a - 100))
    da, db = digits(a), digits(b)
    # A round hundred is a fact, not the method: 300 − 100.
    raise Authoring::Duplicate if level < 5 && (a % 100).zero?
    raise Authoring::Duplicate if (b % 100).zero?
    # Three digits in the answer too, so the method has a hundreds column to do.
    raise Authoring::Duplicate if a - b < 100

    case level
    when 0 then raise Authoring::Duplicate unless (0..2).all? { |i| da[i] >= db[i] }
    when 1 then raise Authoring::Duplicate unless da[0] < db[0] && da[1] - 1 >= db[1]
    when 2 then raise Authoring::Duplicate unless da[0] >= db[0] && da[1] < db[1]
    when 3 then raise Authoring::Duplicate unless da[0] < db[0] && da[1] <= db[1] && da[1] != 0
    when 4 then raise Authoring::Duplicate unless da[0] < db[0]
    when 5 then raise Authoring::Duplicate if (b % 10).zero?
    end
    [ a, b ]
  end

  # The column method for a + b, one line per place.
  def addition_steps(a, b)
    da, db = digits(a), digits(b)
    carry = 0
    steps = (0..2).map do |i|
      sum = da[i] + db[i] + carry
      parts = "#{da[i]} + #{db[i]}#{carry.positive? ? ' + 1 (пренесената)' : ''} = #{sum}"
      line = if sum >= 10
        "#{PLACES[i].capitalize}: #{parts}. Пишем #{sum % 10}, а 1 пренасяме в #{INTO[i]}."
      else
        "#{PLACES[i].capitalize}: #{parts}. Пишем #{sum}."
      end
      carry = sum >= 10 ? 1 : 0
      line
    end
    steps << "Пренесената 1 от стотиците е хиляда: сборът е #{a + b}." if carry.positive?
    steps
  end

  # The column method for a − b, one line per place, borrowing as on paper.
  def subtraction_steps(a, b)
    top, bottom = digits(a), digits(b)
    lines = []
    (0..2).each do |i|
      y = bottom[i]
      if top[i] < y
        j = i + 1
        j += 1 while top[j].zero?
        line = if j == i + 1
          "#{PLACES[i].capitalize}: #{top[i]} − #{y} не става. Заемаме 1 от #{INTO[i]} " \
            "(там остават #{top[j] - 1}), и #{top[i]} става #{top[i] + 10}: #{top[i] + 10} − #{y} = #{top[i] + 10 - y}."
        else
          zeros = (i...(j - 1)).map { |k| INTO[k] }
          "#{PLACES[i].capitalize}: #{top[i]} − #{y} не става, а в #{zeros.join(' и в ')} има 0. Заемаме от #{INTO[j - 1]} " \
            "(там остават #{top[j] - 1}), #{zeros.size > 1 ? 'всяка нула става 9' : 'нулата става 9'}, и #{top[i]} става #{top[i] + 10}: #{top[i] + 10} − #{y} = #{top[i] + 10 - y}."
        end
        top[j] -= 1
        ((i + 1)...j).each { |k| top[k] = 9 }
        top[i] += 10
        lines << line
      else
        lines << "#{PLACES[i].capitalize}: #{top[i]} − #{y} = #{top[i] - y}."
      end
    end
    lines << "Хилядата отгоре вече е заета, така че разликата е #{a - b}." if a == 1000
    lines
  end

  def add_watch(level)
    case level
    when 0 then "Събираме единици с единици, десетици с десетици и стотици със стотици."
    when 1, 2 then "Когато сборът в един разред е 10 или повече, пишем само единиците му, а 1 пренасяме в следващия разред. Забравената пренесена единица е най-честата грешка."
    when 3, 4 then "Тук пренасяме два пъти. Пренесената единица се добавя към следващия разред, дори когато там има 0."
    else "Сбор 1000 значи, че пренасяме във всеки разред: в единиците, в десетиците и в стотиците."
    end
  end

  def sub_watch(level, a, b)
    case level
    when 0 then "Изваждаме долната цифра от горната във всеки разред."
    when 1, 2, 3 then "Не изваждай по-малката цифра от по-голямата, когато горната е по-малка. Заеми 1 от съседния разред."
    else
      a % 100 == 0 || a == 1000 ? "Когато заемаме от 0, нулата става 9, а заемаме от първия разред вляво, в който има цифра различна от 0." :
                                  "В десетиците на #{a} има 0, затова заемаме от стотиците и нулата става 9."
    end
  end
end

Authoring.family "three_digit.add", topic: "Събиране и изваждане", area: "three_digit", variants: 10,
                 rungs: ThreeDigit::RUNGS do |c|
  a, b = ThreeDigit.add_pair(c, c.level)
  sum = a + b
  c.q(
    text: "Пресметни сбора на #{a} и #{b}.",
    answer: Num.ans(sum),
    explanation: Explain.build(
      idea: "Събираме по разреди отдясно наляво: единици, десетици, стотици.",
      steps: ThreeDigit.addition_steps(a, b),
      answer: sum.to_s,
      check: "Изваждаме обратно: #{sum} − #{b} = #{a}.",
      watch: ThreeDigit.add_watch(c.level)
    ),
    hints: [ "Започни от единиците: колко е #{a % 10} + #{b % 10}?" ]
  )
end

Authoring.family "three_digit.sub", topic: "Събиране и изваждане", area: "three_digit", variants: 10,
                 rungs: ThreeDigit::RUNGS do |c|
  a, b = ThreeDigit.sub_pair(c, c.level)
  difference = a - b
  c.q(
    text: "Пресметни разликата на #{a} и #{b}.",
    answer: Num.ans(difference),
    explanation: Explain.build(
      idea: "Изваждаме по разреди отдясно наляво. Когато горната цифра е по-малка, заемаме 1 от съседния разред вляво.",
      steps: ThreeDigit.subtraction_steps(a, b),
      answer: difference.to_s,
      check: "Събираме обратно: #{difference} + #{b} = #{a}.",
      watch: ThreeDigit.sub_watch(c.level, a, b)
    ),
    hints: [ "Започни от единиците: може ли от #{a % 10} да извадиш #{b % 10}?" ]
  )
end

Authoring.family "three_digit.column_add", topic: "Събиране и изваждане", area: "three_digit", variants: 10,
                 rungs: ThreeDigit::RUNGS do |c|
  a, b = ThreeDigit.add_pair(c, c.level)
  sum = a + b
  c.q(
    text: "Запиши едно под друго и събери: #{a} + #{b}.",
    widget: WidgetKit.column_arithmetic(operands: [ a, b ], op: "+"),
    explanation: Explain.build(
      idea: "Пишем числата едно под друго, единици под единици, и събираме колона по колона отдясно наляво.",
      steps: ThreeDigit.addition_steps(a, b),
      answer: sum.to_s,
      check: "Изваждаме обратно: #{sum} − #{b} = #{a}.",
      watch: ThreeDigit.add_watch(c.level)
    ),
    hints: [
      "Започни от единиците: колко е #{a % 10} + #{b % 10}?",
      "Ако сборът в една колона е 10 или повече, напиши само единиците, а 1 пренеси в малката клетка над следващата колона."
    ]
  )
end

Authoring.family "three_digit.column_sub", topic: "Събиране и изваждане", area: "three_digit", variants: 10,
                 rungs: ThreeDigit::RUNGS do |c|
  a, b = ThreeDigit.sub_pair(c, c.level)
  difference = a - b
  c.q(
    text: "Запиши едно под друго и извади: #{a} − #{b}.",
    widget: WidgetKit.column_arithmetic(operands: [ a, b ], op: "−"),
    explanation: Explain.build(
      idea: "Пишем умаляемото отгоре, умалителя отдолу, единици под единици, и изваждаме колона по колона отдясно наляво.",
      steps: ThreeDigit.subtraction_steps(a, b),
      answer: difference.to_s,
      check: "Събираме обратно: #{difference} + #{b} = #{a}.",
      watch: ThreeDigit.sub_watch(c.level, a, b)
    ),
    hints: [
      "Започни от единиците: може ли от #{a % 10} да извадиш #{b % 10}?",
      "Ако горната цифра е по-малка, заеми 1 от съседната колона вляво и запиши в малката клетка какво е останало там."
    ]
  )
end

# The unknown number: each form is solved by the inverse operation, which is
# what this family teaches. Built from an addition a + b = s of the rung's
# level, so the subtraction a form needs has the matching borrows.
Authoring.family "three_digit.missing", topic: "Събиране и изваждане", area: "three_digit", variants: 10,
                 rungs: ThreeDigit::RUNGS do |c|
  a, b = ThreeDigit.add_pair(c, c.level)
  s = a + b
  form = c.int(0..3)

  equation, missing, rule, solve, steps, check = case form
  when 0
    [ "☐ + #{b} = #{s}", a, "Неизвестното събираемо е равно на сбора минус другото събираемо.",
      "#{s} − #{b}", ThreeDigit.subtraction_steps(s, b), "#{a} + #{b} = #{s}" ]
  when 1
    [ "#{a} + ☐ = #{s}", b, "Неизвестното събираемо е равно на сбора минус другото събираемо.",
      "#{s} − #{a}", ThreeDigit.subtraction_steps(s, a), "#{a} + #{b} = #{s}" ]
  when 2
    [ "#{s} − ☐ = #{a}", b, "Неизвестният умалител е равен на умаляемото минус разликата.",
      "#{s} − #{a}", ThreeDigit.subtraction_steps(s, a), "#{s} − #{b} = #{a}" ]
  else
    [ "☐ − #{b} = #{a}", s, "Неизвестното умаляемо е равно на разликата плюс умалителя.",
      "#{a} + #{b}", ThreeDigit.addition_steps(a, b), "#{s} − #{b} = #{a}" ]
  end

  c.q(
    text: "Кое число трябва да стои в квадратчето? #{equation}",
    answer: Num.ans(missing),
    explanation: Explain.build(
      idea: rule,
      steps: [ "Пресмятаме #{solve}." ] + steps,
      answer: missing.to_s,
      check: "Слагаме #{missing} в квадратчето: #{check}. Вярно е.",
      watch: form == 3 ? "Умаляемото е най-голямото число в изваждането, затова тук събираме." : "Тук не събираме двете числа, а изваждаме: търсим част, а не целия сбор."
    ),
    hints: [ form == 3 ? "От кое число като извадиш #{b}, остава #{a}? Помисли с обратното действие." : "Помисли с обратното действие: щом търсиш част, извади." ]
  )
end

# Short stories with a three-digit sum or difference. Nobody in them is named,
# so no verb has to agree with anyone: „донесоха“, „продадоха“.
module ThreeDigitStories
  ADD = [
    ->(a, b) { [ "В училищната библиотека има #{a} книги. Дариха още #{b}. Колко книги има сега в библиотеката?", "книги" ] },
    ->(a, b) { [ "В склада има #{a} кг ябълки. Докараха още #{b} кг. Колко килограма ябълки има сега в склада?", "кг" ] },
    ->(a, b) { [ "На концерта в събота дойдоха #{a} души, а в неделя #{b}. Колко души дойдоха общо за двата дни?", "души" ] },
    ->(a, b) { [ "Първият ден туристите изминаха #{a} км, а вторият ден #{b} км. Колко километра изминаха общо?", "км" ] },
    ->(a, b) { [ "В едната бутилка има #{a} мл сок, а в другата #{b} мл. Колко милилитра сок има в двете бутилки?", "мл" ] },
    ->(a, b) { [ "Сутринта в магазина продадоха #{a} хлебчета, а следобед #{b}. Колко хлебчета продадоха за деня?", "хлебчета" ] }
  ].freeze

  SUB = [
    ->(a, b) { [ "В училищната библиотека имаше #{a} книги. Ученици взеха #{b} за вкъщи. Колко книги останаха в библиотеката?", "книги" ] },
    ->(a, b) { [ "В склада имаше #{a} кг картофи. Продадоха #{b} кг. Колко килограма картофи останаха?", "кг" ] },
    ->(a, b) { [ "Книгата има #{a} страници. Прочетени са #{b}. Колко страници остават до края?", "страници" ] },
    ->(a, b) { [ "В залата има #{a} места. Заети са #{b}. Колко места са свободни?", "места" ] },
    ->(a, b) { [ "Велосипед струва #{a} евро, а тротинетка #{b} евро. С колко евро велосипедът е по-скъп?", "евро" ] },
    ->(a, b) { [ "Едната пътека в парка е дълга #{a} м, а другата #{b} м. С колко метра първата пътека е по-дълга?", "м" ] }
  ].freeze
end

Authoring.family "three_digit.story", topic: "Събиране и изваждане", area: "three_digit", variants: 10,
                 rungs: ThreeDigit::RUNGS do |c|
  if c.coin
    a, b = ThreeDigit.add_pair(c, c.level)
    text, unit = c.pick(ThreeDigitStories::ADD).call(a, b)
    result = a + b
    c.q(
      text: text,
      answer: Num.ans(result),
      explanation: Explain.build(
        idea: "Търсим колко е общо, затова събираме: #{a} + #{b}.",
        steps: ThreeDigit.addition_steps(a, b),
        answer: "#{result} #{unit}",
        check: "Изваждаме обратно: #{result} − #{b} = #{a}.",
        watch: ThreeDigit.add_watch(c.level)
      ),
      hints: [ "Търси се колко е общо. Кое действие ще използваш?" ]
    )
  else
    a, b = ThreeDigit.sub_pair(c, c.level)
    text, unit = c.pick(ThreeDigitStories::SUB).call(a, b)
    result = a - b
    c.q(
      text: text,
      answer: Num.ans(result),
      explanation: Explain.build(
        idea: text.include?("С колко") ? "„С колко повече“ се намира с изваждане: от по-голямото изваждаме по-малкото, #{a} − #{b}." :
                                          "Търсим колко остава, затова изваждаме: #{a} − #{b}.",
        steps: ThreeDigit.subtraction_steps(a, b),
        answer: "#{result} #{unit}",
        check: "Събираме обратно: #{result} + #{b} = #{a}.",
        watch: ThreeDigit.sub_watch(c.level, a, b)
      ),
      hints: [ text.include?("С колко") ? "За да сравниш две числа, извади по-малкото от по-голямото." : "Търси се колко остава. Кое действие ще използваш?" ]
    )
  end
end
