# Preschool picture problems, part three: time, logic and a first chart, then
# the year before school (signs, numbers to 20, the clock, euro coins, the sum
# a picture tells, making ten, the robot). See preschool_pictures.rb.
#
# pic.pattern, pic.queue and pic.odd replace pre.picture_pattern,
# pre.queue_place and pre.odd_one_out: the same problems, answered by tapping
# the picture instead of reading a word or a small radio row.

module PicSix
  module_function

  ORDINAL_THE = %w[първото второто третото четвъртото петото шестото].freeze

  # [picture, as the explanation says it]
  GROW = [ [ %w[🥚 яйцето], [ "🐣", "излюпеното пиленце" ], %w[🐥 пиленцето], %w[🐓 петелът] ],
           [ %w[🌱 кълнчето], %w[🌿 стръкчето], %w[🌳 дървото] ] ].freeze
  DAY = [ %w[🌅 сутринта], %w[☀️ обед], %w[🌇 вечерта], %w[🌙 нощта] ].freeze
  SEASONS = [ %w[⛄ зимата], %w[🌷 пролетта], %w[🏖️ лятото], %w[🍂 есента] ].freeze

  PATTERN_SHAPES = [ [ "circle", "#e11d48" ], [ "square", "#5048e5" ], [ "tri", "#f59e0b" ],
                     [ "circle", "#16a34a" ], [ "tri", "#0891b2" ], [ "square", "#9333ea" ] ].freeze
  PATTERN_EMOJI = %w[🍎 🍌 🍇 🐶 🐱 ⚽ 🎈 🌸 ⭐ 🐟].freeze

  HOUSE_GROUPS = {
    "плод" => %w[🍎 🍐 🍌 🍓 🍇 🍊], "животно" => %w[🐶 🐱 🐰 🐻 🐷 🐭],
    "превозно средство" => %w[🚗 🚌 🚲 🚂 🚜], "дреха" => %w[👕 👖 🧢 👗]
  }.freeze
  SHAPE_NAMES = { "circle" => "кръг", "square" => "квадрат", "tri" => "триъгълник", "rect" => "правоъгълник" }.freeze

  FRUIT = [ %w[🍎 ябълките], %w[🍐 крушите], %w[🍓 ягодите], %w[🍌 бананите], %w[🍊 портокалите] ].freeze

  # [picture, many, where, more come, more came, they go]
  STORY = [ [ "🦆", "патета", "В езерото", "Идват още", "Дойдоха още", "Отплуват" ],
            [ "🐦", "птички", "На клона", "Долитат още", "Долетяха още", "Отлитат" ] ].freeze

  ARROWS = { "→" => [ 1, 0, "надясно" ], "←" => [ -1, 0, "наляво" ], "↑" => [ 0, -1, "нагоре" ], "↓" => [ 0, 1, "надолу" ] }.freeze

  def wrap(hour) = ((hour - 1) % 12) + 1

  def hours(count) = count == 1 ? "1 час" : "#{count} часа"
end

# ------------------------------------------------------------------- Време ---

Authoring.family "pic.time", topic: "Логически задачи", area: PicFamilies::AREA, variants: PicFamilies::VARIANTS,
                 rungs: PicFamilies::PRE do |c|
  arrow = Pic.op("→")

  if c.level <= 1
    grow = c.pick(PicSix::GROW)
    if c.level.zero?
      first = grow.first
      c.q(
        text: "Кое е било най-напред?",
        widget: WidgetKit.picture_choice(tiles: PicFamilies.shuffle(c, grow).map { |pic, name| { pic: Pic.emoji(pic, 52), ok: pic == first[0], say: name } }),
        explanation: Explain.build(
          idea: "Нещата растат стъпка по стъпка. Търсим най-ранната стъпка.",
          steps: [ grow.map(&:last).join(", после ").then { |chain| "Първо е #{chain}." } ],
          answer: "#{first[1]} #{first[0]}",
          check: "Подреждаме картинките от най-малкото към най-голямото. #{PicFamilies.cap(first[1])} остава най-напред.",
          watch: "Търсим най-ранното, а не най-голямото."
        ),
        hints: [ "Кое от тези е най-малко и още не е пораснало?" ]
      )
    else
      i = c.int(0..(grow.size - 2))
      now, after = grow[i], grow[i + 1]
      offered = c.sample(grow.reject.with_index { |_, j| j == i }, [ grow.size - 1, 3 ].min)
      c.q(
        text: "Какво идва после?",
        widget: WidgetKit.picture_choice(scene: [ Pic.emoji(now[0], 56), arrow, Pic.slot ],
                                         tiles: offered.map { |pic, name| { pic: Pic.emoji(pic, 52), ok: pic == after[0], say: name } }),
        explanation: Explain.build(
          idea: "Нещата растат стъпка по стъпка. Търсим следващата стъпка.",
          steps: [ "Сега е #{now[1]} #{now[0]}.", "След това идва #{after[1]} #{after[0]}." ],
          answer: "#{after[1]} #{after[0]}",
          check: "Казваме реда отначало: #{grow.map(&:last).join(', ')}.",
          watch: "Търсим точно следващата стъпка, а не последната."
        ),
        hints: [ "Какво става с това нещо, когато мине малко време?" ]
      )
    end
  else
  list = c.by_level([ nil, nil, PicSix::DAY, PicSix::SEASONS, PicSix::SEASONS, c.pick([ PicSix::DAY, PicSix::SEASONS ]) ])
  i = c.int(0..3)
  back = c.level == 4 || (c.level == 5 && c.coin)
  j = back ? (i + 3) % 4 : (i + 1) % 4
  now, answer = list[i], list[j]
  others = PicFamilies.shuffle(c, list.reject.with_index { |_, k| k == i })
  day = list.equal?(PicSix::DAY)

  c.q(
    text: back ? "Какво е преди #{now[1]}?" : "Какво идва след #{now[1]}?",
    widget: WidgetKit.picture_choice(scene: back ? [ Pic.slot, arrow, Pic.emoji(now[0], 56) ] : [ Pic.emoji(now[0], 56), arrow, Pic.slot ],
                                     tiles: others.map { |pic, name| { pic: Pic.emoji(pic, 52), ok: pic == answer[0], say: name } }),
    explanation: Explain.build(
      idea: day ? "Частите на деня вървят една след друга: сутрин, обед, вечер, нощ." : "Сезоните вървят в кръг: зима, пролет, лято, есен, и пак зима.",
      steps: [ "Казваме ги по ред: #{list.map(&:last).join(', ')}.",
               back ? "Точно преди #{now[1]} е #{answer[1]}." : "Точно след #{now[1]} идва #{answer[1]}." ],
      answer: "#{answer[1]} #{answer[0]}",
      check: back ? "След #{answer[1]} наистина идва #{now[1]}." : "Преди #{answer[1]} наистина е #{now[1]}.",
      watch: back ? "Питаме какво е преди, а не какво идва след." : "Търсим точно следващото, а не някое по-късно."
    ),
    hints: [ day ? "Спомни си един твой ден отначало до края." : "Спомни си годината: кога вали сняг, кога цъфтят цветята?" ]
  )
  end
