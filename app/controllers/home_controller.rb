class HomeController < AuthenticatedController
  layout "application"

  # A student's page. A parent or an admin who typed /home, or followed an old
  # bookmark, got a practice hero and a streak of their own — send them to
  # the page that is theirs instead.
  before_action -> { redirect_to home_path_for(current_user) unless current_user.student? }

  def show
    # Paying out on read rather than on answer: a session ends on the summary
    # screen and then lands here, which is a better place to be told you have
    # earned something than the feedback card of whichever problem happened to
    # tip the total. Idempotent — see Goals.
    Goals.refresh!(current_user)
    # Not while an admin is looking: the session is somebody else's to leave.
    StaleSessions.close!(current_user) unless impersonating?
    @standings = Goals.standings(current_user)
    @rewards = GoalAward.joins(:goal).where(goals: { child_id: current_user.id }).includes(goal: :parent).unused.recent_first.to_a
    load_celebration
    load_focus
    # What a parent asked for today. The first one due, open and not yet done
    # *is* today's session: it takes the hero's place and the daily session
    # waits until it is done. It used to be a card under the daily hero, and a
    # child did the daily session and walked past what the parent had asked.
    @parent_assignments_today = ParentAssignments.today(current_user)
    @hero_assignment = @parent_assignments_today.find { |entry| entry.open && !entry.done? }

    # Offered to anyone who has not been placed — accounts that predate the
    # session, and children who closed it on the way in.
    @needs_placement = Placement.due?(current_user)

    # The tour waits until placement is done — it points at a page the child
    # is about to use, not one they are about to leave for eight problems —
    # and the „Ново за теб" sheets wait until the tour is.
    @show_tour = current_user.toured_at.nil? && !@needs_placement

    @history = PracticeHistory.new(current_user)
    @review_count = AnswerLog.wrong(current_user).count
    @practisable_count = MistakePractice.available_count(current_user)
    # The newest friend's invitation, if one is waiting — the duel card names
    # them. A plain read: ChallengeMatchmaker.invites_for sweeps, and the
    # duel page is where that belongs.
    @invite_host = Challenge.open_invites.where(invited_user_id: current_user.id).
      order(created_at: :desc).first&.participants&.first&.user

    # Reports the team has written on since this child last looked — a reply,
    # a fix to confirm, a closing word — until they open the thread.
    @report_replies = current_user.question_reports.unread.
      includes(:question, messages: :author).order(updated_at: :desc).to_a

    # The nearest competition the student said they will enter, counting
    # down. The calendar of everything else lives under „Упражнения".
    @next_competition = CompetitionEntry.upcoming_for(current_user).first
    @unfinished = UnfinishedSessions.for(current_user)
    @daily_unfinished = DailyPractice.unfinished_today(current_user)

    # Coins for what happened away from a session — a report fixed, a problem
    # accepted or solved by others, a parent's promise kept — are minted here,
    # and any coin not yet shown is shown once (stamped by the child only).
    Coins.refresh!(current_user)
    @new_coins = Coins.unseen(current_user).to_a
    Coins.mark_seen!(@new_coins) unless impersonating?

    load_leaderboard
    @introduction = pending_introduction

    today = current_user.user_answers.attempted.where(created_at: Time.zone.today.all_day)
    @minutes_progress = minutes_progress(today)
    # „Готово за днес" when today is actually done — the minutes reached, or a
    # daily session seen through — not after any one answer. It used to say so
    # after the eight placement problems, or two problems of thirty, and a
    # reluctant child read it as leave to stop.
    # A parent's assignment seen through counts as today's session too.
    @practised_today = @minutes_progress >= 100 ||
      current_user.assignments.where(kind: %i[daily parent]).finished.where(completed_at: Time.zone.today.all_day).exists?
  end

  private

  # A goal won since the child last looked is celebrated once, full screen,
  # in the goal's theme. Several at once play the newest; all are stamped.
  # Not while an admin is looking: the moment is the child's.
  def load_celebration
    waiting = GoalAward.joins(:goal).where(goals: { child_id: current_user.id }).uncelebrated.
      includes(goal: [ :parent, :child, :parent_assignment ]).recent_first.to_a
    return if waiting.empty?

    @celebration = waiting.first
    @celebration_result = Goals.result_for(@celebration)
    waiting.each(&:celebrate!) unless impersonating?
  end

  # The weekly board on „Днес“: a medal or cup won last week, celebrated once
  # (after a goal's celebration, never on top of it); places gained or lost
  # since the board was last seen; or, for a student not on it, the
  # invitation in (Leaderboards.invitation).
  def load_leaderboard
    LeaderboardAwards.settle!
    unless @celebration
      headline, waiting = LeaderboardAwards.to_celebrate(current_user)
      if headline
        @award_celebration = headline
        @award_golds = LeaderboardAwards.loose_golds(current_user)
        waiting.each(&:celebrate!) unless impersonating?
      end
    end

    if current_user.on_leaderboard?
      @board_standings = Leaderboards.standings
      @board_change = Leaderboards.note_change!(current_user, @board_standings, stamp: !impersonating?)
    else
      @board_invitation = Leaderboards.invitation(current_user, visibility: visibility)
      if @board_invitation&.first == :race
        @board_would_be = Leaderboards.would_be_rank(current_user, @board_invitation.last)
      end
    end
  end

  # One „Ново за теб" sheet at a time, and only when nothing else is asking
  # for the child: not with the tour, not on the visit that just answered
  # another sheet (answering one used to open the next straight away — three
  # in a row), not beside a coin being shown, and not while today's session is
  # half done, when the one thing to do is finish it.
  def pending_introduction
    return if @show_tour || flash[:introduction_answered] || @new_coins.present? || @daily_unfinished || @award_celebration

    visibility.pending_introduction
  end

  # What a parent asked this child to practise (PracticeFocus): the focus in
  # play, or — once — the one just finished, so reaching the target is
  # celebrated where the child lands after the session that reached it. The
  # celebration is stamped as seen on the way out, except while an admin is
  # looking: it is the child's to see. A finished focus whose reward is still
  # owed stays on the card after that, the way an earned goal reward does.
  def load_focus
    @focus = PracticeFocuses.refresh!(current_user)
    finished = current_user.practice_focuses.current.completed.includes(:topics, :parent).order(completed_at: :desc).first
    return if @focus || finished.nil?

    if finished.celebrated_at.nil?
      @celebrate = true
      finished.update_column(:celebrated_at, Time.current) unless impersonating?
    end
    @finished_focus = finished if @celebrate || finished.reward_owed?
  end

  # How far into today's minutes goal the student is, from the time they have
  # actually spent answering rather than from a question count — the goal is set
  # in minutes, so the bar has to be measured in minutes too.
  def minutes_progress(answers)
    target = (current_user.daily_minutes_target.presence || DailyPractice::DEFAULT_MINUTES) * 60_000.0
    spent = answers.where.not(duration_ms: nil).sum(:duration_ms)

    ((spent / target) * 100).clamp(0, 100).round
  end
end
