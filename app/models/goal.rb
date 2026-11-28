# Something a parent has asked of a child, and what they promised for it.
#
# The example that shaped the model: "fifteen minutes a day for a week, and you
# get an hour of Minecraft at the weekend." Three things come out of that
# sentence and each is a column — what is being counted (`metric`), whether it
# is counted a day at a time or added up (`mode`), and how often the whole
# thing comes round again (`period`).
#
# `mode: :daily` is the shape that sentence actually has: a bar to clear each
# day (`threshold`) and a number of days to clear it on (`target`). Target is a
# *count of days* and not "every day" on purpose — a goal a child loses for one
# bad Tuesday is a goal they stop trying for on Wednesday. A parent who means
# every day sets seven.
#
# Goals v2 lets one goal ask several things at once, all of which must hold:
# a bar to clear on enough days (minutes and/or problems, „в същите дни“), a
# total for the period, and a share of right answers. They live in `criteria`
# (see #conditions); a goal saved before that has none and is read from the
# three columns above, which a goal with criteria still fills from its main
# condition so an older release reads it as the goal it most resembles.
class Goal < ApplicationRecord
  # The celebrations a child can be shown when a goal is won
  # (goals/_celebration), roughly by age: stars for the youngest, a trophy,
  # a quiet closing ring for teenagers, and the rocket for anyone.
  CELEBRATIONS = %w[stars trophy level rocket].freeze
  DAY_BARS = %w[minutes problems correct].freeze
  BAR_LIMIT = 1000
  TOTAL_LIMIT = 10_000

  # What a goal asks, however it was saved. `days` is { "minutes" => 10,
  # "problems" => 8, "count" => 4 } — a day counts when it clears every bar
  # in it, and `count` such days are wanted; `total` is one { metric => n }
  # for the whole period; `accuracy` the per cent of right answers wanted
  # over it. Any of them may be nil.
  Conditions = Data.define(:days, :total, :accuracy) do
    def effort? = days.present? || total.present?
    def any? = effort? || accuracy.present?
    def day_bars = days ? days.except("count") : {}
  end

  belongs_to :parent, class_name: "User"
  belongs_to :child, class_name: "User"
  # Counting only the sessions of one parent assignment — „задачата в 4 от 5
  # дни“ — instead of all practice.
  belongs_to :parent_assignment, optional: true
  has_many :awards, class_name: "GoalAward", dependent: :destroy

  # What is counted. All three read the *effort* scopes rather than the
  # measured ones — a mistakes session is real work a child did, and a parent
  # promising a reward for practice means practice.
  enum :metric, { minutes: 0, problems: 1, correct: 2 }

  # Whether the target is days-that-counted or a running total.
  enum :mode, { daily: 0, total: 1 }

  # How often it comes round. A weekly goal is a standing arrangement that
  # earns its reward again every week, which is what a parent saying "weekly"
  # means; `once` is a single window with an end date.
  enum :period, { week: 0, month: 1, once: 2 }

  scope :active, -> { where(archived_at: nil) }

  before_validation :fill_legacy_columns, unless: -> { criteria.nil? }

  validates :target, numericality: { only_integer: true, greater_than: 0, less_than_or_equal_to: TOTAL_LIMIT }, if: -> { criteria.nil? || conditions.effort? }
  validates :threshold, numericality: { only_integer: true, greater_than: 0, less_than_or_equal_to: 1000 }, if: :daily?
  validates :reward, presence: true, length: { maximum: 200 }
  validates :ends_on, presence: true, if: :once?
  validate :ends_after_it_starts
  validate :days_fit_the_period
  validate :criteria_make_sense, unless: -> { criteria.nil? }
  validates :celebration, inclusion: { in: CELEBRATIONS }, allow_nil: true
  validate :assignment_is_the_childs

  def archived? = archived_at.present?

  def conditions
    return conditions_from_criteria unless criteria.nil?

    if daily?
      Conditions.new(days: { metric => threshold, "count" => target }, total: nil, accuracy: nil)
    else
      Conditions.new(days: nil, total: { metric => target }, accuracy: nil)
    end
  end

  # The celebration to play: the one chosen, or the one for the child's age.
  def celebration_theme
    celebration.presence || self.class.celebration_for(child)
  end

  def self.celebration_for(child)
    grade = child&.estimated_grade
    return "stars" unless grade.is_a?(Integer)

    if grade <= 3 then "stars"
    elsif grade <= 7 then "trophy"
    else "level"
    end
  end

  def archive!
    update!(archived_at: Time.current)
  end

  private

  def conditions_from_criteria
    days = criteria["days"].presence&.slice(*DAY_BARS, "count")&.transform_values(&:to_i)
    total = criteria["total"].presence&.slice(*DAY_BARS)&.transform_values(&:to_i)&.first(1)&.to_h
    accuracy = criteria["accuracy"].presence&.to_i

    Conditions.new(days: days.presence, total: total.presence, accuracy: accuracy)
  end

  # The older release reads metric/mode/threshold/target: give it the main
  # condition, so a goal set here still reads as a sensible goal there.
  def fill_legacy_columns
    found = conditions
    if (bars = found.day_bars).any?
      metric_name, bar = bars.first
      assign_attributes(mode: :daily, metric: metric_name, threshold: bar, target: found.days["count"])
    elsif found.total
      metric_name, amount = found.total.first
      assign_attributes(mode: :total, metric: metric_name, threshold: nil, target: amount)
    end
  end

  def criteria_make_sense
    found = conditions
    return errors.add(:criteria, :no_effort) unless found.effort?

    if found.days
      errors.add(:criteria, :no_effort) if found.day_bars.empty?
      errors.add(:criteria, :bar_out_of_range, limit: BAR_LIMIT) unless found.day_bars.values.all? { |bar| bar.between?(1, BAR_LIMIT) }
      errors.add(:criteria, :days_out_of_range) unless found.days["count"].to_i.positive?
    end
    if found.total && !found.total.values.first.between?(1, TOTAL_LIMIT)
      errors.add(:criteria, :total_out_of_range, limit: TOTAL_LIMIT)
    end
    errors.add(:criteria, :accuracy_out_of_range) if found.accuracy && !found.accuracy.between?(10, 100)
  end

  def assignment_is_the_childs
    return if parent_assignment.nil? || parent_assignment.child_id == child_id

    errors.add(:parent_assignment, :invalid)
  end

  def ends_after_it_starts
    return if ends_on.nil? || starts_on.nil? || ends_on >= starts_on

    errors.add(:ends_on, :before_start)
  end

  # „20 дни в седмицата" is not a goal, it is a typo. Checked here rather than
  # left to produce a target nobody can ever reach.
  def days_fit_the_period
    return unless daily? && target.present?

    limit = Goals.period_length(self)
    errors.add(:target, :too_many_days, count: limit) if limit && target > limit
  end
end
