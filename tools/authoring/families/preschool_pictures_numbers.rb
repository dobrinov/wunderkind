# Preschool picture problems: counting, amounts, adding and sharing.
# See preschool_pictures.rb for why these exist and how they are banded.

# ------------------------------------------------------------------ Колко са? ---

Authoring.family "pic.count", topic: "Числа и редици", area: PicFamilies::AREA,
                 variants: PicFamilies::VARIANTS, rungs: PicFamilies::PRE do |c|
  thing = c.pick(Preschool::THINGS)
  n = c.int(c.by_level([ 1..3, 2..5, 4..7, 5..8, 6..10, 4..8 ]))

  if c.level == 5
    other = c.pick(Preschool::THINGS - [ thing ])
    extra = c.int(2..4)
    items = PicFamilies.shuffle(c, ([ [ Pic.emoji(thing.emoji, 30), 30 ] ] * n) + ([ [ Pic.emoji(other.emoji, 30), 30 ] ] * extra))
    scene = Pic.scatter(c, items, width: 190, height: 130)
    text = "Колко са #{thing.the_many}?"
  elsif c.level < 3
    scene = Pic.row(thing.emoji, n, 36)
    text = "Колко #{thing.many} има?"
  else
    scene = Pic.scatter(c, [ [ Pic.emoji(thing.emoji, 32), 32 ] ] * n, width: 180, height: 120)
    text = "Колко #{thing.many} има?"
  end

  c.q(
    text: text,
    widget: WidgetKit.picture_choice(tiles: PicFamilies.number_tiles(c, n, lo: 1), scene: [ scene ]),
    explanation: Explain.build(
      idea: "Посочваме всяка картинка с пръст и я броим точно по веднъж.",
      steps: [ "Броим: #{PicFamilies.count_up(1, n)}.", "Последното число, което казахме, е #{n}. Толкова са." ],
      answer: thing.count(n),
      check: "Броим още веднъж, но от другия край. Пак излиза #{n}.",
      watch: c.level == 5 ? "Броим само #{thing.the_many}. Другите картинки не се броят." : "Не пропускаме картинка и не броим една и съща два пъти."
    ),
    hints: [ "Посочвай всяка картинка с пръст, докато броиш." ]
  )
end

# ------------------------------------------------------------- Покажи толкова ---

Authoring.family "pic.show", topic: "Числа и редици", area: PicFamilies::AREA,
                 variants: PicFamilies::VARIANTS, rungs: PicFamilies::PRE do |c|
  n = c.int(c.by_level([ 1..3, 2..4, 3..6, 3..6, 5..9, 4..9 ]))
  thing = c.pick(Preschool::THINGS)
  values = PicFamilies.near(c, n, 3, lo: 1, hi: c.level < 4 ? 6 : 10)

  draw = lambda do |value, index|
    kind = c.by_level([ :row, :row, :row, :dice, :frame, %i[row dice frame][index % 3] ])
    if kind == :dice && value <= 6 then Pic.dice(value, 64)
    elsif %i[dice frame].include?(kind) then Pic.frame(value, 130)
    else Pic.row(thing.emoji, value, 26)
    end
  end

  c.q(
    text: "Посочи картинката, на която има #{n}.",
    widget: WidgetKit.picture_choice(
      scene: [ Pic.num(n, big: true) ],
      tiles: values.each_with_index.map { |value, i| { pic: draw.(value, i), ok: value == n, say: value.to_s } }
    ),
    explanation: Explain.build(
      idea: "Числото казва колко трябва да има. Броим на всяка картинка и търсим точно #{n}.",
      steps: [ "Броим на всяка картинка: #{values.join(', ')}.", "Само на една има точно #{n}." ],
      answer: "картинката с #{n}",
      check: "Броим още веднъж на избраната картинка: #{PicFamilies.count_up(1, n)}.",
      watch: c.level >= 3 ? "Точките на зарчето и в рамката се броят като всички други картинки." : "Търсим точно #{n}, не повече и не по-малко."
    ),
    hints: [ "Преброй на всяка картинка поотделно." ]
  )
end

# -------------------------------------------------------------------- Зарчета ---