end

# ----------------------------------------------------------------- Логика ---

Authoring.family "pic.pattern", topic: "Логически задачи", area: PicFamilies::AREA, variants: PicFamilies::VARIANTS,
                 rungs: PicFamilies::PRE do |c|
  shapes = c.level.odd?
  unit_shape = c.by_level([ [ 0, 1 ], [ 0, 1 ], [ 0, 1, 2 ], [ 0, 0, 1 ], [ 0, 1, 1 ], [ 0, 1, 2 ] ])
  pics =
    if shapes
      c.sample(PicSix::PATTERN_SHAPES, 3).map { |kind, colour| Pic.shape(kind, colour, scale: 0.7, px: 44) }
    else
      c.sample(PicSix::PATTERN_EMOJI, 3).map { |char| Pic.emoji(char, 38) }
    end
  unit = unit_shape.map { |index| pics[index] }
  length = c.by_level([ 4, 5, 6, 6, 6, 7 ]) + (c.level >= 1 ? c.int(0..1) : 0)
  row = Array.new(length) { |i| unit[i % unit.size] }

  if c.top?
    hole = c.int(2..(length - 2))
    answer = row[hole]
    scene = row.each_with_index.map { |pic, i| i == hole ? Pic.slot : pic }
  else
    answer = unit[length % unit.size]
    scene = row + [ Pic.slot ]
  end

  c.q(
    text: "Коя картинка трябва да е на празното място?",
    widget: WidgetKit.picture_choice(scene: scene, tiles: PicFamilies.shuffle(c, pics).map { |pic| { pic: pic, ok: pic == answer } }),
    explanation: Explain.build(
      idea: "Търсим групата картинки, която се повтаря отново и отново.",
      steps: [ "Групата е от #{unit.size} картинки и се повтаря по целия ред.",
               c.top? ? "На празното място групата продължава точно както преди и след него." : "Редът свършва и групата продължава отначало." ],
      answer: "картинката, която продължава групата",
      check: "Казваме реда на глас по групи и слушаме дали празното място пасва.",
      watch: unit.size == 2 ? "Картинките се редуват по две." : "Групата е от #{unit.size} картинки, а не от 2."
    ),
    hints: [ "Огради с пръст групата, която се повтаря." ]
  )
end

Authoring.family "pic.queue", topic: "Логически задачи", area: PicFamilies::AREA, variants: PicFamilies::VARIANTS,
                 rungs: PicFamilies::PRE do |c|
  size = c.by_level([ 3, 3, 4, 5, 5, 6 ])
  queue = c.sample(Preschool::ANIMALS, size)
  intro = "Животните чакат за сладолед."

  if c.level <= 3
    place = c.level.zero? ? c.int(0..1) : c.int(0..(size - 1))
    text = "#{intro} Посочи #{PicSix::ORDINAL_THE[place]} животно на опашката."
    steps = [ "Броим от сладоледа: #{queue.first(place + 1).each_with_index.map { |a, i| "#{Preschool::ORDINALS[i]} е #{a.the}" }.join(', ')}.",
              "#{PicFamilies.cap(Preschool::ORDINALS[place])} е #{queue[place].the}." ]
    watch = "Броим от сладоледа, защото там е началото на опашката."
  else
    middle = c.int(1..(size - 2))
    before = c.level == 5 && c.coin
    place = before ? middle - 1 : middle + 1
    anchor = queue[middle]
    text = "#{intro} Посочи животното точно #{before ? 'преди' : 'след'} #{anchor.the} #{anchor.emoji}."
    steps = [ "Намираме #{anchor.the}: то е #{Preschool::ORDINALS[middle]}.",
              before ? "Точно преди него, към сладоледа, е #{queue[place].the}." : "Точно след него, по-далеч от сладоледа, е #{queue[place].the}." ]
    watch = before ? "„Преди“ е към сладоледа, „след“ е по-назад в опашката." : "„След“ е по-назад в опашката, по-далеч от сладоледа."
  end

  c.q(
    text: text,
    widget: WidgetKit.picture_choice(layout: "queue", lead: Pic.group([ Pic.emoji("🍦", 48), Pic.op("◀") ]),
                                     tiles: queue.each_with_index.map { |animal, i| { pic: Pic.emoji(animal.emoji, 50), ok: i == place, say: animal.name, plain: true } }),
    explanation: Explain.build(
      idea: "Опашката започва от сладоледа. Първото животно е най-близо до него.",
      steps: steps,
      answer: queue[place].the,
      check: "Посочваме животните едно по едно от сладоледа и казваме: първо, второ, трето...",
      watch: watch
    ),
    hints: [ "Започни да броиш от животното, което е най-близо до сладоледа." ]
  )
end

