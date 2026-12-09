# Preschool picture problems: measuring, space, shapes and solids. See
# preschool_pictures.rb for why these exist and how the bands run.

module PicShapes
  module_function

  # The house colours by name, as an adjective agreeing with „молив“ (pencil).
  PENCIL = { "#5048e5" => "синият", "#f59e0b" => "жълтият", "#e11d48" => "червеният",
             "#0891b2" => "светлосиният", "#16a34a" => "зеленият", "#9333ea" => "лилавият" }.freeze

  def cubes_word(n) = n == 1 ? "1 кубче" : "#{n} кубчета"

  # Things on the balance, with how the explanation names them. Closed boxes
  # and bags on purpose: nobody knows what they weigh, so only the balance can
  # say, where an apple outweighing a book would fight what a child knows.
  # Feminine nouns only, so the same word reads right as subject and after „от“.
  WEIGHTS = [ %w[📦 кутията], %w[🧺 кошницата], %w[👜 чантата], %w[🎒 раницата],
              %w[🪣 кофата], %w[🛍️ торбата] ].freeze

  ANIMALS = [ %w[🐶 кученцето], %w[🐱 котето], %w[🐰 зайчето], %w[🐻 мечето], %w[🐸 жабчето], %w[🐥 пиленцето] ].freeze
  ANCHORS = [ %w[📦 кутията], %w[🏠 къщичката], %w[🌳 дървото], %w[🪑 стола] ].freeze

  SHADOWS = [ %w[🐈 🐕 🐿️ 🐇 🐁], %w[🐓 🦆 🦢 🦜 🦃], %w[🐘 🦒 🐪 🐄 🐎 🦏], %w[🐬 🐳 🐟 🦈], %w[🚗 🚌 🚲 🚂 ✈️ 🚁] ].freeze
  HALVES = [ %w[🍎 🍓 🍒 🌹 🍅], %w[🦋 🐞 🌼 🌻 🌸], %w[🐳 🐬 🐟 🐠], %w[🏠 ⛺ 🏰 🏡], %w[⭐ 🌙 ☀️ ⚡] ].freeze

  SHAPE_NAME = { "circle" => "кръга", "square" => "квадрата", "tri" => "триъгълника", "rect" => "правоъгълника" }.freeze
  SHAPE_IS = { "circle" => "Кръгът е кръгъл и няма ъгли.", "square" => "Квадратът има четири еднакви страни и четири прави ъгъла.",
               "tri" => "Триъгълникът има три прави страни и три ъгъла.", "rect" => "Правоъгълникът има две дълги и две къси страни." }.freeze

  SOLID_OBJECTS = { "sphere" => %w[⚽ 🏀 🍊 🌍 🎾], "cube" => %w[🎲 🧊 🎁], "cyl" => %w[🥫 🔋 🧻 🥁], "cone" => %w[🍦 🎉] }.freeze
  SOLID_NAME = { "sphere" => "кълбо", "cube" => "куб", "cyl" => "цилиндър", "cone" => "конус" }.freeze
  SOLID_IS = { "sphere" => "Кълбото е кръгло от всички страни и се търкаля накъдето и да го бутнем.",
               "cube" => "Кубът има шест еднакви квадратни стени.",
               "cyl" => "Цилиндърът е кръгъл отгоре и отдолу и прав отстрани.",
               "cone" => "Конусът е кръгъл отдолу и остър отгоре." }.freeze

  # Pieces in units, y down.
  def sq(a) = [ [ 0, 0 ], [ a, 0 ], [ a, a ], [ 0, a ] ]
  def rc(w, h) = [ [ 0, 0 ], [ w, 0 ], [ w, h ], [ 0, h ] ]
  def rt(a) = [ [ 0, 0 ], [ 0, a ], [ a, a ] ]
  def rtm(a) = [ [ a, 0 ], [ a, a ], [ 0, a ] ]
  def roof(w, h) = [ [ 0, h ], [ w / 2.0, 0 ], [ w, h ] ]

  # Every wrong pair has a different area from its target, or (the two
  # rectangles of the big triangle) the same area in pieces with no slanted
  # side, so none of them can be laid over it.
  TARGETS = [
    { name: "квадрат", poly: sq(2), ok: [ [ rc(2, 1), rc(2, 1) ], [ rt(2), rtm(2) ] ],
      bad: [ [ sq(1), sq(1) ], [ rc(2, 1), rc(2, 0.5) ], [ rt(2), sq(1) ] ] },
    { name: "правоъгълник", poly: rc(4, 2), ok: [ [ sq(2), sq(2) ] ],
      bad: [ [ sq(2), sq(1) ], [ rc(2, 1), rc(2, 1) ], [ rt(2), rtm(2) ] ] },
    { name: "къщичка", poly: [ [ 0, 1 ], [ 1, 0 ], [ 2, 1 ], [ 2, 3 ], [ 0, 3 ] ], ok: [ [ sq(2), roof(2, 1) ] ],
      bad: [ [ sq(2), sq(2) ], [ rc(2, 1), roof(2, 1) ], [ sq(2), roof(1, 1) ] ] },
    { name: "триъгълник", poly: [ [ 0, 2 ], [ 2, 0 ], [ 4, 2 ] ], ok: [ [ rtm(2), rt(2) ] ],
      bad: [ [ rt(2), rt(1) ], [ rc(2, 1), rc(2, 1) ], [ sq(2), roof(2, 1) ] ] }
  ].freeze

  # The tiles' pictures, refusing two that look the same: a tap on either
  # would have to be right.
  def distinct!(tiles)
    raise Authoring::Duplicate if tiles.map { |tile| tile[:pic] }.uniq.size != tiles.size

    tiles
  end
end

# ---------------------------------------------------------------- Измерване ---

