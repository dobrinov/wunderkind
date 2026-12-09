# How fatigue (Steps) is told to a student: one colour per level, the share of
# steps the next answer pays, and when rest brings full strength back.
module StepsHelper
  FATIGUE_TONES = {
    fresh: { chip: "bg-green-50 text-green-800 ring-green-200", bar: "bg-green-500", note: "border-green-100 bg-green-50 text-green-900" },
    winded: { chip: "bg-reward-50 text-reward-800 ring-reward-200", bar: "bg-reward-400", note: "border-reward-100 bg-reward-50 text-reward-900" },
    tired: { chip: "bg-orange-50 text-orange-800 ring-orange-200", bar: "bg-orange-500", note: "border-orange-100 bg-orange-50 text-orange-900" },
    exhausted: { chip: "bg-red-50 text-red-800 ring-red-200", bar: "bg-red-500", note: "border-red-100 bg-red-50 text-red-900" }
  }.freeze

  def fatigue_tone(key) = FATIGUE_TONES.fetch(key.to_sym)

  def fatigue_label(key) = t("steps.fatigue.levels.#{key}")

  def fatigue_percent(state) = (state.rate * 100).round

  def fatigue_emoji(key) = { fresh: "💪", winded: "😅", tired: "🥵", exhausted: "😴" }.fetch(key.to_sym)

  # Whole minutes of rest until `time`, never 0 while there is any to go.
  def rest_minutes(time) = [ ((time - Time.current) / 60.0).ceil, 1 ].max

  def rest_clock(time) = l(time, format: "%H:%M")

  # One sentence: what the next answer pays, and what rest would bring.
  def fatigue_line(state)
    if state.exhausted?
      t("steps.fatigue.exhausted_line", time: rest_clock(state.rested_at), minutes: rest_minutes(state.rested_at))
    elsif state.fresh?
      t("steps.fatigue.fresh_line")
    else
      t("steps.fatigue.tired_line", percent: fatigue_percent(state), minutes: rest_minutes(state.rested_at))
    end
  end
end
