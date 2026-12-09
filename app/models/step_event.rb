# One payment of steps (Steps) and the fatigue the answer behind it added —
# the Sprint's ledger, as xp_events is the levels'. Append-only: the board,
# how tired a student is and what a session paid are all read off it. An
# answer is recorded even when it paid nothing (wrong, or exhausted), because
# it still tired the student. The fatigue column is `energy`, its name from
# the days of a daily energy allowance; `fatigue` reads it.
class StepEvent < ApplicationRecord
  belongs_to :user
  belongs_to :source, polymorphic: true, optional: true

  alias_attribute :fatigue, :energy

  validates :amount, :reason, presence: true
end