Authoring.family "pic.pencils", topic: "Логически задачи", area: PicFamilies::AREA, variants: PicFamilies::VARIANTS,
                 rungs: PicFamilies::PRE do |c|
  count = c.by_level([ 2, 3, 3, 4, 4, 5 ])
  gap = c.by_level([ 0.3, 0.22, 0.16, 0.12, 0.1, 0.08 ]) * 300
  short = c.level >= 2 && c.coin
  lengths = nil
  40.times do
    draw = Array.new(count) { c.int(120..300) }
    next if draw.combination(2).any? { |a, b| (a - b).abs < gap }

    lengths = draw
    break
  end
  raise Authoring::Duplicate unless lengths

  colours = c.sample(PicFamilies::COLOURS, count)
  best = short ? lengths.min : lengths.max
  name = PicShapes::PENCIL.fetch(colours[lengths.index(best)])
  word = short ? "най-късия" : "най-дългия"
  unaligned = c.level >= 4

  c.q(
    text: "Посочи #{word} молив.",
    widget: WidgetKit.picture_choice(
      layout: "col",
      tiles: lengths.each_with_index.map do |length, i|
        { pic: Pic.pencil(length, unaligned ? c.int(0..(310 - length)) : 0, colours[i]), ok: length == best,
          say: "#{PicShapes::PENCIL.fetch(colours[i])} молив" }
      end
    ),
    explanation: Explain.build(
      idea: "Сравняваме колко е дълъг всеки молив, от единия му край до другия.",
      steps: [
        unaligned ? "Моливите не започват на едно място, затова гледаме и двата края на всеки молив." : "Моливите започват на едно място, затова гледаме докъде стига всеки.",
        "#{PicFamilies.cap(short ? 'най-къс' : 'най-дълъг')} е #{name} молив."
      ],
      answer: "#{name} молив",
      check: "Мислено слагаме моливите един до друг от едно място. #{PicFamilies.cap(name)} молив #{short ? 'свършва най-рано' : 'стига най-далеч'}.",
      watch: unaligned ? "Не гледаме къде свършва моливът, а колко е дълъг от край до край." : "Търсим #{word} молив, а не най-дебелия или най-цветния."
    ),
    hints: [ unaligned ? "Сравни дължините от край до край, а не къде свършват моливите." : "Моливите започват на едно място. Виж докъде стига всеки." ]
  )
end

Authoring.family "pic.towers", topic: "Логически задачи", area: PicFamilies::AREA, variants: PicFamilies::VARIANTS,
                 rungs: PicFamilies::PRE do |c|
  count = c.by_level([ 2, 3, 3, 3, 4, 4 ])
  heights = c.sample((1..c.by_level([ 4, 5, 6, 7, 7, 7 ])).to_a, count)
  colours = c.sample(PicFamilies::COLOURS, count)
  tiles = ->(ok) { heights.each_with_index.map { |h, i| { pic: Pic.tower(h, colours[i]), ok: ok.(h), say: PicShapes.cubes_word(h) } } }

  if c.level < 3
    low = c.level == 2 && c.coin
    best = low ? heights.min : heights.max
    word = low ? "най-ниската" : "най-високата"
    c.q(
      text: "Посочи #{word} кула.",
      widget: WidgetKit.picture_choice(layout: "bottom", tiles: tiles.(->(h) { h == best })),
      explanation: Explain.build(
        idea: "Кулите стоят на един под, затова гледаме докъде стига върхът на всяка.",
        steps: [ "Броим кубчетата отдолу нагоре във всяка кула: #{heights.join(', ')}.",
                 "#{PicFamilies.cap(word)} кула има #{PicShapes.cubes_word(best)}." ],
        answer: "кулата с #{PicShapes.cubes_word(best)}",
        check: "Слагаме пръст на върха на всяка кула. #{low ? 'Най-ниско' : 'Най-високо'} е върхът на тази с #{PicShapes.cubes_word(best)}.",
        watch: low ? "Търсим най-ниската, а не най-високата кула." : "Гледаме височината, а не цвета на кулата."
      ),
      hints: [ "Виж докъде стига върхът на всяка кула." ]
    )
  else
    target = c.pick(heights)
    grey = c.level < 5
    c.q(
      text: grey ? "Посочи кулата, висока колкото сивата кула." : "Посочи кулата с #{PicShapes.cubes_word(target)}.",
      widget: WidgetKit.picture_choice(layout: "bottom", scene: [ grey ? Pic.tower(target, "#666680") : Pic.num(target, big: true) ],
                                       tiles: tiles.(->(h) { h == target })),
      explanation: Explain.build(
        idea: grey ? "Две кули са еднакво високи, когато имат еднакъв брой еднакви кубчета." : "Броим кубчетата на всяка кула и търсим числото #{target}.",
        steps: [ grey ? "Броим кубчетата на сивата кула: #{PicFamilies.count_up(1, target)}." : "Търсим кула с #{PicShapes.cubes_word(target)}.",
                 "Броим кубчетата на цветните кули: #{heights.join(', ')}.",
                 "Само една кула има #{PicShapes.cubes_word(target)}." ],
        answer: "кулата с #{PicShapes.cubes_word(target)}",
        check: "Броим още веднъж отгоре надолу. Пак излиза #{target}.",
        watch: "Броим всяко кубче точно по веднъж, като започнем от най-долното."
      ),
      hints: [ grey ? "Преброй кубчетата на сивата кула. После търси цветна кула със същия брой." : "Преброй кубчетата на всяка кула отдолу нагоре." ]
    )
  end
end

