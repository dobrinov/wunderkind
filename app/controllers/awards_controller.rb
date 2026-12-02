# „Награди“ under „Аз“ — every medal and cup a student has won (Award), each
# with what it was for, so a child can recall in a year which week a medal is
# from. One section per game; the weekly board is the only one so far.
class AwardsController < AuthenticatedController
  before_action -> { redirect_to home_path_for(current_user) unless current_user.student? }

  def index
    LeaderboardAwards.settle!
    awards = current_user.awards.where(game: LeaderboardAwards::GAME).newest_first.to_a
    @cups = awards.select(&:cup?)
    medals = awards.select(&:medal?)
    @loose = medals.reject(&:cup_id)
    @in_cups = medals.select(&:cup_id).group_by(&:cup_id)
    @tiers = medals.group_by(&:tier).transform_values(&:size)
    @loose_golds = @loose.count(&:gold?)
  end
end
