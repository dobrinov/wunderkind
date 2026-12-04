# The weekly board as the track a student sees (leaderboards/_race): the
# first TOP lanes always, and — for a student further down — a gap, the one
# runner directly ahead (the target) and the student. Positions are a share of
# the track: the leader stands on today's line (Leaderboards.elapsed), and
# everybody else is placed by their points against the leader's, so the empty
# track after today is the week still to run.
module Leaderboards
  class Race
    TOP = 5
    # Early on Monday the whole field would sit on the start line; the leader
    # is drawn at least this far in so the runners can be told apart.
    MIN_ELAPSED = 0.12

    Lane = Struct.new(:entry, :me, :target, :leader, keyword_init: true) do
      def rank = entry.rank
      def points = entry.points
      def user = entry.user
    end

    attr_reader :standings, :me, :target, :hidden, :elapsed

    def initialize(standings, viewer:, at: nil)
      @standings = standings
      @me = standings.find { |entry| entry.user.id == viewer.id }
      @elapsed = Leaderboards.elapsed(at)
      @target =
        if @me.nil? then nil
        elsif @me.rank == 1 then standings[1]
        else standings[@me.rank - 2]
        end

      top = standings.first(TOP)
      @tail = []
      if @me && @me.rank > TOP
        @tail = [ @target, @me ].reject { |entry| entry.rank <= TOP }
      end
      @hidden = @tail.any? ? @tail.first.rank - TOP - 1 : 0
      @top = top
    end

    def empty? = standings.empty?

    # The lanes in order, with nil where the hidden middle of the field goes.
    def lanes
      build = ->(entry) { Lane.new(entry: entry, me: entry == me, target: me && me.rank > 1 && entry == target, leader: entry.rank == 1) }
      lanes = @top.map(&build)
      lanes << nil if hidden.positive?
      lanes + @tail.map(&build)
    end

    # How far along the track a points total is, in percent.
    def position(points)
      leader = standings.first&.points.to_i
      return 0.0 if leader.zero?

      (points.to_f / leader * [ elapsed, MIN_ELAPSED ].max * 100).round(2)
    end

    def today = ([ elapsed, MIN_ELAPSED ].max * 100).round(2)

    # Points between the student and the target, either way round.
    def gap = me && target ? (target.points - me.points).abs : nil
  end
end