Authoring.family "pic.balance", topic: "Логически задачи", area: PicFamilies::AREA, variants: PicFamilies::VARIANTS,
                 rungs: PicFamilies::PRE do |c|
  pan = lambda do |heavy, light|
    c.coin ? Pic.balance(heavy.first, light.first, "L") : Pic.balance(light.first, heavy.first, "R")
  end

  if c.level < 3
    a, b = c.sample(PicShapes::WEIGHTS, 2)
    left_heavy = c.coin
    heavy, light = left_heavy ? [ a, b ] : [ b, a ]
    ask_light = c.level >= 1 && c.coin
    answer = ask_light ? light : heavy
    scene = [ Pic.balance(a.first, b.first, left_heavy ? "L" : "R") ]
    tiles = c.sample([ a, b ], 2).map { |o| { pic: Pic.emoji(o.first, 52), ok: o == answer, say: o.last } }
    c.q(
      text: "Посочи #{ask_light ? 'по-лекото' : 'по-тежкото'}.",
      widget: WidgetKit.picture_choice(scene: scene, tiles: tiles),
      explanation: Explain.build(
        idea: "На везната по-тежкото тегли блюдото си надолу, а по-лекото остава горе.",
        steps: [ "Надолу е блюдото с #{heavy.last} #{heavy.first}, значи #{heavy.last} тежи повече.",
                 "Горе е блюдото с #{light.last} #{light.first}, значи #{light.last} тежи по-малко." ],
        answer: "#{answer.last} #{answer.first}",
        check: "Ако махнем #{heavy.last}, другото блюдо ще падне надолу.",
        watch: "Гледаме везната, а не колко голямо изглежда нещото. Малко нещо може да тежи много."
      ),
      hints: [ "Кое блюдо на везната е по-ниско?" ]
    )
  else
    size = c.level == 5 ? 4 : 3
    chain = c.sample(PicShapes::WEIGHTS, size) # heaviest first
    ask_light = c.level == 5 ? c.coin : c.level == 4
    answer = ask_light ? chain.last : chain.first
    scene = chain.each_cons(2).map { |heavy, light| pan.(heavy, light) }
    scene = c.sample(scene, scene.size)
    tiles = c.sample(chain, size).map { |o| { pic: Pic.emoji(o.first, 52), ok: o == answer, say: o.last } }
    order = chain.map { |o| "#{o.last} #{o.first}" }
    c.q(
      text: "Посочи #{ask_light ? 'най-лекото' : 'най-тежкото'}.",
      widget: WidgetKit.picture_choice(scene: scene, tiles: tiles),
      explanation: Explain.build(
        idea: "Всяка везна казва кое от двете е по-тежко. Нареждаме нещата от най-тежкото до най-лекото.",
        steps: chain.each_cons(2).map { |heavy, light| "#{PicFamilies.cap(heavy.last)} тежи повече от #{light.last}." } +
               [ "Нареждаме: #{order.join(', после ')}." ],
        answer: "#{answer.last} #{answer.first}",
        check: "#{PicFamilies.cap(answer.last)} тежи #{ask_light ? 'по-малко' : 'повече'} от всичко друго на везните.",
        watch: "Едно нещо е на две везни. Свързваме везните през него."
      ),
      hints: [ "Намери нещото, което е на две везни. Какво казва всяка от тях за него?" ]
    )
  end
end

Authoring.family "pic.sizes", topic: "Логически задачи", area: PicFamilies::AREA, variants: PicFamilies::VARIANTS,
                 rungs: PicFamilies::PRE do |c|
  char = c.pick(%w[🐟 🍎 ⭐ 🌸 🎈 🐢 🍓 🚗 🐞 🍄])
  count = c.by_level([ 4, 5, 5, 5, 6, 6 ])
  down = [ 3, 5 ].include?(c.level)
  low, span = c.level >= 4 ? [ 24, 32 ] : [ 20, 44 ]
  sizes = Array.new(count) { |i| low + (i * span / (count - 1.0)).round }
  sizes.reverse! if down
  hole = c.level < 2 ? count - 1 : c.int(1..(count - 2))
  answer = sizes[hole]
  others = [ sizes[[ hole - 1, 0 ].max], sizes[[ hole + 1, count - 1 ].min], sizes.first, sizes.last ].uniq - [ answer ]
  options = c.sample([ answer ] + others.first(2), [ others.size, 2 ].min + 1)
  raise Authoring::Duplicate if options.size < 3

  scene = sizes.each_with_index.map { |s, i| i == hole ? Pic.slot : Pic.emoji(char, s) }
  grow = down ? "намаляват" : "растат"

  c.q(
    text: "Картинките #{grow} една по една. Коя картинка трябва да е на празното място?",
    widget: WidgetKit.picture_choice(scene: scene, tiles: options.map { |s| { pic: Pic.emoji(char, s), ok: s == answer } }),
    explanation: Explain.build(
      idea: "Картинките са наредени по големина: всяка е с една стъпка #{down ? 'по-малка' : 'по-голяма'} от предишната.",
      steps: [
        hole == count - 1 ? "Празното място е последно, затова там трябва най-#{down ? 'малката' : 'голямата'} картинка." : "На празното място трябва картинка, #{down ? 'по-малка' : 'по-голяма'} от тази преди него и #{down ? 'по-голяма' : 'по-малка'} от тази след него.",
        "Такава е само една от картинките за избор."
      ],
      answer: "картинката, която е точно между съседите си",
      check: "Плъзгаме пръст по реда: картинките #{grow} без скок и без повторение.",
      watch: "Другите картинки за избор вече ги има в реда. Една и съща големина не се повтаря."
    ),
    hints: [ "Виж картинката точно преди празното място. Каква трябва да е следващата?" ]
  )
end