Authoring.family "pic.odd", topic: "Логически задачи", area: PicFamilies::AREA, variants: PicFamilies::VARIANTS,
                 rungs: PicFamilies::PRE do |c|
  size = c.by_level([ 3, 4, 4, 5, 4, 5 ])
  # The top two rungs set fruit against vegetables, which takes a closer look
  # than fruit against a car.
  if c.level >= 4
    kind, odd_kind = c.coin ? %i[fruit vegetable] : %i[vegetable fruit]
  else
    kind, odd_kind = c.sample(%i[fruit animal vehicle clothes], 2)
  end
  group = Preschool::GROUPS.fetch(kind)
  odd_group = Preschool::GROUPS.fetch(odd_kind)
  raise Authoring::Duplicate if group.members.size < size

  members = c.sample(group.members, size)
  odd = c.pick(odd_group.members)
  row = PicFamilies.shuffle(c, members + [ odd ])

  c.q(
    text: "Коя картинка не е от групата?",
    widget: WidgetKit.picture_choice(tiles: row.map { |pic, name| { pic: Pic.emoji(pic, 50), ok: pic == odd[0], say: name, plain: true } }),
    explanation: Explain.build(
      idea: "Търсим какво е общото на повечето картинки и коя картинка го няма.",
      steps: [
        "#{PicFamilies.cap(Preschool.names(members.map { |m| "#{m.last} #{m.first}" }))} са #{group.many}.",
        "#{PicFamilies.cap(odd.last)} #{odd.first} не е #{group.one}, а е #{odd_group.one}."
      ],
      answer: "#{odd.last} #{odd.first}",
      check: "Без #{odd.first} всички останали са #{group.many}.",
      watch: "Гледаме какво е нещото, а не какъв цвят е."
    ),
    hints: [ "Какво са повечето картинки? Коя от тях е друго нещо?" ]
  )
end

Authoring.family "pic.house", topic: "Логически задачи", area: PicFamilies::AREA, variants: PicFamilies::VARIANTS,
                 rungs: PicFamilies::PRE do |c|
  if c.level <= 2
    kinds = c.sample(PicSix::HOUSE_GROUPS.keys, c.by_level([ 2, 3, 4 ]))
    target = c.pick(kinds)
    members = kinds.to_h { |kind| [ kind, c.sample(PicSix::HOUSE_GROUPS[kind], 3) ] }
    item = members[target][2]
    c.q(
      text: "В коя кутия отива?",
      widget: WidgetKit.picture_choice(scene: [ Pic.emoji(item, 76) ],
                                       tiles: kinds.map { |kind| { pic: Pic.group(members[kind].first(2).map { |e| Pic.emoji(e, 34) }, box: true), ok: kind == target, say: kind } }),
      explanation: Explain.build(
        idea: "Нещата в една кутия са от един и същи вид. Търсим кутията, в която има неща като нашето.",
        steps: [ "#{item} е #{target}.", "В една от кутиите има #{members[target].first(2).join(' и ')}. И те са от този вид." ],
        answer: "кутията с #{members[target].first(2).join(' и ')}",
        check: "В другите кутии има неща от друг вид, а #{item} не е като тях.",
        watch: "Гледаме какво е нещото, а не какъв цвят е."
      ),
      hints: [ "Какво е това нещо? В коя кутия има неща от същия вид?" ]
    )
  elsif c.level <= 4
    kinds = c.sample(%w[circle square tri rect], 3)
    target = c.pick(kinds)
    colours = c.sample(PicFamilies::COLOURS, 3)
    # The shape to sort wears the colour of another box.
    colour = colours[(kinds.index(target) + 1) % 3]
    turn = c.level == 4 ? c.pick([ 20, 30, 45 ]) : 0
    c.q(
      text: "В коя кутия отива тази фигура?",
      widget: WidgetKit.picture_choice(
        scene: [ Pic.shape(target, colour, rot: turn, ratio: 1.7, px: 90) ],
        tiles: kinds.each_with_index.map do |kind, i|
          { pic: Pic.group([ Pic.shape(kind, colours[i], scale: 0.8, ratio: 1.7, px: 40),
                             Pic.shape(kind, colours[i], rot: turn.zero? ? 0 : 25, scale: 0.6, ratio: 1.7, px: 40) ], box: true),
            ok: kind == target, say: PicSix::SHAPE_NAMES[kind] }
        end
      ),
      explanation: Explain.build(
        idea: "Сортираме по форма. Цветът тук не помага, а само пречи.",
        steps: [ "Фигурата е #{PicSix::SHAPE_NAMES[target]}.", "Търсим кутията, в която има #{PicSix::SHAPE_NAMES[target]}, какъвто и цвят да е." ],
        answer: "кутията с #{PicSix::SHAPE_NAMES[target] == 'кръг' ? 'кръговете' : "#{PicSix::SHAPE_NAMES[target]}ите"}",
        check: "В тази кутия всички фигури имат същата форма като нашата.",
        watch: "Цветът на фигурата е като в друга кутия. Гледаме формата, а не цвета." + (turn.zero? ? "" : " Завъртяната фигура пак е същата фигура.")
      ),
      hints: [ "Не гледай цвета. Колко ъгъла има фигурата и какви са страните ѝ?" ]
    )
  else
    thing = c.pick(Preschool::THINGS)
    values = PicFamilies.shuffle(c, [ 2, 3, 4 ])
    n = c.pick(values)
    c.q(
      text: "В коя кутия отива тази група?",
      widget: WidgetKit.picture_choice(scene: [ Pic.row(thing.emoji, n, 40) ],
                                       tiles: values.map { |v| { pic: Pic.group([ Pic.dice(v, 54) ], box: true), ok: v == n, say: v.to_s } }),
      explanation: Explain.build(
        idea: "Тук сортираме по брой. Всяка кутия има зарче, което казва колко трябва да са нещата.",
        steps: [ "Броим групата: #{PicFamilies.count_up(1, n)}. #{PicFamilies.cap(thing.the_many)} са #{n}.",
                 "Търсим зарчето с #{n} точки." ],
        answer: "кутията със зарчето с #{n} точки",
        check: "Свързваме всяка картинка с една точка на зарчето. Нищо не остава само.",
        watch: "Гледаме колко са нещата, а не какви са."
      ),
      hints: [ "Преброй картинките. После преброй точките на всяко зарче." ]
    )
  end
end

