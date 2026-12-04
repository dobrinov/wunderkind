# One payment of steps (Steps) and the energy it spent — the Sprint's ledger,
# as xp_events is the levels'. Append-only: the board, a day's energy and what
# a session paid are all sums over it.
class StepEvent < ApplicationRecord
  belongs_to :user
  belongs_to :source, polymorphic: true, optional: true

  validates :amount, :reason, presence: true

  scope :charged, -> { where("energy > 0") }
end
