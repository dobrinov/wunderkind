module ParentAssignmentsHelper
  # „Събиране с преминаване и изваждане със заемане“: the exercises in the
  # parent's own order, joined the way a sentence would.
  def assignment_exercise_names(assignment)
    names = assignment.exercise_records.map(&:name)
    names.each_with_index.map { |name, index| index.zero? ? name : name.sub(/\A./) { |letter| letter.downcase } }.to_sentence
  end

  # When it is due, in one line: „Пон–Пет от 14:00 · до 21 дек.“, „Всеки ден“,
  # „Еднократно, 30 ноем.“.
  def assignment_schedule_line(assignment)
    parts = [ schedule_words(assignment) ]
    parts.last << " " << t("parent_assignments.from_time", time: assignment.available_from_label) if assignment.available_from_minute
    parts << t("parent_assignments.until", date: l(assignment.ends_on, format: :short)) if assignment.ends_on && !assignment.once?
    parts.join(" · ")
  end

  def assignment_level_word(assignment)
    t("parent_assignments.levels.#{assignment.level}")
  end

  private

  def schedule_words(assignment)
    case assignment.schedule
    when "once" then t("parent_assignments.schedule_line.once", date: l(assignment.starts_on, format: :short))
    when "daily" then t("parent_assignments.schedule_line.daily").dup
    else weekday_words(assignment.weekdays)
    end
  end

  # Mon–Fri as „Пон–Пет“, the weekend as „Съб–Нед“, anything else listed.
  def weekday_words(days)
    names = t("parent_assignments.weekday_names")
    sorted = days.sort
    return t("parent_assignments.schedule_line.daily").dup if sorted == (1..7).to_a
    return "#{names[sorted.first - 1]}–#{names[sorted.last - 1]}" if sorted.size > 2 && sorted == (sorted.first..sorted.last).to_a

    sorted.map { |day| names[day - 1] }.join(", ")
  end
end