Authoring.family "pic.socks", topic: "Логически задачи", area: PicFamilies::AREA, variants: PicFamilies::VARIANTS,
                 rungs: PicFamilies::PRE do |c|
  pairs_count = c.level == 5 ? c.int(3..5) : c.by_level([ 3, 4, 4, 5, 4 ])
  patterns = c.level >= 2 ? %w[p s d] : %w[p]
  combos = PicFamilies.shuffle(c, PicFamilies::COLOURS.product(patterns))
  pairs = combos.first(pairs_count)
  odd =
    if c.level >= 4
      combos.find { |colour, pattern| !pairs.include?([ colour, pattern ]) && pairs.any? { |p| p[0] == colour } }
    else
      combos.find { |colour, _| pairs.none? { |p| p[0] == colour } }
    end
  raise Authoring::Duplicate unless odd

  socks = PicFamilies.shuffle(c, pairs + pairs + [ odd ])

  if c.level == 5
    c.q(
      text: "Колко чифта чорапи има?",
      widget: WidgetKit.picture_choice(scene: [ Pic.group(socks.map { |colour, pattern| Pic.sock(colour, pattern) }, gap: 6) ],
                                       tiles: PicFamilies.number_tiles(c, pairs_count, lo: 1, hi: 8)),
      explanation: Explain.build(
        idea: "Чифт са два еднакви чорапа. Слагаме еднаквите по два и броим двойките.",
        steps: [ "Намираме двойките еднакви чорапи: и цветът, и шарката им са еднакви.",
                 "Стават #{pairs_count} двойки, а един чорап остава сам." ],
        answer: "#{pairs_count} чифта",
        check: "Чорапите са #{socks.size}: #{pairs_count} двойки по два са #{pairs_count * 2}, и още един сам.",
        watch: "Чорапът без двойка не е чифт и не се брои."
      ),
      hints: [ "Свържи с пръст всеки чорап с неговия еднакъв чорап." ]
    )
  else
    c.q(
      text: "Посочи чорапа, който няма чифт.",
      widget: WidgetKit.picture_choice(tiles: socks.map { |sock| { pic: Pic.sock(*sock), ok: sock == odd, plain: true } }),
      explanation: Explain.build(
        idea: "Чифт са два еднакви чорапа. Намираме двойките и търсим чорапа, който остава сам.",
        steps: [ "Свързваме еднаквите чорапи по два. Стават #{pairs_count} двойки.",
                 "Един чорап няма еднакъв до себе си. Той е без чифт." ],
        answer: "чорапът, който остава сам",
        check: "Всички останали чорапи са по два, а този е само един.",
        watch: c.level >= 4 ? "Гледаме и цвета, и шарката. Чорап със същия цвят, но друга шарка не е от чифта." : "Сравняваме цвета на всеки чорап."
      ),
      hints: [ "Свържи с пръст всеки чорап с неговия еднакъв чорап." ]
    )
  end
end

Authoring.family "pic.chart", topic: "Логически задачи", area: PicFamilies::AREA, variants: PicFamilies::VARIANTS,
                 rungs: PicFamilies::PRE do |c|
  k = c.by_level([ 2, 3, 3, 4, 3, 2 ])
  fruit = c.sample(PicSix::FRUIT, k)
  values = nil
  40.times do
    values = Array.new(k) { c.int(1..7) }
    next unless values.uniq.size == k
    next if c.level.zero? && (values[0] - values[1]).abs < 2
    # The trap: the column with the fewest is drawn with big pictures, so it
    # stands taller than the column with the most.
    next if c.level == 4 && values.min * 42 <= values.max * 24

    break
  end
  raise Authoring::Duplicate unless values.uniq.size == k

  if c.level == 5
    a, b = values[0] > values[1] ? [ 0, 1 ] : [ 1, 0 ]
    diff = values[a] - values[b]
    c.q(
      text: "С колко повече са #{fruit[a][1]} от #{fruit[b][1]}?",
      widget: WidgetKit.picture_choice(scene: [ Pic.group(fruit.each_with_index.map { |(char, _), i| Pic.column(char, values[i]) }, gap: 18) ],
                                       tiles: PicFamilies.number_tiles(c, diff, lo: 0, hi: 7)),
      explanation: Explain.build(
        idea: "Броим всяко стълбче и сравняваме двете числа.",
        steps: [ "#{PicFamilies.cap(fruit[a][1])} са #{values[a]}, #{fruit[b][1]} са #{values[b]}.",
                 "От #{values[b]} до #{values[a]} броим нататък: #{PicFamilies.count_up(values[b] + 1, values[a])}. Това са #{diff}." ],
        answer: diff.to_s,
        check: "#{values[b]} и #{diff} правят #{values[a]}.",
        watch: "Питаме с колко са повече, а не колко са всичките."
      ),
      hints: [ "Сложи пръст на най-горната картинка на по-ниското стълбче. Колко картинки има още в другото?" ]
    )
  else
    least = c.level == 2 || (c.level == 3 && c.coin)
    best = least ? values.min : values.max
    trap = c.level == 4
    c.q(
      text: "Кои плодове са най-#{least ? 'малко' : 'много'}? Посочи стълбчето.",
      widget: WidgetKit.picture_choice(layout: "bottom",
                                       tiles: fruit.each_with_index.map { |(char, name), i| { pic: Pic.column(char, values[i], trap && values[i] == values.min ? 40 : 22), ok: values[i] == best, say: name } }),
      explanation: Explain.build(
        idea: "Всяка картинка в стълбчето е един плод. Броим картинките във всяко стълбче.",
        steps: [ "Броим: #{fruit.each_with_index.map { |(_, name), i| "#{name} са #{values[i]}" }.join(', ')}.",
                 "#{least ? 'Най-малкото' : 'Най-голямото'} число е #{best}." ],
        answer: fruit[values.index(best)][1],
        check: "Сравняваме #{best} с другите числа: #{least ? 'всички са повече' : 'всички са по-малко'}.",
        watch: trap ? "Гледаме колко са картинките, а не колко високо е стълбчето. Едрите картинки правят стълбчето високо." : "Броим картинките, без да прескачаме."
      ),
      hints: [ "Преброй картинките във всяко стълбче поотделно." ]
    )
  end
end

# ----------------------------------------------------------- За 6-годишни ---

