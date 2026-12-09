# The pictures of the picture_choice widget, as data.
#
# A preschool problem is a picture to look at and pictures to tap. Neither can
# be an image file: the answer tiles must be buttons, and a figure PNG cannot
# be told which part of it was tapped. So a family describes what to draw with
# these constructors and the app draws it (PicturesHelper), on the problem and
# again on the feedback card. Every constructor returns a plain hash with "k",
# the kind, so the problem file stays readable YAML.
#
# Objects are emoji, the way the rest of the preschool bank draws them;
# anything with structure (dice, ten frames, pencils, scales, shapes, clocks)
# is drawn as SVG by the helper. The helper and check.rb both read KINDS.
module Pic
  module_function

  KINDS = %w[emoji row scatter num dice domino frame pencil tower balance shape solid hand glass grid poly
             cubes plates sock cut column clock coins slot op arrow group vline].freeze

  # Colours the families pick from. The helper draws with whatever hex it is
  # given, so these are only the house set, not a whitelist.
  COLOURS = %w[#5048e5 #f59e0b #e11d48 #0891b2 #16a34a #9333ea].freeze

  # crossed: struck through (taken away). sil: drawn as a shadow. half: "L" or
  # "R" shows only that half of the picture; line: a dashed line down the
  # middle, where the missing half meets it.
  def emoji(char, size = 40, crossed: false, sil: false, half: nil, line: false)
    { "k" => "emoji", "e" => char, "s" => size }.tap do |pic|
      pic["x"] = true if crossed
      pic["sil"] = true if sil
      pic["half"] = half if half
      pic["line"] = true if line
    end
  end

  # A row of the same picture that wraps; the last `crossed` are struck through.
  # spacing: the gap between pictures in px, for rows whose length must not
  # give the count away.
  def row(char, count, size = 34, crossed: 0, spacing: nil, width: nil)
    { "k" => "row", "e" => char, "n" => count, "s" => size }.tap do |pic|
      pic["crossed"] = crossed if crossed.positive?
      pic["gap"] = spacing if spacing
      pic["w"] = width if width
    end
  end

  # Pictures dropped about a box, each in its own cell of a jittered grid so
  # none covers another. items: [[picture, size], ...]. The positions are drawn
  # from the family's own random generator, so a rebuild places them the same.
  def scatter(ctx, items, width: 150, height: 110)
    n = items.size
    cols = Math.sqrt(n * 1.6).ceil
    rows = (n.to_f / cols).ceil + 1
    cells = ctx.sample((0...(cols * rows)).to_a, n)
    placed = items.each_with_index.map do |(pic, size), i|
      col, row = cells[i] % cols, cells[i] / cols
      x = ((col + 0.5) / cols * width) - (size / 2.0) + ctx.int(-4..4)
      y = ((row + 0.5) / rows * height) - (size / 2.0) + ctx.int(-4..4)
      { "x" => x.clamp(0, width - size).round, "y" => y.clamp(0, height - size).round, "s" => size, "pic" => pic }
    end
    { "k" => "scatter", "w" => width, "h" => height, "items" => placed }
  end

  # A number or a short sum on a card. big: the large indigo card a problem
  # names its number on.
  def num(value, big: false, size: nil)
    { "k" => "num", "v" => value.to_s }.tap do |pic|
      pic["big"] = true if big
      pic["s"] = size if size
    end
  end

  def dice(count, size = 72) = { "k" => "dice", "n" => count, "s" => size }

  def domino(left, right, hide: false, width: 120)
    { "k" => "domino", "a" => left, "b" => right, "w" => width }.tap { |pic| pic["hide"] = true if hide }
  end

  def frame(count, width = 150, colour: "#e11d48") = { "k" => "frame", "n" => count, "w" => width, "c" => colour }

  # length and offset in the pencil's own units, out of 330.
  def pencil(length, offset, colour) = { "k" => "pencil", "len" => length, "off" => offset, "c" => colour }

  def tower(height, colour) = { "k" => "tower", "h" => height, "c" => colour }

  # heavy: "L" or "R", the pan that hangs lower.
  def balance(left, right, heavy) = { "k" => "balance", "l" => left, "r" => right, "heavy" => heavy }

  # kind: circle square rect tri tri2 (uneven) open (an unclosed triangle)
  # round (a rounded one). ratio stretches a rectangle.
  def shape(kind, colour, rot: 0, scale: 1, ratio: 1, px: 76)
    { "k" => "shape", "shape" => kind, "c" => colour, "rot" => rot, "sc" => scale, "ar" => ratio, "px" => px }
  end

  # kind: sphere cube cyl cone
  def solid(kind) = { "k" => "solid", "solid" => kind }

  # Fingers raised: index, middle, ring, little, then the thumb.
  def hand(count) = { "k" => "hand", "n" => count }

  # fill: 0..1 of the glass's own height.
  def glass(fill, height = 80) = { "k" => "glass", "f" => fill, "h" => height }

  # cells: indexes into a size x size board, row by row.
  def grid(cells, size) = { "k" => "grid", "cells" => cells.sort, "g" => size }

  # points in units, y down; unit: px per unit.
  def poly(points, colour, unit = 20) = { "k" => "poly", "pts" => points, "c" => colour, "u" => unit }

  # cubes: [[x, y, z], ...], z up.
  def cubes(list, colour) = { "k" => "cubes", "list" => list, "c" => colour }

  # One plate per bear, each with its share.
  def plates(shares, char) = { "k" => "plates", "n" => shares, "e" => char }

  # pattern: "p" plain, "s" stripes, "d" dots.
  def sock(colour, pattern) = { "k" => "sock", "c" => colour, "pat" => pattern }

  # kind: rect circle sq. a: where the cut runs (0..1); a square cut on its
  # diagonal is a == 0. b: a second, crossing cut on a rectangle.
  def cut(kind, a, b = nil) = { "k" => "cut", "shape" => kind, "a" => a }.tap { |pic| pic["b"] = b if b }

  # A column of a picture graph, bottom up.
  def column(char, count, size = 22) = { "k" => "column", "e" => char, "n" => count, "s" => size }

  def clock(hours, minutes, size = 110) = { "k" => "clock", "h" => hours, "m" => minutes, "s" => size }

  # Euro coins of 1 and 2.
  def coins(list) = { "k" => "coins", "list" => list }

  # The dashed box where the missing picture goes.
  def slot = { "k" => "slot" }

  # A sign between pictures: + − = → ◀
  def op(text) = { "k" => "op", "t" => text }

  # A robot's step: → ← ↑ ↓
  def arrow(text) = { "k" => "arrow", "t" => text }

  # Pictures side by side (or stacked). box: a sorting box's floor under them.
  def group(items, dir: "row", gap: 8, box: false)
    { "k" => "group", "items" => items, "dir" => dir, "gap" => gap }.tap { |pic| pic["box"] = true if box }
  end

  # A picture with a dashed mirror line down its middle (the halves card) or
  # beside it (the mirror card).
  def vline(height = 70) = { "k" => "vline", "h" => height }
end
