module Parents
  # „Не сега“ on Monday's Sprint card on „Семейство“ (parents/children/
  # _sprint_pitch). It keeps the card away for the rest of the day; the next
  # Monday is a new race and it asks again (Leaderboards::PARENT_PITCH_PAUSE).
  # A parent has no use for the student's own invitation column, so it holds
  # the parent's answer.
  class SprintPitchesController < BaseController
    # Saying „not now“ touches nobody else's child.
    skip_before_action :require_verified_email

    def later
      current_user.update_column(:leaderboard_invite_dismissed_at, Time.current) unless impersonating?
      redirect_to parents_children_path
    end
  end
end
