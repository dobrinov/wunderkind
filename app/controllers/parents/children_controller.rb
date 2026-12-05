module Parents
  class ChildrenController < BaseController
    # Linking by code is a guess a script could repeat, and a hit makes the
    # guesser a parent of somebody's child with no consent step — limited like
    # the family code's redeem.
    rate_limit to: Rails.env.local? ? 1000 : 10, within: 1.minute, only: :create

    # The family page is two tabs: „Деца", a card per child and nothing else
    # (everything else happens on the child's page), and „Родители", the
    # grown-ups, invitations and the family code. They used to be one page
    # with today's summary, full cards with goals and focus, and the parents'
    # card under them, and a parent on a phone got lost in it.
    FAMILY_TABS = %w[children parents].freeze

    def index
      @family_tab = FAMILY_TABS.include?(params[:tab]) ? params[:tab] : FAMILY_TABS.first
      @overviews = current_user.children.order(:name).map { |child| ChildOverview.new(child) }
      load_family if @overviews.any?
      load_shell
      # Monday's Sprint card: the children not racing yet (Leaderboards).
      @sprint_children = Leaderboards.pitch_children_for(current_user) if @family_tab == "children"
    end

    # A child's page is what a parent comes to do: give problems for today, an
    # assignment with every setting, a goal with a reward, or look at the
    # statistics. „home" (the default) is today, those four actions and what
    # is running; „stats" is ChildInsights with the detailed charts under it;
    # „settings" is behind the gear. „practice" (every assignment and the
    # topic focus) and „goals" (every goal and the rewards given) are reached
    # from what is running, not from a strip of tabs: the five-tab page was too
    # much on a phone, and it never said what a task was against a goal.
    TABS = %w[home stats settings].freeze
    HIDDEN_TABS = %w[practice goals].freeze
    # Links from before the redesign still land.
    LEGACY_TABS = { "overview" => "home", "progress" => "stats" }.freeze
    # „Сигнали" — the questions the child reported, and the conversation with
    # the team about each — is a section only once there is one.
    REPORTS_TAB = "reports"

    def show
      @child = current_user.children.find(params[:id])
      Goals.refresh!(@child)
      PracticeFocuses.refresh!(@child)

      @tabs = TABS + (@child.question_reports.exists? ? [ REPORTS_TAB ] : [])
      load_shell
      # Two parents promising things to one child need to see whose promise
      # each is, so neither gives a reward twice; one parent does not.
      @co_parented = @child.parents.count > 1
      requested = LEGACY_TABS.fetch(params[:tab].to_s, params[:tab])
      @tab = (@tabs + HIDDEN_TABS).include?(requested) ? requested : TABS.first
      @band = RatingBand.new(@child.elo)
      @standings = Goals.standings(@child)
      @awards = GoalAward.joins(:goal).where(goals: { child_id: @child.id }).includes(goal: :parent).recent_first
      @focus = PracticeFocuses.current(@child)
      @owed_focuses = @child.practice_focuses.completed.where(reward_given_at: nil).where.not(reward: nil).includes(:parent, :topics).order(completed_at: :desc)
      @tab_counts = {}

      case @tab
      when "home"
        @overview = ChildOverview.new(@child)
        @running_assignments = @child.parent_assignments.includes(:parent).order(created_at: :desc).reject(&:finished?)
        @assignments_today = ParentAssignments.today(@child).index_by { |entry| entry.assignment.id }
      when "stats"
        @insights = ChildInsights.new(@child)
        @trend = PerformanceTrend.new(@child)
        @stats = AnswerStats.new(days: AnswerStats.range(params[:days]), user: @child)
      when "practice"
        load_practice_tab
      when REPORTS_TAB
        @reports = @child.question_reports.includes(:question, messages: :author).order(updated_at: :desc)
      end
    end

    # The day behind a click on the child's stats: what they got wrong and what
    # they said they had not been taught.
    def stats_day
      @child = current_user.children.find(params[:id])
      @date = AnswerStats.date(params[:date])
      return redirect_to(parents_child_path(@child)) unless @date

      @answers = AnswerStats.answers(@child, @date)
    end

    def new
    end

    # Two paths in: link an existing student by their link code, or create a
    # fresh child account (the usual route for younger kids).
    def create
      if params[:link_code].present?
        link_existing_child
      else
        create_child_account
      end
    end

    private

    # The side navigation and the phone switcher: every child, whether a
    # parent has steered them (a focus, an assignment or a goal running) or
    # Wunderkind runs them on its own, and how many rewards are owed. Four
    # queries, however many children.
    def load_shell
      children = current_user.children.order(:name).to_a
      ids = children.map(&:id)
      steered = (Goal.active.where(child_id: ids).distinct.pluck(:child_id) +
                 ParentAssignment.active.where(child_id: ids).distinct.pluck(:child_id) +
                 PracticeFocus.active.where(child_id: ids).distinct.pluck(:child_id)).to_set
      @shell_children = children.map { |child| [ child, steered.include?(child.id) ] }
      @shell_owed = GoalAward.joins(:goal).where(goals: { child_id: ids }).unused.count +
                    PracticeFocus.completed.where(child_id: ids, reward_given_at: nil).where.not(reward: nil).count
    end

    # The „Родители" card: every parent sharing a child with this one, which of
    # these children each is linked to (named only when it is not all of them),
    # and the invitations any of them still has out. Three queries, however
    # many parents and children.
    def load_family
      @family_parents = current_user.family_parents.order(:created_at).to_a
      names = @overviews.to_h { |overview| [ overview.child.id, overview.child.name ] }
      @shared_children = ParentLink.where(child_id: names.keys).pluck(:parent_id, :child_id).
        group_by(&:first).transform_values { |pairs| pairs.map { |(_, child_id)| names[child_id] }.sort }
      @invitations = FamilyInvitation.pending.where(inviter_id: @family_parents.map(&:id)).includes(:inviter).order(:created_at).to_a
    end

    def load_practice_tab
      # „Задачи от теб“ (ParentAssignment): the running ones with today's state,
      # and the last few finished, newest first.
      assignments = @child.parent_assignments.includes(:parent).order(created_at: :desc).to_a
      @running_assignments, finished = assignments.partition { |assignment| !assignment.finished? }
      @finished_assignments = finished.first(5)
      @assignments_today = ParentAssignments.today(@child).index_by { |entry| entry.assignment.id }

      active = @focus if @focus&.active?
      @offer = PracticeFocuses.offer(@child, keep: active ? active.topic_ids : [])
      @exams = Competitions.exams.sort_by(&:grade_min)
      @preset = @exams.find { |exam| exam.slug == params[:preset] }
      @preset_topic_ids = PracticeFocuses.exam_preset(@offer, @preset) if @preset
      return unless active

      @focus_progress = PracticeFocuses.progress(active)
      @thin_topics = PracticeFocuses.thin_topics(active)
      @skipped_count = PracticeFocuses.skipped_count(active)
    end

    # Taking hold of an account somebody else made: the one way into the
    # family that waits for a confirmed address (see BaseController).
    def link_existing_child
      child = User.student.find_by(link_code: params[:link_code].to_s.strip.upcase)

      if child && !current_user.verified?
        hold_link(child)
      elsif child.nil?
        @link_code = params[:link_code]
        render_new_again(t("parents.children.invalid_code"))
      elsif current_user.children.include?(child)
        redirect_to parents_children_path, notice: t("parents.children.already_linked", name: child.name)
      else
        current_user.parent_links.create!(child: child)
        track :child_added, how: "linked"
        redirect_to parents_child_path(child, welcome: 1), notice: t("parents.children.linked", name: child.name)
      end
    end

    # An unconfirmed address may not take hold of an account somebody else
    # made, but refusing the code lost the parents who typed one: it is kept
    # and linked the moment the address is confirmed (User#verify!), with a
    # fresh confirmation email sent now, since the sign-up one may be gone.
    def hold_link(child)
      current_user.update!(pending_link_code: child.link_code)
      Mailing.deliver(UserMailer.email_verification(current_user)) if Mailing.enabled?
      redirect_to parents_children_path, notice: t("parents.children.link_held", email: current_user.email)
    end

    # Email and password are optional: without them the child has no login of
    # their own and plays by switching profiles inside this parent's account,
    # which is the usual shape for a child too young for an email.
    def create_child_account
      child = User.create_managed_child!(
        parent: current_user,
        name: params[:name],
        email: params[:email],
        password: params[:password],
        birth_year: params[:birth_year].presence,
        grade_offset: params[:grade_offset].presence || 0
      )

      track :child_added, how: "created"
      # Straight on to step two of a parent's first run — how long and what —
      # rather than back to a list with one card on it.
      preset = enter_signup_competition(child)
      redirect_to preset ? parents_child_path(child, tab: "practice", welcome: 1, preset: preset) : parents_child_path(child, welcome: 1),
                  notice: t("parents.children.created", name: child.name)
    rescue ActiveRecord::RecordInvalid => error
      # The form again with what was typed (bar the password): a redirect
      # emptied it, and parents were filling it in two and three times.
      @name, @email = params[:name], params[:email]
      @birth_year, @grade_offset = params[:birth_year].presence&.to_i, params[:grade_offset].presence&.to_i
      render_new_again(error.record.errors.full_messages.join(", "))
    end

    # A parent who signed up from a competition or exam page
    # (ApplicationController#signup_competition): their first child is entered
    # in it, so the press that brought them here carries through. For an exam
    # the slug comes back as the practice tab's preset, which ticks the exam's
    # topics for the parent to confirm — a competition's child sees its
    # countdown and „Подготви се" on „Днес" instead.
    def enter_signup_competition(child)
      event = signup_competition
      return unless event

      session.delete(:signup_competition)
      child.competition_entries.find_or_create_by!(competition_slug: event.slug, season: event.season)
      event.slug if event.exam?
    end

    def render_new_again(message)
      flash.now[:alert] = message
      render :new, status: :unprocessable_entity
    end
  end
end