Authoring.family "pic.glasses", topic: "Логически задачи", area: PicFamilies::AREA, variants: PicFamilies::VARIANTS,
                 rungs: PicFamilies::PRE do |c|
  fills = lambda do |count, gap|
    40.times do
      draw = Array.new(count) { c.int(1..19) / 20.0 }
      return draw unless draw.combination(2).any? { |a, b| (a - b).abs < gap }
    end
    raise Authoring::Duplicate
  end

  case c.level
  when 0, 1, 4
    count = c.by_level([ 2, 3, 0, 0, 4 ])
    levels = fills.(count, c.level == 4 ? 0.1 : 0.25)
    least = c.level.positive? && c.coin
    best = least ? levels.min : levels.max
    c.q(
      text: "Посочи чашата, в която има най-#{least ? 'малко' : 'много'} вода.",
      widget: WidgetKit.picture_choice(layout: "bottom", tiles: levels.map { |f| { pic: Pic.glass(f), ok: f == best } }),
      explanation: Explain.build(
        idea: "Чашите са еднакви, затова сравняваме докъде стига водата във всяка.",
        steps: [ "Гледаме синята вода във всяка чаша.", "#{least ? 'Най-ниско' : 'Най-високо'} стига водата в една от тях. В нея има най-#{least ? 'малко' : 'много'} вода." ],
        answer: "чашата с най-#{least ? 'ниската' : 'високата'} вода",
        check: "Слагаме пръст на нивото на водата във всяка чаша и ги сравняваме.",
        watch: c.level == 4 ? "Нивата са близки. Гледаме внимателно коя линия е #{least ? 'най-ниско' : 'най-високо'}." : "Търсим най-#{least ? 'малко' : 'много'} вода, а не обратното."
      ),
      hints: [ "Чашите са еднакви. Сравни докъде стига водата." ]
    )
  when 2
    full = c.coin
    order = PicFamilies.shuffle(c, [ 0, 0.5, 1, 0.25 ])
    c.q(
      text: "Посочи #{full ? 'пълната' : 'празната'} чаша.",
      widget: WidgetKit.picture_choice(layout: "bottom", tiles: order.map { |f| { pic: Pic.glass(f), ok: f == (full ? 1 : 0) } }),
      explanation: Explain.build(
        idea: "Пълната чаша е пълна с вода до горе, а празната няма никаква вода.",
        steps: [ "Гледаме всяка чаша.", full ? "Само в една водата стига до самия ръб." : "Само в една няма нито капка вода." ],
        answer: full ? "чашата с вода до горе" : "чашата без вода",
        check: full ? "В пълната чаша не можем да налеем повече вода." : "От празната чаша не можем да отпием нищо.",
        watch: "Чашата, пълна до половината, не е нито пълна, нито празна."
      ),
      hints: [ full ? "В коя чаша водата стига до ръба?" : "В коя чаша няма вода?" ]
    )
  when 3
    order = PicFamilies.shuffle(c, [ 0.25, 0.5, 0.75, 1 ])
    c.q(
      text: "Посочи чашата, която е пълна до половината.",
      widget: WidgetKit.picture_choice(layout: "bottom", tiles: order.map { |f| { pic: Pic.glass(f), ok: f == 0.5 } }),
      explanation: Explain.build(
        idea: "Пълна до половината значи водата стига точно до средата на чашата.",
        steps: [ "Мислено делим всяка чаша на горна и долна половина.", "Само в една водата стига точно до средата." ],
        answer: "чашата с вода до средата",
        check: "Над водата има толкова празно място, колкото е водата отдолу.",
        watch: "Чашата с малко вода и чашата с много вода не са пълни до половината."
      ),
      hints: [ "Къде е средата на чашата? Докъде стига водата?" ]
    )
  else
    heights = PicFamilies.shuffle(c, [ 60, 80, 100 ])
    right = c.pick(heights.each_index.select { |i| heights[i] < 100 })
    hr = heights[right]
    levels = heights.each_with_index.map do |h, i|
      if i == right then 0.5
      elsif h > hr then (hr * 0.5 / h).round(3)
      else 0.85
      end
    end
    c.q(
      text: "Посочи чашата, която е пълна до половината.",
      widget: WidgetKit.picture_choice(layout: "bottom", tiles: heights.each_with_index.map { |h, i| { pic: Pic.glass(levels[i], h), ok: i == right } }),
      explanation: Explain.build(
        idea: "Пълна до половината значи водата стига до средата на своята чаша, каквато и да е чашата.",
        steps: [ "Чашите са различно високи, затова гледаме всяка поотделно.",
                 "Във високата чаша водата е на същата височина, но не стига до нейната среда.",
                 "Само в една чаша водата стига точно до средата ѝ." ],
        answer: "чашата с вода точно до средата си",
        check: "Над водата в тази чаша има толкова празно място, колкото е водата.",
        watch: "Не сравняваме водата между чашите, а всяка чаша със самата нея."
      ),
      hints: [ "Намери средата на всяка чаша поотделно." ]
    )
  end
end

# -------------------------------------------------------------- Пространство ---

Authoring.family "pic.where", topic: "Логически задачи", area: PicFamilies::AREA, variants: PicFamilies::VARIANTS,
                 rungs: PicFamilies::PRE do |c|
  if c.level == 5
    row = c.sample(PicShapes::ANIMALS, 5)
    i = c.int(1..3)
    before, middle, after = row[i - 1], row[i], row[i + 1]
    next c.q(
      text: "Кое животно е между #{before.last} и #{after.last}?",
      widget: WidgetKit.picture_choice(tiles: row.each_with_index.map { |a, j| { pic: Pic.emoji(a.first, 48), ok: j == i, say: a.last, plain: true } }),
      explanation: Explain.build(
        idea: "„Между“ значи от едната страна е едното, а от другата страна е другото.",
        steps: [ "Намираме #{before.last} #{before.first} и #{after.last} #{after.first}.", "Точно между тях стои #{middle.last} #{middle.first}." ],
        answer: "#{middle.last} #{middle.first}",
        check: "От едната страна на #{middle.last} е #{before.last}, а от другата е #{after.last}.",
        watch: "Търсим животното точно между двете, а не до едното от тях."
      ),
      hints: [ "Намери първо двете животни от въпроса." ]
    )
  end

  anchor = c.pick(PicShapes::ANCHORS)
  cells = { "n" => 2, "s" => 8, "w" => 4, "e" => 6 }
  words = { "n" => "над", "s" => "под", "w" => "вляво от", "e" => "вдясно от" }
  used =
    case c.level
    when 0 then %w[n s]
    when 1 then [ "n", "s", c.pick(%w[w e]) ]
    else %w[n s w e]
    end
  pool =
    case c.level
    when 0, 1, 2 then used & %w[n s]
    when 3 then used & %w[w e]
    else used
    end
  asked = c.pick(pool)
  animals = c.sample(PicShapes::ANIMALS, used.size)
  answer = animals[used.index(asked)]
  side = %w[w e].include?(asked)
  text = side ? "Гледаме екрана. Кое животно е #{words[asked]} #{anchor.last}?" : "Кое животно е #{words[asked]} #{anchor.last}?"

  c.q(
    text: text,
    widget: WidgetKit.picture_choice(layout: "cross", center: Pic.emoji(anchor.first, 64),
                                     tiles: used.each_with_index.map { |place, i| { pic: Pic.emoji(animals[i].first, 52), ok: place == asked, say: animals[i].last, cell: cells[place], plain: true } }),
    explanation: Explain.build(
      idea: "Тръгваме от #{anchor.last} в средата и гледаме #{ { 'n' => 'нагоре', 's' => 'надолу', 'w' => 'наляво', 'e' => 'надясно' }[asked] }.",
      steps: [ "В средата виждаме #{anchor.last} #{anchor.first}.",
               "#{PicFamilies.cap(words[asked])} #{anchor.last} е #{answer.last} #{answer.first}." ],
      answer: "#{answer.last} #{answer.first}",
      check: "Посочваме #{anchor.last} и местим пръста #{ { 'n' => 'нагоре', 's' => 'надолу', 'w' => 'наляво', 'e' => 'надясно' }[asked] }. Там е #{answer.last}.",
      watch: side ? "Лявото и дясното са както е на екрана пред нас." : "„Над“ е нагоре, а „под“ е надолу."
    ),
    hints: [ side ? "Коя ръка е от страната, за която пита въпросът? Гледай екрана от там." : "Сложи пръст на #{anchor.last} и го премести #{asked == 'n' ? 'нагоре' : 'надолу'}." ]
  )
