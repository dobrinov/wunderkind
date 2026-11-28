module GoalsHelper
  # A goal read back as the sentence a parent would say. „Поне 15 минути на
  # ден, 5 дни" rather than „minutes/daily/5/15", because every screen that
  # shows a goal — the parent's list, the child's card, the form's preview —
  # has to say the same thing in the same words.
  #
  # A goal of several conditions reads them in one breath: „поне 10 минути
  # тренировка на ден, 4 дни, поне 70% верни“, and one that counts a single
  # parent assignment names it at the end.
  def goal_sentence(goal)
    conditions = goal.conditions
    parts = []

    if (bars = conditions.day_bars).any?
      words = bars.map { |metric, bar| "#{bar} #{t("goals.metrics.#{metric}")}" }.to_sentence
      parts << t("goals.sentence.days", bars: words, count: conditions.days["count"])
    end
    if conditions.total
      metric, amount = conditions.total.first
      parts << t("goals.sentence.total", count: amount, unit: t("goals.metrics.#{metric}"))
    end
    parts << t("goals.sentence.accuracy", percent: conditions.accuracy) if conditions.accuracy
    if goal.parent_assignment
      parts << t("goals.sentence.in_assignment", name: assignment_exercise_names(goal.parent_assignment))
    end

    parts.join(", ")
  end

  # One condition's standing in a few words, for the lines under a goal's bar.
  def goal_check_line(check)
    case check.key
    when :days then t("goals.check.days", done: check.done, target: check.target)
    when :total then t("goals.check.total", done: check.done, target: check.target)
    else
      if check.waiting?
        t("goals.check.accuracy_waiting", count: check.answered.to_i, needed: Goals::MIN_ACCURACY_ANSWERS)
      else
        t("goals.check.accuracy", percent: check.done, target: check.target)
      end
    end
  end

  # When it has to be done by, and whether it comes round again.
  def goal_period_sentence(goal)
    return t("goals.period_sentence.once", date: l(goal.ends_on, format: :short)) if goal.once?

    t("goals.period_sentence.#{goal.period}")
  end

  # „от 28 септ до 4 окт" — which particular week or month is being counted.
  def goal_window(period)
    start, finish = period

    t("goals.window", from: l(start, format: :short), to: l(finish, format: :short))
  end
end
