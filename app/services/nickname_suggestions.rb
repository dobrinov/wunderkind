# A nickname offered ready-made on the join page (LeaderboardJoinsController),
# so being on the weekly board is one tap rather than a blank field to fill:
# most students never picked a nickname when one was required, and so were
# never on the board. An adjective that agrees with its noun („Смел Делфин“,
# „Бърза Комета“, „Хитро Зайче“), checked against NicknameRules and the
# nicknames already taken.
module NicknameSuggestions
  ADJECTIVES = [
    %w[Смел Смела Смело], %w[Бърз Бърза Бързо], %w[Хитър Хитра Хитро], %w[Весел Весела Весело],
    %w[Звезден Звездна Звездно], %w[Мъдър Мъдра Мъдро], %w[Ловък Ловка Ловко], %w[Пъргав Пъргава Пъргаво],
    %w[Слънчев Слънчева Слънчево], %w[Летящ Летяща Летящо]
  ].freeze
  NOUNS = {
    0 => %w[Делфин Тигър Сокол Орел Лъв Пингвин Дракон Таралеж Енот Кит],
    1 => %w[Комета Лисица Звезда Ракета Пчела Сова Мълния Пантера Котка Катерица],
    2 => %w[Зайче Мече Лъвче Тигърче Пиле Кубче]
  }.freeze

  module_function

  def pick(random: Random.new)
    20.times do
      gender, nouns = NOUNS.to_a.sample(random: random)
      candidate = "#{ADJECTIVES.sample(random: random)[gender]} #{nouns.sample(random: random)}"
      return candidate if free?(candidate)
    end

    loop do
      candidate = "#{ADJECTIVES.sample(random: random)[0]} #{NOUNS[0].sample(random: random)} #{random.rand(10..99)}"
      return candidate if free?(candidate)
    end
  end

  def free?(nickname)
    NicknameRules.problem(nickname).nil? && !User.where("lower(nickname) = ?", nickname.downcase).exists?
  end
end