end

Authoring.family "pic.shadow", topic: "Логически задачи", area: PicFamilies::AREA, variants: PicFamilies::VARIANTS,
                 rungs: PicFamilies::PRE do |c|
  count = c.by_level([ 3, 3, 4, 4, 5, 5 ])
  group = c.pick(PicShapes::SHADOWS)
  target = c.pick(group)
  others = PicShapes::SHADOWS - [ group ]
  options =
    if c.level < 2 then [ target, *c.sample(others, count - 1).map { |g| c.pick(g) } ]
    elsif c.level < 4 then [ target, *c.sample(group - [ target ], 1), *c.sample(others.flatten, count - 2) ]
    else [ target, *c.sample(group - [ target ], count - 1) ]
    end
  options += c.sample(PicShapes::SHADOWS.flatten - options, count - options.size) if options.size < count

  c.q(
    text: "Чия е тази сянка?",
    widget: WidgetKit.picture_choice(scene: [ Pic.emoji(target, 110, sil: true) ],
                                     tiles: PicFamilies.shuffle(c, options).map { |e| { pic: Pic.emoji(e, 48), ok: e == target } }),
    explanation: Explain.build(
      idea: "Сянката има същите очертания като картинката, само че е тъмна и без цветове.",
      steps: [ "Гледаме очертанията на сянката: глава, крака, опашка, колела или крила.",
               "Сравняваме ги с всяка картинка.",
               "Точно същата форма има само #{target}." ],
      answer: target,
      check: "Мислено оцветяваме #{target} в тъмно. Получава се същата сянка.",
      watch: c.level >= 4 ? "Картинките си приличат. Гледаме малките разлики: уши, опашка, крака." : "Цветът не помага, защото сянката няма цвят. Гледаме формата."
    ),
    hints: [ "Виж очертанията на сянката: какво стърчи и накъде?" ]
  )
end

Authoring.family "pic.halves", topic: "Логически задачи", area: PicFamilies::AREA, variants: PicFamilies::VARIANTS,
                 rungs: PicFamilies::PRE do |c|
  count = c.by_level([ 3, 3, 3, 4, 4, 5 ])
  group = c.pick(PicShapes::HALVES)
  target = c.pick(group)
  options =
    if c.level < 3 then [ target, *c.sample(PicShapes::HALVES - [ group ], count - 1).map { |g| c.pick(g) } ]
    else [ target, *c.sample(group - [ target ], count - 1) ]
    end
  options += c.sample(PicShapes::HALVES.flatten - options, count - options.size) if options.size < count

  c.q(
    text: "Коя е другата половинка на картинката?",
    widget: WidgetKit.picture_choice(scene: [ Pic.emoji(target, 110, half: "L", line: true) ],
                                     tiles: PicFamilies.shuffle(c, options).map { |e| { pic: Pic.emoji(e, 64, half: "R"), ok: e == target } }),
    explanation: Explain.build(
      idea: "Двете половинки трябва да се съберат в една цяла картинка, без да се разминават.",
      steps: [ "Гледаме лявата половинка: цвета, формата и къде свършва при линията.",
               "Търсим дясна половинка, която продължава точно оттам.",
               "Така се събира цялата картинка: #{target}." ],
      answer: target,
      check: "Мислено слагаме избраната половинка до линията. Получава се #{target}, а не нещо друго.",
      watch: c.level >= 3 ? "Половинките са с еднакъв цвят. Гледаме формата при линията." : "Внимаваме и за формата, не само за цвета."
    ),
    hints: [ "Виж какво има точно при пунктирната линия. Коя половинка продължава оттам?" ]
  )
end

Authoring.family "pic.mirror", topic: "Логически задачи", area: PicFamilies::AREA, variants: PicFamilies::VARIANTS,
                 rungs: PicFamilies::PRE do |c|
  g = c.level < 4 ? 3 : 4
  k = c.by_level([ 3, 4, 4, 5, 5, 6 ])
  mir = ->(s) { s.map { |i| ((i / g) * g) + (g - 1 - (i % g)) }.sort }
  vflip = ->(s) { s.map { |i| ((g - 1 - (i / g)) * g) + (i % g) }.sort }
  drawing = nil
  200.times do
    s = [ c.int(0..((g * g) - 1)) ]
    tries = 0
    while s.size < k && tries < 100
      tries += 1
      cell = c.pick(s)
      x, y = cell % g, cell / g
      nx, ny = c.pick([ [ x + 1, y ], [ x - 1, y ], [ x, y + 1 ], [ x, y - 1 ] ])
      s |= [ (ny * g) + nx ] if nx.between?(0, g - 1) && ny.between?(0, g - 1)
    end
    s = s.sort
    next if s.size < k
    next if [ s, mir.(s), vflip.(s), vflip.(mir.(s)) ].uniq.size < 4

    drawing = s
    break
  end
  raise Authoring::Duplicate unless drawing

  mirrored = mir.(drawing)
  options = [ mirrored, drawing ]
  options << vflip.(drawing) if c.level >= 2
  options << vflip.(mirrored) if c.level >= 4

  c.q(
    text: "Как изглежда тази картинка в огледалото? Огледалото е пунктирната линия.",
    widget: WidgetKit.picture_choice(scene: [ Pic.grid(drawing, g), Pic.vline, Pic.slot ],
                                     tiles: PicFamilies.shuffle(c, options).map { |s| { pic: Pic.grid(s, g), ok: s == mirrored } }),
    explanation: Explain.build(
      idea: "В огледалото лявото става дясно, а дясното става ляво. Горе си остава горе, а долу си остава долу.",
      steps: [ "Квадратчетата най-близо до огледалото остават най-близо до него.",
               "Квадратчетата най-далеч вляво отиват най-далеч вдясно.",
               "Горните квадратчета остават горе." ],
      answer: "картинката, обърната отляво надясно",
      check: "Мислено сгъваме листа по пунктирната линия. Оцветените квадратчета застават точно едно върху друго.",
      watch: c.level >= 2 ? "Картинката, обърната с главата надолу, не е огледална. Горе трябва да остане горе." : "Същата картинка без обръщане не е огледалната."
    ),
    hints: [ "Кое квадратче е най-близо до огледалото? Къде ще е то в огледалото?" ]
  )
