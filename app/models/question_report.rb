# A student saying "something is wrong with this question" — not with their
# answer. Deliberately touches no measurement: a report grades nothing, moves no
# Elo, XP or streak, and does not stand in for an answer, so the child can still
# answer the question or shrug it off afterwards. The fix is always a human
# editing the question.
#
# It works like a ticket. Filed, it is `open`; once the team writes back it is
# `in_progress`, and stays so while the sides talk in its thread
# (QuestionReportMessage); it ends `resolved` or `dismissed`, closed either by
# the team or by the student confirming the fix worked. A student who says it
# did not — or writes on a closed report — reopens it. A parent of the student
# can follow the thread and write in it too (family_comment!). The student can archive
# a report to put it out of sight; the next word from the team brings it back.
#
# A suggested problem is the same kind of ticket (`kind: :suggestion`), filed by
# the suggester on the question their suggestion created: the team asks about
# it in the thread, the author answers there or by changing the problem (an
# `edited` entry, „версия 2"), and accepting it publishes the question and
# closes the ticket resolved, returning it parks the question and closes it
# dismissed. It has no reason — none of the seven is true of it.
class QuestionReport < ApplicationRecord
  belongs_to :question
  belongs_to :user
  belongs_to :resolver, class_name: "User", optional: true
  has_many :messages, -> { order(:created_at, :id) }, class_name: "QuestionReportMessage", inverse_of: :question_report

  NOTE_LIMIT = 500
  MESSAGE_LIMIT = 1000

  # The reasons a nine-year-old can tell apart, in the order they come up: the
  # condition doesn't make sense, the answer we accept is wrong, none of the
  # options is right, a typo, the figure, a widget that won't respond.
  enum :reason, { misleading: 0, wrong_answer: 1, missing_answer: 2, typo: 3, image: 4, broken: 5, other: 6 }
  enum :status, { open: 0, resolved: 1, dismissed: 2, in_progress: 3 }, default: :open
  enum :kind, { report: 0, suggestion: 1 }, default: :report

  ACTIVE = %w[open in_progress].freeze

  validates :note, length: { maximum: NOTE_LIMIT }
  validates :reason, presence: true, if: :report?

  scope :newest_first, -> { order(created_at: :desc) }
  scope :active, -> { where(status: ACTIVE) }
  scope :closed, -> { where.not(status: ACTIVE) }
  scope :archived, -> { where.not(archived_at: nil) }
  scope :unarchived, -> { where(archived_at: nil) }

  # Somebody else — the team, or a parent — said something the student has not
  # read yet.
  scope :unread, -> {
    where(<<~SQL)
      EXISTS (SELECT 1 FROM question_report_messages m
              WHERE m.question_report_id = question_reports.id
                AND m.side <> 0
                AND m.created_at > COALESCE(question_reports.seen_at, '-infinity'))
    SQL
  }

  # Waiting on the team: nobody has answered yet, or the student or their
  # parent was the last to write.
  scope :awaiting_team, -> {
    where(status: :open).or(where(status: :in_progress).where(<<~SQL))
      (SELECT m.side FROM question_report_messages m
       WHERE m.question_report_id = question_reports.id
       ORDER BY m.created_at DESC, m.id DESC LIMIT 1) <> 1
    SQL
  }

  # In conversation: the team wrote last and the other side has not answered
  # yet. With awaiting_team and closed it splits every ticket three ways.
  scope :awaiting_reply, -> {
    where(status: :in_progress).where(<<~SQL)
      (SELECT m.side FROM question_report_messages m
       WHERE m.question_report_id = question_reports.id
       ORDER BY m.created_at DESC, m.id DESC LIMIT 1) = 1
    SQL
  }

  # The inbox's number, both kinds together: what the admin nav and the
  # dashboard show.
  def self.waiting_count
    awaiting_team.count
  end

  # The same, split: { "report" => 4, "suggestion" => 7 }, every kind present.
  def self.waiting_counts_by_kind
    kinds.keys.index_with(0).merge(awaiting_team.group(:kind).count)
  end

  # Reporting twice is not two complaints. Re-reporting rewrites the student's
  # own report — reason, note, and the version of the question it is about —
  # and reopens it if it was closed, so a question that broke again after an
  # admin closed it comes back to the queue instead of disappearing.
  #
  # A new report, or one reopened this way, is emailed to the student's
  # parents — the child's report is something the family can follow and add
  # to. Rewriting a report still in play is not news, and sends nothing.
  # `device` is DeviceReport.capture's hash: what the reporter was using.
  def self.file!(question:, user:, reason:, note: nil, device: nil)
    note = note.to_s.strip.presence&.truncate(NOTE_LIMIT)
    report = find_or_initialize_by(question: question, user: user)
    # The suggester reporting their own problem (from a duel, say) already
    # has a conversation about it: what they say goes there, and version 1
    # stays the one the snapshot holds.
    if report.suggestion?
      report.student_respond!(kind: :comment, body: [ I18n.t("reports.reasons.#{reason}"), note ].compact.join(" — "))
      return report
    end
    news = report.new_record? || report.closed?

    transaction do
      reopening = report.persisted? && report.closed?
      report.update!(reason: reason, note: note, snapshot: snapshot_of(question), archived_at: nil, device: device || report.device,
                     **(reopening ? { status: :open, resolved_at: nil, resolver: nil } : {}))
      report.messages.create!(author: user, side: :reporter, kind: :reopened, body: note) if reopening
    end
    report.email_parents_about_filing if news
    report
  end

  # A suggestion becomes a ticket the moment it is made, so the conversation
  # about it has somewhere to happen. The note is what the suggester wanted
  # the team to know; the snapshot is version 1, which is what an edit by
  # either side is later shown against. Nobody is emailed: the suggester just
  # pressed the button, and a parent hears when the team writes.
  def self.file_suggestion!(question:, user:, note: nil)
    create!(question: question, user: user, kind: :suggestion, reason: nil,
            note: note.to_s.strip.presence&.truncate(NOTE_LIMIT), snapshot: snapshot_of(question))
  end

  # What the student was looking at when they reported: everything an admin's
  # fix could change and a child could notice.
  def self.snapshot_of(question)
    {
      "body" => question.body,
      "options" => (question.possible_answers.map(&:value) if question.multiple_choice?),
      "answer" => Grading.correct_answer_display(question).to_s,
      "explanation" => question.explanation.to_s
    }.compact
  end

  def self.clean(text)
    text.to_s.strip.presence&.truncate(MESSAGE_LIMIT)
  end

  def closed?
    !status.in?(ACTIVE)
  end

  def awaiting_team?
    open? || (in_progress? && !messages.last&.from_team?)
  end

  # A suggestion is decided while its question still waits in review; once
  # published or parked, the ticket's status choices are the report's.
  def decidable?
    suggestion? && question.in_review? && !closed?
  end

  # Which version of a suggested problem this is: one, plus every time its
  # author changed it.
  def version
    1 + messages.count(&:kind_edited?)
  end

  def team_has_written?
    messages.any?(&:from_team?)
  end

  def unread?
    messages.any? { |message| !message.from_reporter? && (seen_at.nil? || message.created_at > seen_at) }
  end

  # --- The team's side --------------------------------------------------------

  # A word to the student. Starts or continues the discussion; on a closed
  # report it stays closed — the team reopening it would be a different act.
  # `files` are uploads or blobs (the same blobs go to every report a reply is
  # applied to). Returns the message.
  def team_reply!(by:, body:, corrected_question: nil, files: [])
    transaction do
      message = messages.create!(author: by, kind: :comment, body: self.class.clean(body), corrected_question: corrected_question,
                                 files: Array(files).compact_blank)
      update!(status: open? ? :in_progress : status, archived_at: nil)
      message
    end
  end

  def team_close!(status, by:, body: nil, corrected_question: nil)
    transaction do
      messages.create!(author: by, kind: status, body: self.class.clean(body), corrected_question: corrected_question)
      update!(status: status, resolved_at: Time.current, resolver: by, archived_at: nil)
    end
  end

  # The status dropdown on the ticket. In progress starts the work on a new
  # report or reopens a closed one; resolved and dismissed close it. The rules
  # on what has to come with each (a corrected version, an explanation) are the
  # controller's, because they are about what the student is owed, not about
  # what the row can hold.
  def team_set_status!(new_status, by:, body: nil, corrected_question: nil)
    case new_status.to_s
    when "resolved", "dismissed"
      team_close!(new_status.to_sym, by: by, body: body, corrected_question: corrected_question)
    when "in_progress"
      transaction do
        if closed?
          messages.create!(author: by, kind: :reopened, body: self.class.clean(body), corrected_question: corrected_question)
          update!(status: :in_progress, resolved_at: nil, resolver: nil, archived_at: nil)
        elsif open?
          messages.create!(author: by, kind: :started, body: self.class.clean(body), corrected_question: corrected_question)
          update!(status: :in_progress, archived_at: nil)
        elsif self.class.clean(body) || corrected_question
          team_reply!(by: by, body: body, corrected_question: corrected_question)
        end
      end
    else
      raise ArgumentError, "unknown status #{new_status.inspect}"
    end
  end

  # Accepting a suggestion: the question goes live, carrying its „Предложи я"
  # credit, and the ticket closes as resolved with the team's word to the
  # author. The topic and the difficulty can be set on the way (review mode
  # edits them inline), since the difficulty is the suggester's rating — a
  # guess.
  def accept!(by:, body: nil, elo: nil, topic: nil)
    transaction do
      question.topics = [ topic ] if topic
      question.update!(status: :published, **(elo ? { elo: elo } : {}))
      team_close!(:resolved, by: by, body: body)
    end
  end

  # Returning one parks the question where a rejection always has, out of
  # every pool, and closes the ticket as dismissed with the note the author
  # reads (the controller insists on it).
  def decline!(by:, body:)
    transaction do
      question.update!(status: :private_library)
      team_close!(:dismissed, by: by, body: body)
    end
  end

  # Out of circulation while it is fixed: not closed, because the student is
  # still owed the answer to whether the fix worked.
  def team_withdraw!(by:, body: nil, corrected_question: nil)
    transaction do
      messages.create!(author: by, kind: :withdrawn, body: self.class.clean(body), corrected_question: corrected_question)
      update!(status: :in_progress, archived_at: nil)
    end
  end

  # --- The student's side -----------------------------------------------------

  # What the student can say now: a comment always (on a closed report it
  # reopens it), and a verdict on the fix once the team has answered.
  def student_kinds
    return %w[comment] if suggestion?

    if closed?
      %w[comment] + (resolved? && team_has_written? ? %w[not_fixed] : [])
    elsif in_progress?
      %w[comment confirmed not_fixed]
    else
      %w[comment]
    end
  end

  # Returns false for a move this report does not allow (see student_kinds), or
  # a comment with nothing in it.
  def student_respond!(kind:, body:)
    kind = kind.to_s
    body = self.class.clean(body)
    return false unless kind.in?(student_kinds)
    return false if kind == "comment" && body.nil?

    transaction do
      case kind
      when "confirmed"
        messages.create!(author: user, side: :reporter, kind: :confirmed, body: body)
        update!(status: :resolved, resolved_at: Time.current, resolver: user)
      when "not_fixed"
        messages.create!(author: user, side: :reporter, kind: :not_fixed, body: body)
        update!(status: :in_progress, resolved_at: nil, resolver: nil, archived_at: nil)
      else
        if closed?
          messages.create!(author: user, side: :reporter, kind: :reopened, body: body)
          update!(status: :in_progress, resolved_at: nil, resolver: nil, archived_at: nil)
        else
          messages.create!(author: user, side: :reporter, kind: :comment, body: body)
        end
      end
      update!(seen_at: Time.current)
    end
    true
  end

  # The author changed their suggested problem (SuggestionsController#update):
  # an entry in the thread, „промени задачата · версия 2", which also puts the
  # ticket back in front of the team, since the author now has the last word.
  def author_edited!
    messages.create!(author: user, side: :reporter, kind: :edited)
  end

  # --- A parent's side --------------------------------------------------------

  # A parent of the student writing in the thread: more detail, a question, or
  # „it is still wrong" on a closed report, which reopens it the way the
  # student's own message would. False for an empty message.
  def family_comment!(by:, body:)
    body = self.class.clean(body)
    return false if body.nil?

    transaction do
      if closed?
        messages.create!(author: by, side: :family, kind: :reopened, body: body)
        update!(status: :in_progress, resolved_at: nil, resolver: nil, archived_at: nil)
      else
        messages.create!(author: by, side: :family, kind: :comment, body: body)
      end
    end
    true
  end

  # --- Email -------------------------------------------------------------------

  # Who hears about this report by email: the student who filed it and every
  # parent linked to them, wherever there is a confirmed address that has not
  # switched these emails off. A managed child has no address, so for them it
  # is the parents alone.
  def people_to_email
    ([ user ] + user.parents.to_a).select do |person|
      person.email.present? && person.verified_at.present? && person.report_activity? &&
        EmailPreferences.for(person).any? { |kind| kind.key == :report_activity }
    end
  end

  def email_parents_about_filing
    return unless Mailing.enabled? && report?

    people_to_email.excluding(user).each { |parent| UserMailer.report_filed(self, parent).deliver_later }
  end

  def mark_seen!
    update_column(:seen_at, Time.current)
  end

  def archive!
    update!(archived_at: Time.current)
  end

  def unarchive!
    update!(archived_at: nil)
  end

  # What the reporter answered to this question, the last time — in practice
  # or in a duel — so the team reads a „wrong answer" report against the
  # answer itself instead of going to the child's page to find it. Nil when
  # they never answered it (a suggestion, or a report from the preview).
  ReporterAnswer = Struct.new(:value, :verdict, :at, :source, keyword_init: true)

  def reporter_answer
    practice = UserAnswer.joins(:assignment_question)
                         .where(user_id: user_id, assignment_questions: { question_id: question_id })
                         .order(created_at: :desc).first
    duel = ChallengeAnswer.joins(:challenge_participant, :challenge_question)
                          .where(challenge_participants: { user_id: user_id }, challenge_questions: { question_id: question_id })
                          .order(created_at: :desc).first
    latest = [ practice, duel ].compact.max_by(&:created_at)
    return nil if latest.nil?

    verdict =
      if latest.is_a?(UserAnswer)
        latest.skipped? ? :skipped : (latest.pending_review? ? :pending : (latest.correct? ? :correct : :wrong))
      else
        latest.correct? ? :correct : :wrong
      end
    ReporterAnswer.new(value: latest.value, verdict: verdict, at: latest.created_at, source: latest.is_a?(UserAnswer) ? :practice : :duel)
  end

  # The version of the question the student should look at now: the latest
  # corrected question the team pointed to, or the reported one itself (fixed
  # in place, if it was fixed at all).
  def current_question
    messages.reverse.find(&:corrected_question_id)&.corrected_question || question
  end

  # Whether a team message carries the corrected version — the thread then
  # draws it there, in the message, and not again above the conversation.
  def correction_in_thread?
    messages.any?(&:corrected_question_id)
  end

  def replaced?
    current_question.id != question_id
  end

  # Whether the thread shows the corrected question: something was done about
  # it — the team pointed to a corrected version, the question changed since
  # the report, or the team closed it as fixed (a fix the snapshot cannot
  # see, such as a hint, or a report filed before snapshots were kept).
  def fixed?
    replaced? || changes_since_report.present? || resolved?
  end

  # Which parts of the current version (current_question) differ from the
  # reported one — what the thread shows side by side. Empty when nothing changed, nil when the report
  # predates snapshots and there is nothing to compare against.
  def changes_since_report
    return if snapshot.blank?

    now = self.class.snapshot_of(current_question)
    snapshot.keys.select { |key| snapshot[key] != now[key] }
  end
end
