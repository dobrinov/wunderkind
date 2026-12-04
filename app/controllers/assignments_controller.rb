class AssignmentsController < AuthenticatedController
  def index
    StaleSessions.close!(current_user) unless impersonating?
    @assignments = Assignment.where(user: current_user).order(created_at: :desc)
    # The in-app links always carry a date, but the bare route and hand-typed
    # URLs reach here too — a missing or garbled date means today, not a 500.
    @date = begin
      Date.iso8601(params[:date].to_s)
    rescue Date::Error
      Time.zone.today
    end
    @assignments = @assignments.where(created_at: @date.all_day)
  end

  def create
    assignment = SessionComposer.execute(user: current_user, question_count: 10)
    track :session_started, kind: assignment.kind
    redirect_to question_path(assignment.next_assignment_question)
  rescue Dispatcher::NotEnoughQuestions
    redirect_to home_path, alert: t("assignments.not_enough_questions")
  end

  def create_daily
    resumed = DailyPractice.unfinished_today(current_user)
    assignment = resumed || DailyPractice.compose(current_user)
    track :session_started, kind: assignment.kind unless resumed
    redirect_to question_path(assignment.next_assignment_question)
  rescue Dispatcher::NotEnoughQuestions
    redirect_to home_path, alert: t("assignments.not_enough_questions")
  end

  def summary
    @assignment = current_user.assignments.find params[:id]

    # A placement ends on a screen of its own, which names where the child
    # starts; this one would only give them a score for a search.
    return redirect_to placement_path(@assignment) if @assignment.placement?
    MockExam.finish!(@assignment) if @assignment.mock? && MockExam.over?(@assignment)
    return redirect_to question_path(@assignment.next_assignment_question) unless @assignment.completed_at?

    @mock = MockExam.result(@assignment) if @assignment.mock?
    # Coins not yet shown, once: stamped seen here, but not while an admin is
    # looking through the child's eyes.
    @new_coins = Coins.unseen(current_user).to_a
    Coins.mark_seen!(@new_coins) unless impersonating?

    @xp_earned = @assignment.xp_earned
    @steps_earned = Steps.for_assignment(@assignment)
    # Energy is about today, so a summary reopened another day leaves it out.
    @energy_left = Steps.energy_left(current_user) if sprint_energy? && @assignment.completed_at.in_time_zone.to_date == Time.zone.today
    @level_before, @level_after = levels_crossed(@assignment)
    @mistakes_count = MistakePractice.available_count(current_user, from: @assignment)
    # The weekly board, in one line: where these points put the student, and —
    # for one not on it — the place they would already have (Leaderboards).
    board_points = Leaderboards.steps? ? @steps_earned : @xp_earned
    if board_points.positive? && current_user.student? && visibility.presented?(:leaderboards)
      standings = Leaderboards.standings
      @board_rank = current_user.on_leaderboard? ? standings.find { |entry| entry.user.id == current_user.id }&.rank : Leaderboards.would_be_rank(current_user, standings)
      @board_size = standings.size + (current_user.on_leaderboard? ? 0 : 1)
    end
    render layout: "modal"
  end

  def show
    @assignment = current_user.assignments.find params[:id]

    render layout: "modal"
  end

  private

  # The level before and after this session's XP, when it crossed one — read
  # off the ledger, so a summary reopened later still says it. Nil otherwise.
  def levels_crossed(assignment)
    return unless @xp_earned.positive?

    last = assignment.xp_events.maximum(:id)
    return unless last

    after_total = current_user.xp_events.where(id: ..last).sum(:amount)
    before = Levels.level_for(after_total - @xp_earned)
    after = Levels.level_for(after_total)
    [ before, after ] if after > before
  end
end
