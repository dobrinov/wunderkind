class AssignmentQuestion < ApplicationRecord
  belongs_to :assignment
  belongs_to :question
  has_one :user_answer, dependent: :destroy

  # Stamps the moment the problem is first shown. Only an unstamped problem,
  # so reloading the page buys no time back (Steps' speed bonus).
  def serve!
    update_column(:served_at, Time.current) if served_at.nil?
  end

  # How long ago the server first showed the problem, in ms; nil if it never
  # did (an answer posted by hand).
  def served_ms = served_at && ((Time.current - served_at) * 1000).round
end