end

Authoring.family "pic.cubes", topic: "Логически задачи", area: PicFamilies::AREA, variants: PicFamilies::VARIANTS,
                 rungs: PicFamilies::PRE do |c|
  along = ->(n, axis) { Array.new(n) { |i| axis == :x ? [ i, 0, 0 ] : [ 0, i, 0 ] } }
  hidden = false
  list =
    case c.level
    when 0 then along.(c.int(2..3), c.pick(%i[x y]))
    when 1 then c.coin ? Array.new(c.int(2..4)) { |i| [ 0, 0, i ] } : along.(c.int(3..4), c.pick(%i[x y]))
    when 2
      c.pick([
        [ [ 0, 0, 0 ], [ 1, 0, 0 ], [ 2, 0, 0 ], [ 0, 0, 1 ] ], [ [ 0, 0, 0 ], [ 1, 0, 0 ], [ 2, 0, 0 ], [ 2, 0, 1 ] ],
        [ [ 0, 0, 0 ], [ 0, 1, 0 ], [ 0, 2, 0 ], [ 0, 0, 1 ] ], [ [ 0, 0, 0 ], [ 1, 0, 0 ], [ 0, 1, 0 ], [ 1, 1, 0 ] ]
      ])
    when 3
      c.pick([
        [ [ 0, 0, 0 ], [ 0, 0, 1 ], [ 0, 0, 2 ], [ 1, 0, 0 ], [ 1, 0, 1 ], [ 2, 0, 0 ] ],
        [ [ 0, 0, 0 ], [ 0, 0, 1 ], [ 0, 0, 2 ], [ 0, 1, 0 ], [ 0, 1, 1 ], [ 0, 2, 0 ] ],
        [ [ 0, 0, 0 ], [ 1, 0, 0 ], [ 0, 1, 0 ], [ 1, 1, 0 ], [ 1, 1, 1 ] ]
      ])
    when 4
      hidden = true
      [ [ 0, 0, 0 ], [ 1, 0, 0 ], [ 0, 1, 0 ], [ 1, 1, 0 ], [ 0, 0, 1 ] ]
    else
      hidden = true
      c.pick([
        [ [ 0, 0, 0 ], [ 1, 0, 0 ], [ 0, 1, 0 ], [ 1, 1, 0 ], [ 0, 0, 1 ], [ 1, 0, 1 ] ],
        [ [ 0, 0, 0 ], [ 1, 0, 0 ], [ 0, 1, 0 ], [ 1, 1, 0 ], [ 0, 0, 1 ], [ 0, 1, 1 ] ],
        [ [ 0, 0, 0 ], [ 1, 0, 0 ], [ 0, 1, 0 ], [ 1, 1, 0 ], [ 0, 0, 1 ], [ 1, 0, 1 ], [ 0, 1, 1 ], [ 1, 1, 1 ] ]
      ])
    end
  n = list.size

  c.q(
    text: "Колко кубчета има в постройката?",
    widget: WidgetKit.picture_choice(scene: [ Pic.cubes(list, c.pick(PicFamilies::COLOURS)) ], tiles: PicFamilies.number_tiles(c, n, lo: 1, hi: 10)),
    explanation: Explain.build(
      idea: hidden ? "Броим видимите кубчета и мислим какво държи горните кубчета." : "Броим кубчетата едно по едно, всяко точно веднъж.",
      steps: hidden ?
        [ "Видими са #{n - 1} кубчета.", "Горните кубчета стоят върху едно кубче отзад долу. То не се вижда, но трябва да е там, иначе горните ще паднат.", "#{n - 1} и още 1 са #{n}." ] :
        [ "Броим отдолу нагоре и отляво надясно: #{PicFamilies.count_up(1, n)}.", "Кубчетата са #{n}." ],
      answer: n.to_s,
      check: hidden ? "Броим по етажи: долу и горе. Сборът е пак #{n}." : "Броим още веднъж в друг ред. Пак излиза #{n}.",
      watch: hidden ? "Кубче, което не се вижда, пак се брои, щом нещо стои върху него." : "Не броим едно кубче два пъти заради стените му."
    ),
    hints: [ hidden ? "Броим по етажи. Какво държи горното кубче?" : "Посочвай всяко кубче, докато броиш." ]
  )
end

# ------------------------------------------------------------ Фигури и тела ---

