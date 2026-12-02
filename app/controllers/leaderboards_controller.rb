# The weekly board — „Класация на седмицата“, the duel's third tab — drawn as
# a race (Leaderboards::Race): the first five, then the runner directly ahead
# of the student and the student, a call to catch that runner, and the gold
# medals counting towards a cup. Everybody on it chose to be
# (LeaderboardJoinsController); a student who has not is shown the race with
# a lane for them and asked in, rather than sent away for a nickname.
#
# Only players with points this week are ranked, among themselves: a list of
# strangers on „0" says nothing, and your own „7. — 0" reads as being singled
# out.
class LeaderboardsController < AuthenticatedController
  TOP_LIMIT = 50

  def show
    LeaderboardAwards.settle!
    @standings = Leaderboards.standings
    @race = Leaderboards::Race.new(@standings, viewer: current_user)
    @list = params[:all].present? ? @standings.first(TOP_LIMIT) : nil
    return unless current_user.student?

    if current_user.on_leaderboard?
      @change = Leaderboards.note_change!(current_user, @standings, stamp: !impersonating?)
      @answers_needed = Leaderboards.answers_for(current_user, @race.gap + 1) if @race.gap
      @loose_golds = LeaderboardAwards.loose_golds(current_user)
    else
      @would_be = Leaderboards.would_be_rank(current_user, @standings)
    end

    # The leagues the student is in, as sections under the week's board.
    @leagues = current_user.leagues.includes(:memberships).order(:name).to_a
    @league_standings = @leagues.to_h { |league| [ league.id, Leagues.standings(league) ] }
    @places = @league_standings.transform_values { |standings| standings.find { |s| s.user == current_user } }
  end
end
