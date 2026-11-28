# Something a parent asks a child to practise on top of the daily session —
# „осем задачи със събиране с преминаване, от понеделник до петък след
# училище“. The parent names one to three exercises (Exercises, read from
# config/exercises.yml), how many problems, how hard relative to the child,
# and when: once on a day, every day, or on chosen weekdays, from a date and
# optionally until one, and optionally not before a time of day.
#
# Each day it is due becomes an ordinary session of `kind: :parent`
# (ParentAssignments.start!), measured like any practice — hints, skips, XP,
# streak and badges all work the way they do everywhere. A day nobody opened
# simply passes: nothing piles up for tomorrow, because a child who finds
# three days of homework waiting is a child who stops opening the app.
#
# The stance of Goal and PracticeFocus: never edited. A parent who wants
# something different stops this one and sets another, so the statistics of
# what was asked stay the statistics of what was done. Progress is not stored
# either; ParentAssignments::Report reads it off the sessions.
class ParentAssignment < ApplicationRecord
  MAX_EXERCISES = 3
  QUESTION_COUNTS = [ 5, 8, 10, 15 ].freeze

  belongs_to :child, class_name: "User"
  belongs_to :parent, class_name: "User"
  has_many :assignments, dependent: :nullify
  has_many :goals, dependent: :nullify

  # How hard, against the child's rating in what is asked: the same target as
  # everyday practice, or a step either side of it (ParentAssignments::LIFT).
  enum :level, { easier: 0, at: 1, harder: 2 }

  # `weekdays` holds the days for `chosen_days`, as Date#cwday (1 Monday … 7
  # Sunday). `once` is the one day `starts_on`.
  enum :schedule, { once: 0, daily: 1, chosen_days: 2 }

  scope :active, -> { where(archived_at: nil) }

  validates :question_count, inclusion: { in: QUESTION_COUNTS }
  validates :starts_on, presence: true
  validate :exercises_known
  validate :weekdays_chosen
  validate :ends_after_it_starts
  validates :available_from_minute, numericality: { only_integer: true, in: 0...(24 * 60) }, allow_nil: true

  def archived? = archived_at.present?

  def archive!
    update!(archived_at: Time.current)
  end

  def exercise_records = Exercises.find_all(exercises)

  # Whether `date` is one of its days. A day before it starts, after it ends
  # or after it was stopped is not.
  def due_on?(date)
    return false if date < starts_on
    return false if ends_on && date > ends_on
    return false if archived_at && date > archived_at.to_date

    case schedule
    when "once" then date == starts_on
    when "daily" then true
    else weekdays.include?(date.cwday)
    end
  end

  # The first day from `from` it is due, within a fortnight — for „the first
  # day is Monday" before anything was due. nil once it is over.
  def next_due_on(from = Time.zone.today)
    (from..(from + 14)).find { |date| due_on?(date) }
  end

  # The last day it can still be due: the one day of a single assignment, the
  # end date of a scheduled one, or nil while it runs open-ended.
  def last_day
    once? ? starts_on : ends_on
  end

  def finished?(today = Time.zone.today)
    archived? || (last_day.present? && today > last_day)
  end

  # Not before this time of day — „след училище“. nil is any time.
  def open_at?(time)
    available_from_minute.nil? || time.hour * 60 + time.min >= available_from_minute
  end

  def available_from_label
    return if available_from_minute.nil?

    format("%<hours>d:%<minutes>02d", hours: available_from_minute / 60, minutes: available_from_minute % 60)
  end

  private

  def exercises_known
    if exercises.blank?
      errors.add(:exercises, :blank)
    elsif exercises.size > MAX_EXERCISES
      errors.add(:exercises, :too_many, count: MAX_EXERCISES)
    elsif exercise_records.size != exercises.uniq.size
      errors.add(:exercises, :unknown)
    end
  end

  def weekdays_chosen
    return unless chosen_days?

    errors.add(:weekdays, :blank) if weekdays.blank? || !weekdays.all? { |day| (1..7).cover?(day) }
  end

  def ends_after_it_starts
    return if ends_on.nil? || starts_on.nil? || ends_on >= starts_on

    errors.add(:ends_on, :before_start)
  end
end