Authoring.family "pic.signs", topic: "Числа и редици", area: PicFamilies::AREA, variants: PicFamilies::VARIANTS,
                 rungs: PicFamilies::SIX do |c|
  thing = c.pick(Preschool::THINGS)
  card = ->(value) { Pic.num(value, big: true, size: 40) }
  sum = nil

  case c.level
  when 0, 1
    left, right = c.int(1..6), c.int(1..6)
    redo_far = c.level.zero? && (left - right).abs < 2
    raise Authoring::Duplicate if redo_far

    right = left if c.level == 1 && c.int(0..99) < 35
    left_pic, right_pic = Pic.row(thing.emoji, left, 22), Pic.row(thing.emoji, right, 22)
  when 2
    left, right = c.int(1..9), c.int(1..9)
    left_pic, right_pic = card.(left), Pic.row(thing.emoji, right, 20)
  when 3
    left, right = c.int(1..10), c.int(1..10)
    left_pic, right_pic = card.(left), card.(right)
  when 4
    left = c.int(5..20)
    right = c.int(0..99) < 30 ? left : c.int(5..20)
    left_pic, right_pic = card.(left), card.(right)
  else
    a, b = c.int(1..6), c.int(1..4)
    sum = [ a, b ]
    left = a + b
    right = [ left + c.int(-2..2), 1 ].max
    left_pic, right_pic = card.("#{a} + #{b}"), card.(right)
  end

  sign = left < right ? "<" : (left > right ? ">" : "=")
  names = { "<" => "по-малко", "=" => "равно", ">" => "повече" }
  offered = c.level.zero? ? %w[< >] : %w[< = >]
  relation = { "<" => "е по-малко от", ">" => "е повече от", "=" => "е колкото" }[sign]

  c.q(
    text: "Кой знак трябва да е в празната кутийка?",
    widget: WidgetKit.picture_choice(scene: [ left_pic, Pic.slot, right_pic ],
                                     tiles: offered.map { |s| { pic: Pic.num(s), ok: s == sign, say: names[s] } }),
    explanation: Explain.build(
      idea: "Сравняваме лявото и дясното. Знакът < и знакът > са отворени към по-голямото.",
      steps: [ sum ? "Отляво е #{sum[0]} + #{sum[1]}, това са #{left}." : "Отляво са #{left}.",
               "Отдясно са #{right}.",
               "#{left} #{relation} #{right}." ],
      answer: sign,
      check: sign == "=" ? "Свързваме по едно отляво и отдясно и нищо не остава само." : "Отворената страна на знака гледа към #{[ left, right ].max}, което е по-голямото.",
      watch: sign == "=" ? "Когато са равни, слагаме =." : "Човката на знака се отваря към по-голямото, а острият край сочи по-малкото."
    ),
    hints: [ "Кое е повече: лявото или дясното? Знакът се отваря към него." ]
  )
end

Authoring.family "pic.teens", topic: "Числа и редици", area: PicFamilies::AREA, variants: PicFamilies::VARIANTS,
                 rungs: PicFamilies::SIX do |c|
  d = c.int(c.by_level([ 1..3, 1..5, 1..9, 2..9, 1..9, 1..9 ]))
  n = 10 + d
  frames = ->(ones, width = 200) { Pic.group([ Pic.frame(10, width), Pic.frame(ones, width) ], dir: "col", gap: 6) }

  case c.level
  when 5
    c.q(
      text: "Посочи рамките, които показват #{n}.",
      widget: WidgetKit.picture_choice(scene: [ Pic.num(n, big: true) ],
                                       tiles: PicFamilies.near(c, n, 3, lo: 11, hi: 20).map { |v| { pic: frames.(v - 10, 110), ok: v == n, say: v.to_s } }),
      explanation: Explain.build(
        idea: "Числата от 11 до 20 са една пълна десетка и още няколко.",
        steps: [ "#{n} е 10 и още #{d}.", "Търсим една пълна рамка и още #{d} точки във втората." ],
        answer: "рамките с 10 и #{d}",
        check: "Броим от 10 нататък по точките на втората рамка: #{PicFamilies.count_up(11, n)}.",
        watch: "Пълната рамка е 10. Броим само точките във втората."
      ),
      hints: [ "Колко точки са в пълната рамка? Колко още трябват до числото?" ]
    )
  when 4
    c.q(
      text: "Колко още точки трябват, за да станат 20?",
      widget: WidgetKit.picture_choice(scene: [ frames.(d) ], tiles: PicFamilies.number_tiles(c, 10 - d, lo: 0, hi: 10)),
      explanation: Explain.build(
        idea: "Две пълни рамки са 20. Липсват толкова точки, колкото празни места има.",
        steps: [ "Първата рамка е пълна: 10. Във втората има #{d}, общо #{n}.", "Във втората рамка остават #{10 - d} празни места." ],
        answer: (10 - d).to_s,
        check: "#{n} и #{10 - d} правят 20.",
        watch: "Броим празните места, а не точките."
      ),
      hints: [ "Преброй празните места във втората рамка." ]
    )
  else
    options = c.level == 3 ? PicFamilies.shuffle(c, [ n, (d * 10) + 1, n + 1 ].uniq) : PicFamilies.near(c, n, 3, lo: 11, hi: 20)
    raise Authoring::Duplicate unless options.size == 3

    c.q(
      text: "Колко точки има в двете рамки?",
      widget: WidgetKit.picture_choice(scene: [ frames.(d) ], tiles: options.map { |v| { pic: Pic.num(v), ok: v == n, say: v.to_s } }),
      explanation: Explain.build(
        idea: "Пълната рамка е 10. Числата до 20 са 10 и още малко.",
        steps: [ "Първата рамка е пълна: 10.", "Във втората има #{d}. 10 и #{d} са #{n}." ],
        answer: n.to_s,
        check: "Броим от 10 нататък по точките на втората рамка: #{PicFamilies.count_up(11, n)}.",
        watch: c.level == 3 ? "Пишем първо 1 за десетката, после #{d} за единиците: #{n}, а не #{(d * 10) + 1}." : "Не броим пълната рамка точка по точка: тя е 10."
      ),
      hints: [ "Колко точки има в пълната рамка? Колко са във втората?" ]
    )
  end
end

