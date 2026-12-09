require "rails_helper"
require_relative "../../tools/authoring/lib/pic"

# Every kind of picture the authoring tools can write (Pic::KINDS) is drawn
# here, so a family that uses a new one cannot ship a blank tile.
describe PicturesHelper, type: :helper do
  let(:ctx) do
    Class.new do
      def sample(list, n) = list.first(n)
      def int(range) = range.first
    end.new
  end

  let(:samples) do
    {
      "emoji" => Pic.emoji("🍎", 40, crossed: true, half: "L", line: true),
      "row" => Pic.row("🍎", 5, crossed: 2, spacing: 8),
      "scatter" => Pic.scatter(ctx, [ [ "🐟", 30 ], [ Pic.shape("tri", "#16a34a", px: 40), 40 ] ]),
      "num" => Pic.num("3 < 5", big: true),
      "dice" => Pic.dice(6),
      "domino" => Pic.domino(2, 4, hide: true),
      "frame" => Pic.frame(7),
      "pencil" => Pic.pencil(200, 10, "#5048e5"),
      "tower" => Pic.tower(4, "#e11d48"),
      "balance" => Pic.balance("🧸", "🍎", "R"),
      "shape" => Pic.shape("round", "#9333ea", rot: 30),
      "solid" => Pic.solid("cone"),
      "hand" => Pic.hand(5),
      "glass" => Pic.glass(0.6),
      "grid" => Pic.grid([ 0, 4 ], 3),
      "poly" => Pic.poly([ [ 0, 0 ], [ 2, 0 ], [ 0, 2 ] ], "#e2e4ff"),
      "cubes" => Pic.cubes([ [ 0, 0, 0 ], [ 1, 0, 0 ], [ 0, 0, 1 ] ], "#5048e5"),
      "plates" => Pic.plates([ 2, 1 ], "🍪"),
      "sock" => Pic.sock("#0891b2", "s"),
      "cut" => Pic.cut("circle", 0.3),
      "column" => Pic.column("⚽", 3),
      "clock" => Pic.clock(3, 30),
      "coins" => Pic.coins([ 2, 1 ]),
      "slot" => Pic.slot,
      "op" => Pic.op("+"),
      "arrow" => Pic.arrow("→"),
      "group" => Pic.group([ Pic.num(1), Pic.op("+") ], box: true),
      "vline" => Pic.vline
    }
  end

  it "draws every kind the authoring tools can write" do
    samples.keys.should match_array(Pic::KINDS)
    samples.each do |kind, pic|
      helper.picture(pic).should be_present, "#{kind} drew nothing"
    end
  end

  it "escapes text, so a sign in a card is a character" do
    helper.picture(Pic.num("3 < 5")).should include("3 &lt; 5")
  end

  it "draws nothing for a kind it does not know" do
    helper.picture({ "k" => "nope" }).should eq("")
  end
end