Authoring.family "pic.dice", topic: "Числа и редици", area: PicFamilies::AREA,
                 variants: PicFamilies::VARIANTS, rungs: PicFamilies::PRE do |c|
  if c.level < 4
    a = c.int(c.by_level([ 1..3, 1..6, 1..6, 3..6 ]))
    b = 0
  else
    a = c.int(1..5)
    b = c.int(1..[ 6, (c.level == 4 ? 8 : 10) - a ].min)
  end
  n = a + b
  two = b.positive?
  flash = c.level >= 2 && c.level != 4

  text =
    if flash then two ? "Погледни бързо. Колко точки има на двете зарчета?" : "Погледни бързо. Колко точки има на зарчето?"
    else two ? "Колко точки има на двете зарчета общо?" : "Колко точки има на зарчето?"
    end
  scene = [ Pic.dice(a, 90) ]
  scene << Pic.dice(b, 90) if two

  c.q(
    text: text,
    widget: WidgetKit.picture_choice(scene: scene, flash: flash, tiles: PicFamilies.number_tiles(c, n, lo: 1, hi: 12)),
    explanation: Explain.build(
      idea: "Точките на зарчето са подредени винаги по един и същ начин, затова се познават с един поглед.",
      steps: two ? [ "На първото зарче има #{a}, на второто #{b}.", "#{a} и #{b} са #{n}." ] : [ "Точките са подредени като за #{n}.", "Броим ги: #{PicFamilies.count_up(1, n)}." ],
      answer: "#{n} точки",
      check: two ? "Броим всички точки една по една: #{PicFamilies.count_up(1, n)}." : "Сравняваме с друго зарче с #{n} точки. Изглеждат еднакво.",
      watch: flash ? "Зарчето се скрива бързо. Запомняме как са подредени точките, не ги броим една по една." : "Не броим една точка два пъти."
    ),
    hints: [ "Как са подредени точките? Познаваш ли тази подредба?" ]
  )
end

# -------------------------------------------------------------- Рамка за десет ---

