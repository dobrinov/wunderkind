# One entry in a report's thread: something somebody wrote, or a change of
# state with an optional word attached — the team closing it, the student
# saying the fix worked or did not — and, from the team, optionally the
# corrected version of the question when that is a different question. Kept in
# one list so the history reads top to bottom the way it happened.
#
# Three sides talk in it: the student who reported the question, their family
# (a parent linked to that student), and the team. `author` is nil only for an
# account since deleted; the side still says who was speaking.
class QuestionReportMessage < ApplicationRecord
  belongs_to :question_report, touch: true
  belongs_to :author, class_name: "User", optional: true
  # The fixed version, when the fix is another question rather than an edit of
  # this one (QuestionReport#current_question).
  belongs_to :corrected_question, class_name: "Question", optional: true

  # What the team can show instead of describing it: a GIF or a short screen
  # recording of the problem working, a picture. Drawn inside the message on
  # every side of the thread.
  has_many_attached :files

  FILE_TYPES = %w[image/png image/jpeg image/gif image/webp video/mp4 video/webm video/quicktime].freeze
  FILE_LIMIT = 4
  FILE_SIZE = 20.megabytes

  # resolved and dismissed share their numbers with the report statuses, which
  # the migration that introduced threads relies on.
  enum :kind, {
    comment: 0, resolved: 1, dismissed: 2, reopened: 3, withdrawn: 4, confirmed: 5, not_fixed: 6, started: 7, edited: 8
  }, prefix: true
  enum :side, { reporter: 0, team: 1, family: 2 }, prefix: :from, default: :team

  validates :body, length: { maximum: QuestionReport::MESSAGE_LIMIT }
  validates :body, presence: true, if: -> { kind_comment? && corrected_question_id.nil? && !files.attached? }
  validate :acceptable_files

  after_create_commit :email_the_family, if: :from_team?

  # Who hears about this by email: the student who reported the question and
  # their parents (QuestionReport#people_to_email).
  def email_recipients
    question_report.people_to_email
  end

  private

  def acceptable_files
    return unless files.attached?

    errors.add(:files, :too_many, count: FILE_LIMIT) if files.size > FILE_LIMIT
    files.each do |file|
      errors.add(:files, :file_type, name: file.filename.to_s) unless FILE_TYPES.include?(file.content_type)
      errors.add(:files, :file_size, name: file.filename.to_s) if file.byte_size > FILE_SIZE
    end
  end

  def email_the_family
    return unless Mailing.enabled?

    email_recipients.each { |recipient| UserMailer.report_activity(self, recipient).deliver_later }
  end
end