Authoring.family "pic.clock", topic: "Логически задачи", area: PicFamilies::AREA, variants: PicFamilies::VARIANTS,
                 rungs: PicFamilies::SIX do |c|
  h = c.int(1..12)
  wrap = ->(v) { PicSix.wrap(v) }

  case c.level
  when 4
    c.q(
      text: "Колко часа показва часовникът?",
      widget: WidgetKit.picture_choice(scene: [ Pic.clock(h, 0, 140) ],
                                       tiles: PicFamilies.near(c, h, 3, lo: 1, hi: 12).map { |v| { pic: Pic.num(v), ok: v == h, say: v.to_s } }),
      explanation: Explain.build(
        idea: "Когато дългата стрелка е на 12, часът е цял. Късата стрелка казва колко е часът.",
        steps: [ "Дългата стрелка е на 12.", "Късата стрелка сочи #{h}." ],
        answer: "часът е #{h}",
        check: "Ако дългата стрелка тръгне и обиколи веднъж, късата ще стигне #{wrap.(h + 1)}.",
        watch: "Четем късата стрелка. Дългата на 12 само казва, че часът е цял."
      ),
      hints: [ "Коя стрелка е късата? Към кое число сочи?" ]
    )
  when 5
    k = c.int(1..2)
    later = wrap.(h + k)
    options = PicFamilies.shuffle(c, [ later, wrap.(h - k), h ])
    c.q(
      text: "Сега часът е #{h}. Посочи часовника, който ще показва след #{PicSix.hours(k)}.",
      widget: WidgetKit.picture_choice(scene: [ Pic.clock(h, 0, 110) ],
                                       tiles: options.map { |v| { pic: Pic.clock(v, 0, 84), ok: v == later, say: "#{v} часа" } }),
      explanation: Explain.build(
        idea: "За един час късата стрелка отива на следващото число.",
        steps: [ "Сега късата стрелка сочи #{h}.",
                 k == 1 ? "След 1 час тя сочи #{later}." : "След 1 час сочи #{wrap.(h + 1)}, след още 1 час сочи #{later}." ],
        answer: "часът е #{later}",
        check: "Броим по часовника от #{h} напред #{k == 1 ? 'едно число' : 'две числа'}: стигаме #{later}.",
        watch: "След това часът е по-късно, затова стрелката отива напред, а не назад."
      ),
      hints: [ "Накъде се върти стрелката на часовника? Колко числа трябва да мине?" ]
    )
  when 3
    options = PicFamilies.shuffle(c, [ [ h, 30 ], [ h, 0 ], [ wrap.(h - 1), 30 ] ])
    c.q(
      text: "Посочи часовника, който показва #{h} и половина.",
      widget: WidgetKit.picture_choice(tiles: options.map { |hour, min| { pic: Pic.clock(hour, min, 84), ok: hour == h && min == 30, say: min.zero? ? "#{hour} часа" : "#{hour} и половина" } }),
      explanation: Explain.build(
        idea: "При „и половина“ дългата стрелка е на 6, а късата е между две числа.",
        steps: [ "Дългата стрелка трябва да е на 6.", "Късата трябва да е между #{h} и #{wrap.(h + 1)}: часът е минал #{h}, но още не е #{wrap.(h + 1)}." ],
        answer: "#{h} и половина",
        check: "Половин час по-късно ще е точно #{wrap.(h + 1)}.",
        watch: "Ако късата стрелка е между #{wrap.(h - 1)} и #{h}, часът е #{wrap.(h - 1)} и половина."
      ),
      hints: [ "Къде е дългата стрелка при половин час? Между кои числа е късата?" ]
    )
  else
    options = [ [ h, 0 ] ]
    if c.level == 2
      # The hands swapped: the long hand on the hour, the short one near 12.
      options << [ 12, h * 5 ] unless h == 12
      mirror = wrap.(12 - h)
      options << [ mirror, 0 ] unless mirror == h
    end
    want = c.by_level([ 3, 4, 3 ])
    guard = 0
    while options.size < want && (guard += 1) < 100
      v = c.int(1..12)
      next if options.include?([ v, 0 ])
      next if c.level.zero? && ([ (v - h).abs, 12 - (v - h).abs ].min < 3)

      options << [ v, 0 ]
    end
    raise Authoring::Duplicate unless options.size == want

    c.q(
      text: "Посочи часовника, на който часът е #{h}.",
      widget: WidgetKit.picture_choice(tiles: PicFamilies.shuffle(c, options).map { |hour, min| { pic: Pic.clock(hour, min, 84), ok: hour == h && min.zero?, say: min.zero? ? "#{hour} часа" : "#{hour}:#{format('%02d', min)}" } }),
      explanation: Explain.build(
        idea: "Когато часът е цял, дългата стрелка е на 12, а късата сочи часа.",
        steps: [ "Търсим часовник с дългата стрелка на 12.", "Късата стрелка трябва да сочи #{h}." ],
        answer: "часовникът с къса стрелка на #{h}",
        check: "На другите часовници късата стрелка сочи друго число#{c.level == 2 ? ' или стрелките са разменени' : ''}.",
        watch: "Късата стрелка е за часа, дългата е за минутите."
      ),
      hints: [ "Къде трябва да е дългата стрелка, когато часът е цял?" ]
    )
  end
end

Authoring.family "pic.coins", topic: "Текстови задачи", area: PicFamilies::AREA, variants: PicFamilies::VARIANTS,
                 rungs: PicFamilies::SIX do |c|
  make = lambda do |total|
    twos = c.int(0..(total / 2))
    [ 2 ] * twos + [ 1 ] * (total - (2 * twos))
  end
  running = ->(list) { list.each_with_object([]) { |v, sums| sums << ((sums.last || 0) + v) }.join(", ") }
  with_two = ->(list) { list.include?(2) ? list : [ 2 ] + list.drop(2) }

  if c.level <= 3
    list =
      case c.level
      when 0 then [ 1 ] * c.int(1..5)
      when 1 then [ 2 ] + [ 1 ] * (c.int(3..6) - 2)
      when 2 then with_two.(make.(c.int(4..7)))
      else with_two.(make.(c.int(6..10)))
      end
    total = list.sum
    c.q(
      text: "Колко евро има тук?",
      widget: WidgetKit.picture_choice(scene: [ Pic.coins(list) ], tiles: PicFamilies.number_tiles(c, total, lo: 1, hi: 10)),
      explanation: Explain.build(
        idea: "Всяка монета струва числото, написано на нея: 1 евро или 2 евро.",
        steps: [ list.include?(2) ? "Монетата с 2 е 2 евро, затова при нея броим две наведнъж." : "Всяка монета е 1 евро, затова просто ги броим.",
                 "Броим: #{running.(list)}." ],
        answer: "#{total} евро",
        check: list.include?(2) ? "Монетите с 2 са #{list.count(2)}, това са #{list.count(2) * 2} евро. С монетите с 1 стават #{total}." : "Монетите са #{list.size}, по 1 евро всяка: #{total} евро.",
        watch: list.include?(2) ? "Не броим монетите, а колко евро са: монетата с 2 е 2 евро." : "Не пропускаме монета."
      ),
      hints: [ "Погледни числото на всяка монета. Започни от монетите с 2." ]
    )
  else
    n = c.int(3..9)
    purses = PicFamilies.near(c, n, 3, lo: 2, hi: 10).map { |v| [ v, make.(v) ] }
    ice = c.level == 5
    c.q(
      text: ice ? "Сладоледът струва #{n} евро. С кое портмоне ще го платим точно?" : "Посочи портмонето, в което има точно #{n} евро.",
      widget: WidgetKit.picture_choice(scene: ice ? [ Pic.emoji("🍦", 64), Pic.num("#{n} €", big: true, size: 40) ] : [],
                                       tiles: purses.map { |v, list| { pic: Pic.coins(list), ok: v == n, say: "#{v} евро" } }),
      explanation: Explain.build(
        idea: "Броим колко евро има във всяко портмоне. Монетата с 2 е 2 евро.",
        steps: purses.map { |v, list| "В едно портмоне: #{running.(list)}. Това са #{v} евро." },
        answer: "портмонето с #{n} евро",
        check: "Сборът на монетите в него е точно #{n}.",
        watch: ice ? "Трябва точно #{n} евро, нито повече, нито по-малко." : "Не броим монетите, а колко евро са."
      ),
      hints: [ "Преброй евровете във всяко портмоне. Започни от монетите с 2." ]
    )
  end
