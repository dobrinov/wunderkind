# Something a game handed a student — see LeaderboardAwards. Today that is the
# weekly board's medals (`kind: "medal"`, `tier` 1–3 for gold, silver, bronze)
# and the cups ten gold medals make (`kind: "cup"`, `number` counting a
# student's cups). `game` names where it came from, so a later game adds rows
# rather than tables, and the „Награди“ page groups by it.
#
# A medal keeps the numbers that say what it was for — the week, the place,
# how many were on the board, the XP — copied when it was awarded, because the
# board itself is a query over xp_events and a description written from it a
# year later could not be checked. A cup keeps the span of the gold medals it
# was made from, and each of those medals points at it (`cup_id`).
class Award < ApplicationRecord
  GAMES = %w[weekly_leaderboard].freeze
  KINDS = %w[medal cup].freeze

  belongs_to :user
  belongs_to :cup, class_name: "Award", optional: true
  has_many :medals, class_name: "Award", foreign_key: :cup_id, dependent: :nullify, inverse_of: :cup

  validates :game, inclusion: { in: GAMES }
  validates :kind, inclusion: { in: KINDS }
  validates :tier, inclusion: { in: 1..3 }, if: :medal?

  scope :medals, -> { where(kind: "medal") }
  scope :cups, -> { where(kind: "cup") }
  scope :gold, -> { medals.where(tier: 1) }
  scope :uncelebrated, -> { where(celebrated_at: nil) }
  scope :newest_first, -> { order(period_start: :desc, id: :desc) }

  def medal? = kind == "medal"
  def cup? = kind == "cup"
  def gold? = medal? && tier == 1

  def celebrate!
    update_column(:celebrated_at, Time.current) if celebrated_at.nil?
  end
end