Authoring.family "pic.shapes", topic: "Логически задачи", area: PicFamilies::AREA, variants: PicFamilies::VARIANTS,
                 rungs: PicFamilies::PRE do |c|
  case c.level
  when 5
    choices = [ { kind: "square", rot: 45, ok: true }, { kind: "rect", rot: 0, ratio: 1.35 },
                { kind: "rect", rot: c.int(10..30), ratio: 1.5 }, { kind: "tri", rot: c.int(0..90) } ]
    colour = c.pick(PicFamilies::COLOURS)
    c.q(
      text: "Посочи квадрата.",
      widget: WidgetKit.picture_choice(tiles: PicShapes.distinct!(PicFamilies.shuffle(c, choices).map do |ch|
        { pic: Pic.shape(ch[:kind], colour, rot: ch[:rot], scale: 0.9, ratio: ch[:ratio] || 1), ok: !!ch[:ok] }
      end)),
      explanation: Explain.build(
        idea: "Квадратът има четири еднакви страни, както и да е завъртян.",
        steps: [ "Квадратът, стъпил на ъгъла си, пак е квадрат: страните му са еднакви.",
                 "Правоъгълниците до него имат две по-дълги и две по-къси страни.",
                 "Триъгълникът има само три страни." ],
        answer: "завъртяният квадрат",
        check: "Мислено завъртаме фигурата, докато стъпи на страна. Става обикновен квадрат.",
        watch: "Почти квадратният правоъгълник не е квадрат: две от страните му са по-дълги."
      ),
      hints: [ "Сравни страните на всяка фигура. Кои фигури имат всички страни еднакви?" ]
    )
  when 4
    choices = [ { kind: "tri2", rot: c.int(0..359), ok: true }, { kind: "open", rot: c.int(0..30) },
                { kind: "round", rot: c.int(0..30) }, { kind: "square", rot: c.int(0..30) } ]
    colour = c.pick(PicFamilies::COLOURS)
    c.q(
      text: "Посочи триъгълника.",
      widget: WidgetKit.picture_choice(tiles: PicFamilies.shuffle(c, choices).map { |ch| { pic: Pic.shape(ch[:kind], colour, rot: ch[:rot]), ok: !!ch[:ok] } }),
      explanation: Explain.build(
        idea: "Триъгълникът има три прави страни и е затворен, както и да е завъртян.",
        steps: [ "Неравният завъртян триъгълник пак има три прави страни и три ъгъла.",
                 "Отворената фигура не е затворена, затова не е триъгълник.",
                 "Заоблената фигура няма прави страни." ],
        answer: "неравният завъртян триъгълник",
        check: "Броим страните: три прави страни, които се срещат в три ъгъла.",
        watch: "Триъгълникът не е само „покривче“ с връх нагоре. Може да е наклонен и с различни страни."
      ),
      hints: [ "Преброй страните на всяка фигура. Затворена ли е?" ]
    )
  else
    kinds = c.level.zero? ? c.sample(%w[circle square tri], 3) : c.sample(%w[circle square tri rect], 4)
    target = c.pick(kinds)
    colours = c.sample(PicFamilies::COLOURS, kinds.size)
    one_colour = c.pick(PicFamilies::COLOURS)
    tiles = kinds.each_with_index.map do |kind, i|
      { pic: Pic.shape(kind, c.level >= 2 ? one_colour : colours[i], rot: c.level >= 3 ? c.int(-40..40) : 0,
                       scale: c.level >= 2 ? c.int(65..100) / 100.0 : 1, ratio: 1.7),
        ok: kind == target }
    end
    c.q(
      text: "Посочи #{PicShapes::SHAPE_NAME[target]}.",
      widget: WidgetKit.picture_choice(tiles: tiles),
      explanation: Explain.build(
        idea: "Всяка фигура се познава по страните и ъглите си, а не по цвета или големината.",
        steps: [ PicShapes::SHAPE_IS[target], "Само една от фигурите е такава." ],
        answer: PicShapes::SHAPE_NAME[target],
        check: "Броим страните на избраната фигура и ги сравняваме с правилото.",
        watch: c.level >= 2 ? "Всички фигури са в един цвят, затова гледаме формата." : "Цветът не казва каква е фигурата."
      ),
      hints: [ "Колко страни има фигурата, която търсиш?" ]
    )
  end
end

Authoring.family "pic.countshape", topic: "Числа и редици", area: PicFamilies::AREA, variants: PicFamilies::VARIANTS,
                 rungs: PicFamilies::PRE do |c|
  own = { "tri" => "#f59e0b", "circle" => "#e11d48", "square" => "#5048e5" }
  draw = lambda do |kind, px|
    shown = kind == "tri" && c.level >= 4 && c.coin ? "tri2" : kind
    colour = c.level < 2 ? own[kind] : c.pick(PicFamilies::COLOURS)
    [ Pic.shape(shown, colour, rot: c.level >= 3 ? c.int(0..359) : 0, scale: 0.8, px: px), px ]
  end
  mix = lambda do |target, n, others, px|
    rest = %w[tri circle square] - [ target ]
    PicFamilies.shuffle(c, Array.new(n) { draw.(target, px) } + Array.new(others) { draw.(c.pick(rest), px) })
  end

  if c.level == 5
    counts = c.sample((1..5).to_a, 3)
    best = counts.max
    c.q(
      text: "В коя кутия има най-много триъгълници?",
      widget: WidgetKit.picture_choice(tiles: counts.map do |v|
        { pic: Pic.scatter(c, mix.("tri", v, c.int(2..3), 30), width: 130, height: 100), ok: v == best, say: "#{v} триъгълника" }
      end),
      explanation: Explain.build(
        idea: "Във всяка кутия броим само триъгълниците, а другите фигури пропускаме.",
        steps: [ "Броим триъгълниците в кутиите: #{counts.join(', ')}.", "Най-голямото число е #{best}." ],
        answer: "кутията с #{best} триъгълника",
        check: "Броим още веднъж триъгълниците в избраната кутия. Пак са #{best}.",
        watch: "Не броим всички фигури в кутията, а само триъгълниците."
      ),
      hints: [ "Във всяка кутия броим само фигурите с три страни." ]
    )
  else
    target = c.level >= 4 ? "tri" : c.pick(%w[tri circle square])
    n = c.int(c.by_level([ 1..3, 2..4, 3..5, 3..6, 3..6 ]))
    plural = { "tri" => "триъгълниците", "circle" => "кръговете", "square" => "квадратите" }[target]
    c.q(
      text: "Колко #{PicShapes::SHAPE_NAME[target]} има?",
      widget: WidgetKit.picture_choice(scene: [ Pic.scatter(c, mix.(target, n, c.int(2..4), 40), width: 220, height: 150) ],
                                       tiles: PicFamilies.number_tiles(c, n, lo: 0, hi: 10)),
      explanation: Explain.build(
        idea: "Броим само #{plural}, а другите фигури пропускаме.",
        steps: [ "Посочваме #{plural} един по един: #{PicFamilies.count_up(1, n)}.", "Те са #{n}." ],
        answer: n.to_s,
        check: "Броим още веднъж в друг ред. Пак излиза #{n}.",
        watch: c.level >= 3 ? "Цветът и завъртането не променят фигурата. Завъртяният триъгълник пак е триъгълник." : "Не броим всички фигури, а само #{plural}."
      ),
      hints: [ "Посочвай с пръст само фигурите, които търсиш." ]
    )
  end
end