end

Authoring.family "pic.story", topic: "Текстови задачи", area: PicFamilies::AREA, variants: PicFamilies::VARIANTS,
                 rungs: PicFamilies::SIX do |c|
  pic, many, where, come, came, go = c.pick(PicSix::STORY)
  card = ->(text) { Pic.num(text, size: 28) }

  case c.level
  when 4
    a, b = c.int(2..4), c.int(2..3)
    gone = c.int(2..(a + b - 1))
    answer = "#{a} + #{b} − #{gone}"
    options = [ answer, "#{a} + #{b} + #{gone}", "#{a} − #{b} + #{gone}", "#{a + b} − #{b}" ].uniq
    c.q(
      text: "#{where} има #{a} #{many}. #{come} #{b}. После #{go.downcase} #{gone}. Коя сметка разказва това?",
      widget: WidgetKit.picture_choice(scene: [ Pic.row(pic, a, 28), Pic.op("+"), Pic.row(pic, b, 28), Pic.op("−"), Pic.row(pic, gone, 28, crossed: gone) ],
                                       tiles: PicFamilies.shuffle(c, options).map { |o| { pic: card.(o), ok: o == answer, say: o } }),
      explanation: Explain.build(
        idea: "Когато идват още, събираме. Когато си отиват, изваждаме. Сметката следва картинката по ред.",
        steps: [ "Първо са #{a}.", "Идват още #{b}: + #{b}.", "После #{gone} си отиват: − #{gone}." ],
        answer: "#{answer} = #{a + b - gone}",
        check: "#{a} + #{b} = #{a + b}, а #{a + b} − #{gone} = #{a + b - gone}. Толкова остават на картинката.",
        watch: "Отиващите си ги изваждаме, а не ги събираме."
      ),
      hints: [ "Какво става първо и какво после? Кое е „още“ и кое е „отиват си“?" ]
    )
  when 5
    b = c.int(2..4)
    total = c.int((b + 1)..9)
    a = total - b
    c.q(
      text: "#{where} имаше няколко #{many}. #{came} #{b} и станаха #{total}. Колко бяха в началото?",
      widget: WidgetKit.picture_choice(scene: [ Pic.slot, Pic.op("+"), Pic.row(pic, b, 28), Pic.op("="), Pic.row(pic, total, 22) ],
                                       tiles: PicFamilies.number_tiles(c, a, lo: 1, hi: 10)),
      explanation: Explain.build(
        idea: "Знаем колко станаха и колко дойдоха. Търсим колко бяха в началото.",
        steps: [ "Колко и #{b} правят #{total}?", "Махаме дошлите: #{total} − #{b} = #{a}." ],
        answer: a.to_s,
        check: "#{a} + #{b} = #{total}, колкото станаха.",
        watch: "Не събираме #{total} и #{b}. Дошлите са вече вътре в #{total}."
      ),
      hints: [ "Закрий с пръст дошлите на картинката. Колко остават?" ]
    )
  else
    leaving = c.level >= 1 && c.coin
    if leaving
      a = c.int(3..7)
      b = c.int(2..(a - 1))
    else
      a = c.int(c.level == 3 ? 3..6 : 2..5)
      b = c.int(2..(c.level == 3 ? a - 1 : 4))
    end
    result = leaving ? a - b : a + b
    answer = leaving ? "#{a} − #{b}" : "#{a} + #{b}"
    other = leaving ? "#{a} + #{b}" : "#{a} − #{b}"
    options =
      case c.level
      when 0 then [ answer, a > b ? "#{a} − #{b}" : "#{b} + #{b}" ]
      when 1 then leaving ? [ answer, other, "#{a - b} + #{b}" ] : [ answer, "#{a + b} − #{b}", "#{b} + #{b}" ]
      when 2 then [ answer, "#{b} − #{a}", leaving ? other : "#{a} + #{a}" ]
      else
        answer = "#{answer} = #{result}"
        [ answer, "#{leaving ? "#{a} − #{b}" : "#{a} + #{b}"} = #{result + 1}", "#{other} = #{leaving ? a + b : a - b}" ]
      end
    options = options.uniq
    raise Authoring::Duplicate if options.size < 2

    scene = leaving ? [ Pic.row(pic, a, 30, crossed: b) ] : [ Pic.row(pic, a, 30), Pic.op("+"), Pic.row(pic, b, 30) ]
    c.q(
      text: "#{where} има #{a} #{many}. #{leaving ? go : come} #{b}. Коя сметка разказва това?",
      widget: WidgetKit.picture_choice(scene: scene, tiles: PicFamilies.shuffle(c, options).map { |o| { pic: card.(o), ok: o == answer, say: o } }),
      explanation: Explain.build(
        idea: leaving ? "Когато някои си отиват, изваждаме: от колкото бяха махаме отишлите." : "Когато идват още, събираме: към колкото бяха добавяме дошлите.",
        steps: [ "В началото са #{a}.", leaving ? "#{go} #{b}, затова изваждаме #{b}." : "#{come} #{b}, затова прибавяме #{b}." ],
        answer: "#{leaving ? "#{a} − #{b}" : "#{a} + #{b}"} = #{result}",
        check: leaving ? "Броим незачертаните на картинката: #{result}." : "Броим всички на картинката: #{result}.",
        watch: leaving ? "При изваждане първо пишем колко бяха, после колко си отидоха: #{a} − #{b}, а не #{b} − #{a}." : "Идват още, значи стават повече: събираме, не изваждаме."
      ),
      hints: [ "Стават ли повече или по-малко? Тогава събираме или изваждаме?" ]
    )
  end
end

Authoring.family "pic.ten", topic: "Събиране и изваждане", area: PicFamilies::AREA, variants: PicFamilies::VARIANTS,
                 rungs: PicFamilies::SIX do |c|
  case c.level
  when 3, 4
    a = c.int(1..9)
    want = c.level == 3 ? 3 : 4
    pairs = [ [ a, 10 - a ] ]
    guard = 0
    while pairs.size < want && (guard += 1) < 200
      x = c.int(1..9)
      # The hard rung offers sums of 9 and 11 only: near misses.
      y = c.level == 4 ? (c.coin ? 9 - x : 11 - x) : c.int(1..9)
      next unless y.between?(1, 9) && x + y != 10 && !pairs.include?([ x, y ])

      pairs << [ x, y ]
    end
    raise Authoring::Duplicate unless pairs.size == want

    c.q(
      text: "Кои две карти правят заедно 10?",
      widget: WidgetKit.picture_choice(tiles: PicFamilies.shuffle(c, pairs).map { |x, y| { pic: Pic.num("#{x} и #{y}", size: 30), ok: x + y == 10, say: "#{x} и #{y}" } }),
      explanation: Explain.build(
        idea: "Събираме двете числа на всяка двойка и търсим сбор 10.",
        steps: pairs.map { |x, y| "#{x} + #{y} = #{x + y}." },
        answer: "#{a} и #{10 - a}",
        check: "Броим от #{a} нататък още #{10 - a}: #{PicFamilies.count_up(a + 1, 10)}. Стигаме 10.",
        watch: "Двойка със сбор 9 или 11 е близо, но не е 10."
      ),
      hints: [ "Събери числата на всяка карта. Кой сбор е точно 10?" ]
    )
  when 5
    a = c.int(1..5)
    b = c.int(1..(8 - a))
    missing = 10 - a - b
    c.q(
      text: "Кое число трябва да е в кутийката? #{a} + □ + #{b} = 10",
      widget: WidgetKit.picture_choice(scene: [ Pic.num("#{a} +"), Pic.slot, Pic.num("+ #{b} = 10") ], tiles: PicFamilies.number_tiles(c, missing, lo: 0, hi: 10)),
      explanation: Explain.build(
        idea: "Събираме числата, които знаем, и търсим колко липсват до 10.",
        steps: [ "#{a} + #{b} = #{a + b}.", "До 10 липсват #{missing}: #{a + b} + #{missing} = 10." ],
        answer: missing.to_s,
        check: "#{a} + #{missing} + #{b} = 10.",
        watch: "Числото в кутийката е само липсващото, не целият сбор."
      ),
      hints: [ "Първо събери двете числа, които виждаш. Колко още до 10?" ]
    )
  else
    n = c.level.zero? ? c.int(5..9) : c.int(1..9)
    frame = c.level <= 1
    c.q(
      text: "Посочи картата, която с #{n} прави 10.",
      widget: WidgetKit.picture_choice(scene: [ frame ? Pic.frame(n, 230) : Pic.num(n, big: true) ], tiles: PicFamilies.number_tiles(c, 10 - n, lo: 0, hi: 10)),
      explanation: Explain.build(
        idea: "10 се прави от две числа. Търсим числото, което допълва #{n} до 10.",
        steps: [ frame ? "В рамката има #{n} точки и #{10 - n} празни места." : "Броим от #{n} нататък до 10: #{PicFamilies.count_up(n + 1, 10)}.",
                 "#{n} и #{10 - n} правят 10." ],
        answer: (10 - n).to_s,
        check: "#{n} + #{10 - n} = 10.",
        watch: "Търсим колко липсват до 10, а не самото #{n}."
      ),
      hints: [ frame ? "Преброй празните места в рамката." : "Започни от числото на картата и брой нагоре до 10 на пръсти." ]
    )
  end
end

Authoring.family "pic.robot", topic: "Логически задачи", area: PicFamilies::AREA, variants: PicFamilies::VARIANTS,
                 rungs: PicFamilies::SIX do |c|
  size = c.level < 2 ? 3 : 4
  length = c.level + 1
  start = pos = steps = nil

  30.times do
    start = [ c.int(0..(size - 1)), c.int(0..(size - 1)) ]
    pos = start.dup
    steps = []
    tries = 0
    while steps.size < length && (tries += 1) < 80
      arrow = c.level.zero? && steps.any? ? steps.last : c.pick(PicSix::ARROWS.keys)
      dx, dy, = PicSix::ARROWS[arrow]
      nx, ny = pos[0] + dx, pos[1] + dy
      next unless nx.between?(0, size - 1) && ny.between?(0, size - 1)

      last = steps.last && PicSix::ARROWS[steps.last]
      next if last && last[0] == -dx && last[1] == -dy

      steps << arrow
      pos = [ nx, ny ]
    end
    break if steps.size == length && pos != start
  end
  raise Authoring::Duplicate unless steps.size == length && pos != start

  stop = (pos[1] * size) + pos[0]
  from = (start[1] * size) + start[0]
  words = steps.map { |arrow| PicSix::ARROWS[arrow][2] }

  c.q(
    text: "Роботът прави стъпките една по една. Посочи квадратчето, където ще спре.",
    widget: WidgetKit.picture_choice(scene: steps.map { |arrow| Pic.arrow(arrow) }, layout: "grid#{size}",
                                     tiles: Array.new(size * size) { |i| { pic: i == from ? [ Pic.emoji("🤖", 34) ] : [], ok: i == stop } }),
    explanation: Explain.build(
      idea: "Всяка стрелка е една стъпка на едно квадратче в нейната посока. Правим ги по ред.",
      steps: [ "Тръгваме от квадратчето на робота.", "Стъпките са: #{words.join(', ')}." ],
      answer: "квадратчето, до което стигат всички #{length == 1 ? 'стъпка' : "#{length} стъпки"}",
      check: "Минаваме пътя още веднъж с пръст и броим стъпките: #{length}.",
      watch: "Една стрелка е точно едно квадратче. Не прескачаме и не пропускаме стрелка."
    ),
    hints: [ "Сложи пръст на робота и мести го по едно квадратче за всяка стрелка." ]
  )
end