Authoring.family "pic.frame", topic: "Числа и редици", area: PicFamilies::AREA,
                 variants: PicFamilies::VARIANTS, rungs: PicFamilies::PRE do |c|
  n = c.int(c.by_level([ 1..5, 3..7, 5..10, 6..9, 3..8, 2..9 ]))
  colour = c.pick(%w[#e11d48 #5048e5 #16a34a])

  if c.level < 4
    text = "Колко точки има в рамката?"
    answer = n
    steps = n > 5 ? [ "Горният ред е пълен. Това са 5.", "Долу има още #{n - 5}. 5 и #{n - 5} са #{n}." ] : [ "Броим точките: #{PicFamilies.count_up(1, n)}." ]
    watch = "Цял ред в рамката е 5. Не е нужно да го броим наново."
  elsif c.level == 4
    text = "Колко места в рамката са празни?"
    answer = 10 - n
    steps = [ "В рамката има 10 места.", "Пълни са #{n}, празни остават #{10 - n}." ]
    watch = "Броим празните места, а не точките."
  else
    text = "Колко още точки трябват, за да станат 10?"
    answer = 10 - n
    steps = [ "Има #{n} точки.", "До 10 липсват #{10 - n}, колкото са празните места." ]
    watch = "Отговорът е колко липсват, а не колко има."
  end

  c.q(
    text: text,
    widget: WidgetKit.picture_choice(scene: [ Pic.frame(n, 230, colour: colour) ], tiles: PicFamilies.number_tiles(c, answer)),
    explanation: Explain.build(
      idea: "Рамката има 10 места в два реда по 5. Така 5 и 10 се виждат веднага.",
      steps: steps, answer: answer.to_s,
      check: "Точките и празните места заедно са #{n} + #{10 - n} = 10.",
      watch: watch
    ),
    hints: [ "Колко места има в един ред на рамката?" ]
  )
end

# ---------------------------------------------------------- Къде има повече? ---

Authoring.family "pic.more", topic: "Числа и редици", area: PicFamilies::AREA,
                 variants: PicFamilies::VARIANTS, rungs: PicFamilies::PRE do |c|
  thing = c.pick(Preschool::THINGS)
  boxes = [ 2, 2, 2, 3, 2, 3 ][c.level]
  fewer = c.level == 5 || (c.level == 2 && c.coin)
  trap = c.level >= 4
  gap = [ 3, 2, 1, 1, 2, 1 ][c.level]
  base = c.int(1..(8 - (gap * (boxes - 1))))
  values = PicFamilies.shuffle(c, Array.new(boxes) { |i| base + (i * gap) })
  best = fewer ? values.min : values.max
  size = ->(v) { trap ? (v == values.max ? 20 : 40) : 30 }
  word = fewer ? "по-малко" : "повече"

  c.q(
    text: "В коя кутия има #{word} #{thing.many}?",
    widget: WidgetKit.picture_choice(tiles: values.map do |v|
      { pic: Pic.scatter(c, [ [ Pic.emoji(thing.emoji, size.(v)), size.(v) ] ] * v, width: 130, height: 100), ok: v == best, say: v.to_s }
    end),
    explanation: Explain.build(
      idea: "Броим картинките във всяка кутия и сравняваме числата.",
      steps: [ "Във всяка кутия има: #{values.join(', ')}.", "#{fewer ? 'Най-малкото' : 'Най-голямото'} число е #{best}." ],
      answer: "кутията с #{best}",
      check: fewer ? "Свързваме с пръст по една картинка от кутиите. Картинките в кутията с най-малко свършват първи." : "Свързваме с пръст по една картинка от кутиите. В кутията с най-много остават картинки без двойка.",
      watch: trap ? "Гледаме колко са, а не колко са големи. Големите картинки заемат място, но не са повече." : "Търсим #{word}, а не #{fewer ? 'повече' : 'по-малко'}."
    ),
    hints: [ "Преброй картинките във всяка кутия поотделно." ]
  )
end

# ---------------------------------------------------------- Колкото, толкова ---

PIC_PAIRS = [
  %w[🐰 🥕 зайчетата моркови], %w[🐶 🦴 кученцата кокалчета], %w[🐵 🍌 маймунките банана],
  %w[🐭 🧀 мишлетата парчета\ сирене], %w[🐝 🌼 пчелите цветя]
].freeze

Authoring.family "pic.same", topic: "Числа и редици", area: PicFamilies::AREA,
                 variants: PicFamilies::VARIANTS, rungs: PicFamilies::PRE do |c|
  animal, food, animals, foods = c.pick(PIC_PAIRS)
  n = c.int(c.by_level([ 1..3, 2..4, 3..5, 3..6, 4..7, 5..8 ]))
  values = PicFamilies.near(c, n, 3, lo: 1, hi: 9)
  uneven = c.level >= 3
  # Rows spaced so the one with most is not the longest.
  spacing = ->(v) { uneven ? (2 + ((9 - v) * 2.2)).round : 3 }

  c.q(
    text: "Посочи реда, в който има #{foods} точно колкото са #{animals}.",
    widget: WidgetKit.picture_choice(
      scene: [ Pic.row(animal, n, 38) ], layout: "col",
      tiles: values.map { |v| { pic: Pic.row(food, v, 28, spacing: spacing.(v)), ok: v == n, say: v.to_s } }
    ),
    explanation: Explain.build(
      idea: "Даваме на всяко животно по едно. Търсим ред, в който нищо не липсва и нищо не остава.",
      steps: [ "#{PicFamilies.cap(animals)} са #{n}.", "Трябва ни ред с точно #{n}." ],
      answer: "редът с #{n}",
      check: "Свързваме с пръст всяко животно с по едно от реда. Всички имат двойка.",
      watch: uneven ? "Не гледаме колко е дълъг редът, а колко са в него." : "Нито едно животно не трябва да остане без нищо."
    ),
    hints: [ "Колко са животните? Преброй ги първо." ]
  )
end

# ------------------------------------------------------------ Слагаме и махаме ---

Authoring.family "pic.addtake", topic: "Събиране и изваждане", area: PicFamilies::AREA,
                 variants: PicFamilies::VARIANTS, rungs: PicFamilies::PRE do |c|
  thing = c.pick(Preschool::THINGS)
  max = [ 3, 5, 6, 8, 10, 10 ][c.level]
  take = c.level == 3 || (c.level == 4 && c.coin)

  if take
    have = c.int(3..max)
    k = c.int(1..(have - 1))
    left = have - k
    c.q(
      text: "Зачертаните ги взимаме. Колко #{thing.many} остават?",
      widget: WidgetKit.picture_choice(scene: [ Pic.row(thing.emoji, have, 34, crossed: k, width: 280) ], tiles: PicFamilies.number_tiles(c, left)),
      explanation: Explain.build(
        idea: "Изваждаме: от всички махаме зачертаните и броим останалите.",
        steps: [ "Имаше #{have}, взимаме #{k}.", "Броим незачертаните: #{PicFamilies.count_up(1, left)}. #{have} − #{k} = #{left}." ],
        answer: thing.count(left),
        check: "Останалите и взетите заедно са #{left} + #{k} = #{have}.",
        watch: "Отговорът е колко остават, а не колко взехме."
      ),
      hints: [ "Закрий с пръст зачертаните. Колко се виждат още?" ]
    )
  else
    a = c.int(1..(max - 1))
    b = c.int(1..(max - a))
    s = a + b
    second = c.level == 5 ? Pic.num(b, big: true, size: 44) : Pic.row(thing.emoji, b, 32)
    c.q(
      text: c.level == 5 ? "Има #{thing.count(a)} и още #{b}. Колко #{thing.many} стават?" : "Колко #{thing.many} стават?",
      widget: WidgetKit.picture_choice(scene: [ Pic.row(thing.emoji, a, 32), Pic.op("+"), second ], tiles: PicFamilies.number_tiles(c, s, lo: 1)),
      explanation: Explain.build(
        idea: "Събираме: към първите прибавяме още и броим всички заедно.",
        steps: [ "Започваме от #{a} и броим нататък още #{b}: #{PicFamilies.count_up(a + 1, s)}.", "#{a} + #{b} = #{s}." ],
        answer: thing.count(s),
        check: "Броим всички една по една от начало. Пак са #{s}.",
        watch: "Не започваме пак от 1. Продължаваме от #{a}."
      ),
      hints: [ "Колко са първите? Продължи да броиш нататък." ]
    )
  end
end

# --------------------------------------------------------------------- Домино ---

Authoring.family "pic.domino", topic: "Събиране и изваждане", area: PicFamilies::AREA,
                 variants: PicFamilies::VARIANTS, rungs: PicFamilies::PRE do |c|
  case c.level
  when 0, 1
    a = c.int(0..(c.level.zero? ? 2 : 4))
    b = c.int(1..[ 6, (c.level.zero? ? 5 : 8) - a ].min)
    n = a + b
    text = "Колко точки има на доминото общо?"
    widget = WidgetKit.picture_choice(scene: [ Pic.domino(a, b, width: 220) ], tiles: PicFamilies.number_tiles(c, n, lo: 1))
    steps = [ "От едната страна има #{a}, от другата #{b}.", "#{a} и #{b} правят #{n}." ]
    answer = "#{n} точки"
    watch = "Броим точките и от двете страни на чертата."
  when 2
    n = c.int(3..8)
    values = PicFamilies.near(c, n, 3, lo: 2, hi: 10)
    tiles = values.map do |v|
      a = c.int([ 0, v - 6 ].max..[ 6, v ].min)
      { pic: Pic.domino(a, v - a, width: 130), ok: v == n, say: v.to_s }
    end
    text = "Посочи доминото, на което има общо #{n} точки."
    widget = WidgetKit.picture_choice(scene: [ Pic.num(n, big: true) ], tiles: tiles)
    steps = [ "Събираме точките от двете страни на всяко домино.", "Общо #{n} има само на едното." ]
    answer = "доминото с #{n} точки"
    watch = "Не гледаме само едната половина. Броим и двете."
  else
    n = c.int(c.by_level([ nil, nil, nil, 4..5, 5..8, 6..10 ]))
    a = c.int([ 1, n - 6 ].max..[ 6, n - 1 ].min)
    b = n - a
    tiles = if c.level == 3
              PicFamilies.number_tiles(c, b, hi: 6)
    else
              PicFamilies.near(c, b, 3, lo: 1, hi: 6).map { |v| { pic: Pic.dice(v, 64), ok: v == b, say: v.to_s } }
    end
    text = "Общо са #{n} точки. Колко точки има под листчето?"
    widget = WidgetKit.picture_choice(scene: [ Pic.num(n, big: true), Pic.domino(a, b, hide: true, width: 220) ], tiles: tiles)
    steps = [ "#{a} и колко правят #{n}?", "Броим от #{a} нататък до #{n}: #{PicFamilies.count_up(a + 1, n)}. Това са #{b}." ]
    answer = "#{b} точки"
    watch = "Отговорът е колко са скритите, а не колко са всички."
  end

  c.q(
    text: text, widget: widget,
    explanation: Explain.build(
      idea: "Доминото има две половини. Двете части заедно правят цялото.",
      steps: steps, answer: answer,
      check: "Двете половини заедно трябва да дадат общия брой точки.",
      watch: watch
    ),
    hints: [ "Колко точки има на всяка половина на доминото?" ]
  )
end

# -------------------------------------------------------------------- Цифрите ---

Authoring.family "pic.digits", topic: "Числа и редици", area: PicFamilies::AREA,
                 variants: PicFamilies::VARIANTS, rungs: PicFamilies::PRE do |c|
  if c.level == 5
    start = c.pick([ 0, 2 ])
    seq = Array.new(5) { |i| start + (2 * i) }
    hole = c.int(1..3)
    answer = seq[hole]
    scene = seq.each_with_index.flat_map do |value, i|
      [ (i == hole ? Pic.slot : Pic.num(value)), (i < 4 ? Pic.op(",") : nil) ].compact
    end
    c.q(
      text: "Броим през две. Кое число липсва?",
      widget: WidgetKit.picture_choice(scene: scene, tiles: PicFamilies.shuffle(c, [ answer, answer + 1, answer - 1 ]).map { |v| { pic: Pic.num(v), ok: v == answer, say: v.to_s } }),
      explanation: Explain.build(
        idea: "Когато броим през две, всяко следващо число е с 2 по-голямо от предишното.",
        steps: [ "Редицата е #{seq.map { |v| v == answer ? '□' : v }.join(', ')}.", "След #{seq[hole - 1]} идва #{seq[hole - 1]} + 2 = #{answer}." ],
        answer: answer.to_s,
        check: "От #{answer} още 2 напред е #{seq[hole + 1]}, както е в редицата.",
        watch: "Прескачаме едно число. Не броим едно по едно."
      ),
      hints: [ "С колко пораства всяко число в редицата?" ]
    )
  else
    n = c.int(c.by_level([ 1..5, 1..5, 1..9, 1..9, 0..10 ]))
    k = [ 3, 3, 4, 4, 5 ][c.level]
    look_alikes = { 0 => [ 8, 6 ], 1 => [ 7, 4 ], 2 => [ 5, 7 ], 3 => [ 8, 5 ], 4 => [ 1, 7 ], 5 => [ 2, 3 ], 6 => [ 9, 8 ],
                    7 => [ 1, 4 ], 8 => [ 3, 0 ], 9 => [ 6, 8 ], 10 => [ 1, 0 ] }
    chosen = c.level == 4 ? [ n, *look_alikes[n] ] : [ n ]
    pool = (0..10).reject { |v| chosen.include?(v) }.select do |v|
      c.level < 2 ? v.between?(1, 5) : (c.level < 4 ? v.between?(1, 9) : true)
    end
    chosen += c.sample(pool, k - chosen.size)
    c.q(
      text: "Посочи числото #{PicFamilies::WORDS[n]}.",
      widget: WidgetKit.picture_choice(tiles: PicFamilies.shuffle(c, chosen).map { |v| { pic: Pic.num(v), ok: v == n, say: PicFamilies::WORDS[v] } }),
      explanation: Explain.build(
        idea: "Всяко число има своя цифра. Слушаме името на числото и търсим как се пише.",
        steps: [ "#{PicFamilies.cap(PicFamilies::WORDS[n])} се пише така: #{n}.", "Търсим картата с #{n}." ],
        answer: n.to_s,
        check: "Казваме на глас числото на избраната карта. Трябва да чуем „#{PicFamilies::WORDS[n]}“.",
        watch: c.level == 4 ? "Някои цифри си приличат, като 6 и 9 или 1 и 7. Гледаме внимателно." : "Не бързаме. Гледаме цялата цифра."
      ),
      hints: [ "Кажи числата на картите на глас едно по едно." ]
    )
  end
end

# ------------------------------------------------------------------ Пръстчета ---

Authoring.family "pic.fingers", topic: "Числа и редици", area: PicFamilies::AREA,
                 variants: PicFamilies::VARIANTS, rungs: PicFamilies::PRE do |c|
  case c.level
  when 0, 1
    n = c.int(c.level.zero? ? 1..3 : 1..5)
    text = "Колко пръстчета са вдигнати?"
    widget = WidgetKit.picture_choice(scene: [ Pic.hand(n) ], tiles: PicFamilies.number_tiles(c, n, lo: 1))
    steps = [ "Броим вдигнатите пръстчета: #{PicFamilies.count_up(1, n)}.", n == 5 ? "Цяла ръчичка е 5." : "Свитите не броим." ]
    answer = n.to_s
  when 2, 3
    b = c.int(c.level == 2 ? 1..2 : 1..4)
    n = 5 + b
    text = "Колко пръстчета са вдигнати общо?"
    widget = WidgetKit.picture_choice(scene: [ Pic.hand(5), Pic.hand(b) ], tiles: PicFamilies.number_tiles(c, n, lo: 1))
    steps = [ "Едната ръчичка е цяла. Това са 5.", "На другата има #{b}. 5 и #{b} са #{n}." ]
    answer = n.to_s
  when 4
    n = c.int(4..9)
    a = [ 5, n ].min
    b = n - a
    text = "Колко още пръстчета трябва да вдигнем, за да станат 10?"
    widget = WidgetKit.picture_choice(scene: [ Pic.hand(a), Pic.hand(b) ], tiles: PicFamilies.number_tiles(c, 10 - n))
    steps = [ "Вдигнати са #{n}.", "Свитите пръстчета са #{10 - n}. Толкова липсват до 10." ]
    answer = (10 - n).to_s
  else
    n = c.int(6..10)
    text = "Посочи ръчичките, които показват #{n}."
    widget = WidgetKit.picture_choice(
      scene: [ Pic.num(n, big: true) ],
      tiles: PicFamilies.near(c, n, 3, lo: 6, hi: 10).map { |v| { pic: [ Pic.hand(5), Pic.hand(v - 5) ], ok: v == n, say: v.to_s } }
    )
    steps = [ "Цяла ръчичка е 5.", "Трябват още #{n - 5}, значи на другата ръчичка са вдигнати #{n - 5}." ]
    answer = "ръчичките с #{n} пръстчета"
  end

  c.q(
    text: text, widget: widget,
    explanation: Explain.build(
      idea: "Пръстчетата са числа, които винаги носим със себе си. Една ръчичка е 5, двете са 10.",
      steps: steps, answer: answer,
      check: "Вдигаме толкова пръстчета на своите ръце и сравняваме с картинката.",
      watch: "Броим само вдигнатите пръстчета."
    ),
    hints: [ "Колко пръстчета има една цяла ръчичка?" ]
  )
end

# ------------------------------------------------------------- Скачащото зайче ---

Authoring.family "pic.track", topic: "Числа и редици", area: PicFamilies::AREA,
                 variants: PicFamilies::VARIANTS, rungs: PicFamilies::PRE do |c|
  size = c.level.zero? ? 5 : 10
  scene = []

  case c.level
  when 0, 1, 2
    jump = c.int(c.by_level([ 1..3, 1..3, 2..4 ]))
    start = c.int(1..(size - jump))
    finish = start + jump
    move = "скача #{PicFamilies.squares(jump)} напред"
    steps = [ "Тръгваме от #{start} и броим скоковете: #{PicFamilies.count_up(start + 1, finish)}.", "Зайчето стигна до #{finish}." ]
  when 3
    jump = c.int(1..6)
    start = c.int(1..(10 - jump))
    finish = start + jump
    move = "скача напред толкова квадратчета, колкото точки има на зарчето"
    scene = [ Pic.dice(jump, 64) ]
    steps = [ "На зарчето има #{jump}.", "Броим от #{start} нататък: #{PicFamilies.count_up(start + 1, finish)}." ]
  when 4
    jump = c.int(1..4)
    start = c.int((jump + 1)..10)
    finish = start - jump
    move = "скача #{PicFamilies.squares(jump)} назад"
    steps = [ "Назад значи към по-малките числа.", "Броим назад от #{start}: #{Array.new(jump) { |i| start - 1 - i }.join(', ')}." ]
  else
    forward = c.int(2..5)
    start = c.int(1..(10 - forward))
    back = c.int(1..[ 3, start + forward - 1 ].min)
    finish = start + forward - back
    move = "скача #{PicFamilies.squares(forward)} напред и после #{PicFamilies.squares(back)} назад"
    steps = [ "От #{start} напред #{forward}: стига до #{start + forward}.", "После назад #{back}: стига до #{finish}." ]
  end

  tiles = (1..size).map do |square|
    pic = square == start ? [ Pic.emoji("🐰", 22), Pic.num(square) ] : [ Pic.num(square) ]
    { pic: pic, ok: square == finish, say: square.to_s }
  end

  c.q(
    text: "Зайчето е на #{start} и #{move}. Посочи къде ще стигне.",
    widget: WidgetKit.picture_choice(scene: scene, layout: "board", tiles: tiles),
    explanation: Explain.build(
      idea: "Пистата е като числова ос: всеки скок е едно квадратче нататък или назад.",
      steps: steps,
      answer: "квадратчето с #{finish}",
      check: "Посочваме с пръст всеки скок по пистата и стигаме пак до #{finish}.",
      watch: "Квадратчето, от което тръгваме, не се брои като скок."
    ),
    hints: [ "Сложи пръст на зайчето и скачай с него по едно квадратче." ]
  )
end

# ------------------------------------------------------------- Раздели поравно ---

Authoring.family "pic.share", topic: "Текстови задачи", area: PicFamilies::AREA,
                 variants: PicFamilies::VARIANTS, rungs: PicFamilies::PRE do |c|
  thing = c.pick(Preschool::THINGS)
  bears = c.level < 3 ? 2 : (c.level == 5 ? c.pick([ 2, 3 ]) : 3)
  n = c.pick(c.by_level([ [ 2, 4 ], [ 4, 6 ], [ 6, 8, 10 ], [ 3, 6 ], [ 6, 9 ], bears == 2 ? [ 4, 6, 8, 10 ] : [ 6, 9 ] ]))
  each = n / bears
  who = bears == 2 ? "две" : "три"

  if c.level == 5
    c.q(
      text: "Делим #{n} #{thing.many} поравно между #{who} мечета. Колко получава всяко?",
      widget: WidgetKit.picture_choice(scene: [ Pic.row(thing.emoji, n, 30) ], tiles: PicFamilies.number_tiles(c, each, lo: 1)),
      explanation: Explain.build(
        idea: "Поравно значи всяко мече да получи колкото другите.",
        steps: [ "Даваме по едно на всяко мече, докато свършат.", "Всяко мече получава #{each}." ],
        answer: "по #{each}",
        check: "#{Array.new(bears, each).join(' + ')} = #{n}, колкото бяха всички.",
        watch: "Отговорът е колко получава едно мече, а не колко са всички."
      ),
      hints: [ "Давай по едно на всяко мече, докато свършат." ]
    )
  else
    equal = Array.new(bears, each)
    options = [ equal ]
    tries = 0
    while options.size < (c.level.zero? ? 2 : 3) && tries < 60
      tries += 1
      split = Array.new(bears, 0)
      n.times { split[c.int(0...bears)] += 1 }
      options << split unless options.include?(split)
    end
    raise Authoring::Duplicate if options.size < 2

    c.q(
      text: "Посочи чиниите, в които #{n} #{thing.many} са разделени поравно между #{who} мечета.",
      widget: WidgetKit.picture_choice(layout: "col", tiles: PicFamilies.shuffle(c, options).map do |split|
        { pic: Pic.plates(split, thing.emoji), ok: split == equal, say: split.join(" и ") }
      end),
      explanation: Explain.build(
        idea: "Поравно значи всяко мече да получи колкото другите.",
        steps: [ "#{n} разделени на #{who} поравно е по #{each}.", "Търсим чиниите, в които на всяко мече има по #{each}." ],
        answer: "по #{each} на всяко мече",
        check: "#{equal.join(' + ')} = #{n}, колкото бяха всички.",
        watch: "Всички чинии трябва да са еднакви. Не стига само да са използвани всички."
      ),
      hints: [ "Преброй колко има във всяка чиния." ]
    )
  end
end