Authoring.family "pic.solids", topic: "Логически задачи", area: PicFamilies::AREA, variants: PicFamilies::VARIANTS,
                 rungs: PicFamilies::PRE do |c|
  kinds, count, target_pool =
    case c.level
    when 0 then [ %w[sphere cube], 2, %w[sphere cube] ]
    when 1 then [ %w[sphere cube cyl], 3, %w[sphere cube] ]
    when 2 then [ %w[sphere cube cyl], 3, %w[sphere cube cyl] ]
    when 3 then [ %w[sphere cube cyl], 3, %w[cyl] ]
    when 4 then [ %w[sphere cube cyl cone], 4, %w[sphere cube cyl cone] ]
    else [ %w[sphere cube cyl cone], 4, %w[cone cyl] ]
    end
  target = c.pick(target_pool)
  shown = [ target, *c.sample(kinds - [ target ], count - 1) ]
  name = PicShapes::SOLID_NAME[target]

  c.q(
    text: "Кой предмет има формата на това тяло?",
    widget: WidgetKit.picture_choice(scene: [ Pic.solid(target) ],
                                     tiles: PicFamilies.shuffle(c, shown).map { |kind| { pic: Pic.emoji(c.pick(PicShapes::SOLID_OBJECTS[kind]), 52), ok: kind == target } }),
    explanation: Explain.build(
      idea: "Предметите около нас имат формата на тела: кълбо, куб, цилиндър, конус.",
      steps: [ "Тялото на картинката е #{name}.", PicShapes::SOLID_IS[target], "Само един от предметите има тази форма." ],
      answer: "предметът с формата на #{name}",
      check: "Мислено слагаме предмета до тялото. Формата им е една и съща.",
      watch: "Гледаме формата на предмета, а не за какво служи или какъв цвят е."
    ),
    hints: [ "Кръгло ли е тялото? Има ли ъгли? Кой предмет е същият?" ]
  )
end

Authoring.family "pic.compose", topic: "Логически задачи", area: PicFamilies::AREA, variants: PicFamilies::VARIANTS,
                 rungs: PicFamilies::PRE do |c|
  index = [ 0, 1, 0, 2, 3, c.int(0..3) ][c.level]
  target = PicShapes::TARGETS[index]
  right = c.level == 2 ? target[:ok].last : target[:ok].first
  count = c.by_level([ 2, 3, 3, 3, 4, 4 ])
  sets = [ right, *c.sample(target[:bad], count - 1) ]
  colours = c.sample(PicFamilies::COLOURS, 2)

  c.q(
    text: "От кои две части може да се сглоби #{target[:name]}?",
    widget: WidgetKit.picture_choice(scene: [ Pic.poly(target[:poly], "#e2e4ff", 30) ],
                                     tiles: PicFamilies.shuffle(c, sets).map do |pair|
                                       { pic: Pic.group(pair.each_with_index.map { |piece, i| Pic.poly(piece, colours[i], 20) }), ok: pair.equal?(right) }
                                     end),
    explanation: Explain.build(
      idea: "Двете части трябва да покрият фигурата точно: без дупка и без нищо да стърчи навън.",
      steps: [ "Гледаме формата и големината на всяка двойка части.",
               "Мислено ги слагаме една до друга върху фигурата.",
               "Само една двойка покрива #{target[:name]} точно." ],
      answer: "двойката части, която покрива фигурата точно",
      check: "Слагаме частите една до друга: ръбовете им съвпадат с ръбовете на фигурата.",
      watch: "Части с правилната форма, но друга големина, оставят дупка или стърчат."
    ),
    hints: [ "Колко голяма е всяка част спрямо фигурата? Къде би застанала?" ]
  )
end

Authoring.family "pic.equal", topic: "Логически задачи", area: PicFamilies::AREA, variants: PicFamilies::VARIANTS,
                 rungs: PicFamilies::PRE do |c|
  off = ->(range) { (c.coin ? c.int(range) : 100 - c.int(range)) / 100.0 }

  if c.level == 5
    wrong_pairs = [ [ 0.5, off.(28..38) ], [ off.(28..38), 0.5 ], [ off.(30..40), off.(60..70) ] ]
    options = [ [ 0.5, 0.5 ], *wrong_pairs ]
    tiles = PicShapes.distinct!(PicFamilies.shuffle(c, options).map { |a, b| { pic: Pic.cut("rect", a, b), ok: a == 0.5 && b == 0.5 } })
    next c.q(
      text: "Посочи фигурата, разделена на четири равни части.",
      widget: WidgetKit.picture_choice(tiles: tiles),
      explanation: Explain.build(
        idea: "Четири равни части има, когато и двете линии минават точно през средата.",
        steps: [ "Отвесната линия трябва да дели фигурата на две еднакви половини.",
                 "Хоризонталната линия трябва също да минава през средата.",
                 "Само на една фигура и двете линии са точно по средата." ],
        answer: "фигурата с двете линии точно по средата",
        check: "Четирите части на избраната фигура са еднакво големи.",
        watch: "Четири части не са непременно четири равни части. Сравняваме ги по големина."
      ),
      hints: [ "Минава ли всяка линия точно през средата?" ]
    )
  end

  count = c.by_level([ 2, 3, 3, 3, 4 ])
  range = c.by_level([ 20..25, 25..30, 36..40, 30..40, 42..45 ])
  kinds = c.level.zero? ? %w[rect] : (c.level == 3 ? %w[rect circle sq] : %w[rect circle])
  right = c.level == 3 && c.coin ? [ "sq", 0 ] : [ c.pick(kinds - [ "sq" ]), 0.5 ]
  wrong = Array.new(count - 1) do
    kind = c.pick(kinds)
    kind == "sq" ? [ "sq", c.int(25..40) / 100.0 ] : [ kind, off.(range) ]
  end
  tiles = PicShapes.distinct!(PicFamilies.shuffle(c, [ right, *wrong ]).map { |kind, a| { pic: Pic.cut(kind, a), ok: [ kind, a ] == right } })
  diagonal = right.first == "sq"

  c.q(
    text: "Посочи фигурата, разделена на две равни части.",
    widget: WidgetKit.picture_choice(tiles: tiles),
    explanation: Explain.build(
      idea: "Две равни части има, когато двете половини са еднакво големи.",
      steps: [ diagonal ? "Линията от ъгъл до ъгъл дели квадрата на два еднакви триъгълника." : "Линията на една от фигурите минава точно през средата.",
               "При другите фигури едната част е по-голяма от другата." ],
      answer: diagonal ? "квадратът, разрязан от ъгъл до ъгъл" : "фигурата, разрязана точно през средата",
      check: "Мислено сгъваме фигурата по линията. Двете части застават точно една върху друга.",
      watch: c.level >= 2 ? "Линията може да е съвсем близо до средата и пак да не е по средата. Гледаме внимателно." : "Две части не са непременно две равни части."
    ),
    hints: [ "Ако сгънеш фигурата по линията, ще застанат ли частите една върху друга?" ]
  )
end
