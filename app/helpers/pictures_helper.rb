# Draws the pictures of the picture_choice widget (tools/authoring/lib/pic.rb
# writes them as data): on the problem, as the tiles to tap, and again on the
# feedback card. Objects are emoji; anything with structure is SVG drawn here,
# to the numbers in the data, so a pencil is as long as the problem says.
#
# Everything comes from our own problem files, but text still goes through
# `h`: a problem file is edited by hand too, and a stray "<" in an expression
# card („3 < 5“) is a character, not markup.
module PicturesHelper
  INK = "#17162b".freeze
  LINE = "#c5c5d6".freeze
  NUNITO = "Nunito,ui-sans-serif,sans-serif".freeze

  def picture(pic)
    return safe_join(pic.map { |one| picture(one) }) if pic.is_a?(Array)
    return "".html_safe unless pic.is_a?(Hash)

    method = "pic_#{pic['k']}"
    respond_to?(method, true) ? send(method, pic).html_safe : "".html_safe
  end

  private

  def pic_h(value) = ERB::Util.h(value.to_s)

  def pic_f(value) = format("%.2f", value.to_f).sub(/\.?0+\z/, "")

  def pic_emoji(pic)
    size = pic["s"].to_i
    style = +"font-size:#{size}px"
    style << ";clip-path:inset(0 50% 0 0)" if pic["half"] == "L"
    style << ";clip-path:inset(0 0 0 50%)" if pic["half"] == "R"
    classes = [ "pic-emoji", ("pic-sil" if pic["sil"]), ("pic-crossed" if pic["x"]) ].compact.join(" ")
    glyph = %(<span class="#{classes}" style="#{style}">#{pic_h(pic['e'])}</span>)
    return glyph unless pic["line"]

    %(<span class="pic-halfline">#{glyph}<span class="pic-halfline-mark"></span></span>)
  end

  def pic_row(pic)
    count = pic["n"].to_i
    crossed_from = count - pic["crossed"].to_i
    glyphs = Array.new(count) { |i| pic_emoji("e" => pic["e"], "s" => pic["s"], "x" => i >= crossed_from) }
    style = +"gap:#{(pic['gap'] || 3).to_i}px"
    style << ";max-width:#{pic['w'].to_i}px" if pic["w"]
    %(<span class="pic-row#{' pic-row-nowrap' if pic['gap']}" style="#{style}">#{glyphs.join}</span>)
  end

  def pic_scatter(pic)
    items = Array(pic["items"]).map do |item|
      inner = item["pic"].is_a?(Hash) && item["pic"]["k"] ? picture(item["pic"]) : pic_h(item["pic"])
      %(<span style="left:#{item['x'].to_i}px;top:#{item['y'].to_i}px;font-size:#{item['s'].to_i}px">#{inner}</span>)
    end
    %(<span class="pic-scatter" style="width:#{pic['w'].to_i}px;height:#{pic['h'].to_i}px">#{items.join}</span>)
  end

  def pic_num(pic)
    style = pic["s"] ? %( style="font-size:#{pic['s'].to_i}px") : ""
    %(<span class="#{pic['big'] ? 'pic-bignum' : 'pic-num'}"#{style}>#{pic_h(pic['v'])}</span>)
  end

  PIPS = { 1 => [ 5 ], 2 => [ 1, 9 ], 3 => [ 1, 5, 9 ], 4 => [ 1, 3, 7, 9 ], 5 => [ 1, 3, 5, 7, 9 ], 6 => [ 1, 3, 4, 6, 7, 9 ] }.freeze

  def pips(count, left, radius)
    Array(PIPS[count.to_i]).map do |place|
      %(<circle cx="#{left + 25 + ((place - 1) % 3 * 25)}" cy="#{25 + ((place - 1) / 3 * 25)}" r="#{radius}" fill="#{INK}"/>)
    end.join
  end

  def pic_dice(pic)
    size = (pic["s"] || 72).to_i
    %(<svg class="pic-svg" width="#{size}" height="#{size}" viewBox="0 0 100 100" role="img" aria-label="#{pic['n'].to_i}">) +
      %(<rect x="4" y="4" width="92" height="92" rx="18" fill="#fff" stroke="#{LINE}" stroke-width="4"/>#{pips(pic['n'], 0, 9)}</svg>)
  end

  def pic_domino(pic)
    width = (pic["w"] || 120).to_i
    right =
      if pic["hide"]
        %(<rect x="108" y="10" width="82" height="80" rx="10" fill="#f59e0b"/>) +
          %(<text x="149" y="66" font-size="44" font-weight="900" text-anchor="middle" fill="#fff" font-family="#{NUNITO}">?</text>)
      else
        pips(pic["b"], 100, 8)
      end
    %(<svg class="pic-svg" width="#{width}" height="#{width / 2}" viewBox="0 0 200 100" role="img" aria-label="#{pic['a'].to_i}">) +
      %(<rect x="3" y="3" width="194" height="94" rx="16" fill="#fff" stroke="#{LINE}" stroke-width="4"/>) +
      %(<line x1="100" y1="14" x2="100" y2="86" stroke="#{LINE}" stroke-width="4"/>#{pips(pic['a'], 0, 8)}#{right}</svg>)
  end

  def pic_frame(pic)
    width = (pic["w"] || 150).to_i
    count = pic["n"].to_i
    cells = Array.new(10) do |i|
      x, y = 2 + (i % 5 * 20), 2 + (i / 5 * 20)
      dot = i < count ? %(<circle cx="#{x + 10}" cy="#{y + 10}" r="7" fill="#{pic_h(pic['c'] || '#e11d48')}"/>) : ""
      %(<rect x="#{x}" y="#{y}" width="20" height="20" fill="none" stroke="#9a9ab0"/>#{dot})
    end
    %(<svg class="pic-svg" width="#{width}" height="#{(width * 44 / 104.0).round}" viewBox="0 0 104 44" role="img" aria-label="#{count}">) +
      %(<rect x="1" y="1" width="102" height="42" rx="4" fill="#fff" stroke="#50506b" stroke-width="2"/>#{cells.join}</svg>)
  end

  def pic_pencil(pic)
    x0 = 8 + pic["off"].to_f
    length = pic["len"].to_f
    body = x0 + length - 26
    tip = x0 + length
    %(<svg class="pic-svg pic-pencil" viewBox="0 0 330 30" aria-hidden="true">) +
      %(<rect x="#{pic_f(x0)}" y="7" width="12" height="16" rx="3" fill="#f9a8d4"/>) +
      %(<rect x="#{pic_f(x0 + 10)}" y="7" width="#{pic_f(body - x0 - 10)}" height="16" fill="#{pic_h(pic['c'])}"/>) +
      %(<rect x="#{pic_f(x0 + 10)}" y="7" width="#{pic_f(body - x0 - 10)}" height="5" fill="#fff" opacity=".25"/>) +
      %(<polygon points="#{pic_f(body)},7 #{pic_f(tip)},15 #{pic_f(body)},23" fill="#f2d3a2"/>) +
      %(<polygon points="#{pic_f(tip - 8)},12.2 #{pic_f(tip)},15 #{pic_f(tip - 8)},17.8" fill="#27273d"/></svg>)
  end

  def pic_tower(pic)
    height = pic["h"].to_i
    cubes = Array.new(height) do |i|
      %(<rect x="4" y="#{2 + (i * 24)}" width="40" height="22" rx="4" fill="#{pic_h(pic['c'])}"/>) +
        %(<rect x="4" y="#{2 + (i * 24)}" width="40" height="6" rx="3" fill="#fff" opacity=".28"/>)
    end
    %(<svg class="pic-svg" width="48" height="#{(height * 24) + 4}" viewBox="0 0 48 #{(height * 24) + 4}" role="img" aria-label="#{height}">#{cubes.join}</svg>)
  end

  def pic_balance(pic)
    angle = (pic["heavy"] == "L" ? -1 : 1) * 12 * Math::PI / 180
    cx, cy, arm = 110, 44, 78
    lx, ly = cx - (arm * Math.cos(angle)), cy - (arm * Math.sin(angle))
    rx, ry = cx + (arm * Math.cos(angle)), cy + (arm * Math.sin(angle))
    pan = lambda do |x, y, char|
      %(<line x1="#{pic_f(x)}" y1="#{pic_f(y)}" x2="#{pic_f(x - 22)}" y2="#{pic_f(y + 40)}" stroke="#9a9ab0" stroke-width="2"/>) +
        %(<line x1="#{pic_f(x)}" y1="#{pic_f(y)}" x2="#{pic_f(x + 22)}" y2="#{pic_f(y + 40)}" stroke="#9a9ab0" stroke-width="2"/>) +
        %(<path d="M#{pic_f(x - 30)} #{pic_f(y + 40)} Q#{pic_f(x)} #{pic_f(y + 60)} #{pic_f(x + 30)} #{pic_f(y + 40)} Z" fill="#{LINE}"/>) +
        %(<text x="#{pic_f(x)}" y="#{pic_f(y + 38)}" font-size="34" text-anchor="middle">#{pic_h(char)}</text>)
    end
    %(<svg class="pic-svg" viewBox="0 0 220 150" width="220" height="150" aria-hidden="true">) +
      %(<path d="M96 146 L110 50 L124 146 Z" fill="#9a9ab0"/><rect x="70" y="140" width="80" height="8" rx="4" fill="#666680"/>) +
      %(<line x1="#{pic_f(lx)}" y1="#{pic_f(ly)}" x2="#{pic_f(rx)}" y2="#{pic_f(ry)}" stroke="#50506b" stroke-width="7" stroke-linecap="round"/>) +
      %(<circle cx="#{cx}" cy="#{cy}" r="7" fill="#f59e0b"/>#{pan.(lx, ly, pic['l'])}#{pan.(rx, ry, pic['r'])}</svg>)
  end

  def pic_shape(pic)
    s = (pic["sc"] || 1).to_f
    ratio = (pic["ar"] || 1).to_f
    colour = pic_h(pic["c"])
    p = ->(*pairs) { pairs.each_slice(2).map { |x, y| "#{pic_f(x)},#{pic_f(y)}" }.join(" ") }
    body =
      case pic["shape"]
      when "circle" then %(<circle cx="40" cy="40" r="#{pic_f(28 * s)}" fill="#{colour}"/>)
      when "square" then %(<rect x="#{pic_f(40 - (24 * s))}" y="#{pic_f(40 - (24 * s))}" width="#{pic_f(48 * s)}" height="#{pic_f(48 * s)}" fill="#{colour}"/>)
      when "rect" then %(<rect x="#{pic_f(40 - (32 * s))}" y="#{pic_f(40 - (32 * s / ratio))}" width="#{pic_f(64 * s)}" height="#{pic_f(64 * s / ratio)}" fill="#{colour}"/>)
      when "tri" then %(<polygon points="#{p.(40, 40 - (30 * s), 40 + (30 * s), 40 + (22 * s), 40 - (30 * s), 40 + (22 * s))}" fill="#{colour}"/>)
      when "tri2" then %(<polygon points="#{p.(40 - (34 * s), 40 + (16 * s), 40 + (30 * s), 40 + (24 * s), 40 + (14 * s), 40 - (30 * s))}" fill="#{colour}"/>)
      when "open" then %(<polyline points="#{p.(40 - (26 * s), 40 + (22 * s), 40, 40 - (30 * s), 40 + (30 * s), 40 + (22 * s), 40 - (14 * s), 40 + (22 * s))}" fill="none" stroke="#{colour}" stroke-width="6" stroke-linejoin="round"/>)
      when "round" then %(<path d="M40 #{pic_f(40 - (30 * s))} Q#{pic_f(40 + (40 * s))} #{pic_f(40 + (30 * s))} 40 #{pic_f(40 + (26 * s))} Q#{pic_f(40 - (40 * s))} #{pic_f(40 + (30 * s))} 40 #{pic_f(40 - (30 * s))}Z" fill="#{colour}"/>)
      else ""
      end
    px = (pic["px"] || 76).to_i
    %(<svg class="pic-svg" width="#{px}" height="#{px}" viewBox="0 0 80 80" aria-hidden="true"><g transform="rotate(#{pic['rot'].to_i} 40 40)">#{body}</g></svg>)
  end

  def pic_solid(pic)
    id = "pic-solid-#{SecureRandom.hex(4)}"
    side = %(<defs><linearGradient id="#{id}"><stop offset="0" stop-color="#3730a3"/><stop offset=".45" stop-color="#7f7ff7"/><stop offset="1" stop-color="#312e81"/></linearGradient></defs>)
    body =
      case pic["solid"]
      when "sphere"
        %(<defs><radialGradient id="#{id}" cx=".35" cy=".35"><stop offset="0" stop-color="#c9cdff"/><stop offset="1" stop-color="#4038ca"/></radialGradient></defs>) +
          %(<circle cx="50" cy="52" r="40" fill="url(##{id})"/>)
      when "cube"
        %(<polygon points="50,12 88,30 50,48 12,30" fill="#a5aaff"/><polygon points="12,30 50,48 50,92 12,74" fill="#5048e5"/><polygon points="88,30 50,48 50,92 88,74" fill="#3730a3"/>)
      when "cyl"
        %(#{side}<rect x="22" y="22" width="56" height="62" fill="url(##{id})"/><ellipse cx="50" cy="84" rx="28" ry="10" fill="#312e81"/><ellipse cx="50" cy="22" rx="28" ry="10" fill="#c9cdff"/>)
      else
        %(#{side}<ellipse cx="50" cy="82" rx="32" ry="10" fill="#312e81"/><polygon points="50,10 82,82 18,82" fill="url(##{id})"/>)
      end
    %(<svg class="pic-svg" width="110" height="110" viewBox="0 0 100 100" aria-hidden="true">#{body}</svg>)
  end

  def pic_hand(pic)
    count = pic["n"].to_i
    raised = [ count, 4 ].min
    skin = %(fill="#f2c79b" stroke="#c98d5a" stroke-width="1.5")
    folded_skin = %(fill="#eab587" stroke="#c98d5a" stroke-width="1.5")
    xs = [ 15, 25, 35, 45 ]
    up = xs.first(raised).map { |x| %(<rect x="#{x}" y="8" width="9" height="46" rx="4.5" #{skin}/>) }.join
    down = xs.drop(raised).map { |x| %(<rect x="#{x}" y="40" width="9" height="14" rx="4.5" #{folded_skin}/>) }.join
    thumb = count >= 5 ? %(<rect x="1" y="38" width="11" height="30" rx="5.5" #{skin} transform="rotate(-28 7 66)"/>) : ""
    thumb_down = count < 5 ? %(<rect x="10" y="58" width="16" height="10" rx="5" #{folded_skin}/>) : ""
    %(<svg class="pic-svg" width="58" height="84" viewBox="0 0 60 90" role="img" aria-label="#{count}">#{up}#{thumb}) +
      %(<rect x="12" y="44" width="44" height="42" rx="13" #{skin}/>#{down}#{thumb_down}</svg>)
  end

  def pic_glass(pic)
    height = (pic["h"] || 80).to_f
    fill = pic["f"].to_f
    width = 46
    %(<svg class="pic-svg" width="#{width + 8}" height="#{pic_f(height + 8)}" viewBox="0 0 #{width + 8} #{pic_f(height + 8)}" aria-hidden="true">) +
      %(<rect x="4" y="#{pic_f(4 + (height * (1 - fill)))}" width="#{width}" height="#{pic_f(height * fill)}" fill="#60a5fa"/>) +
      %(<path d="M4 4 V#{pic_f(height + 4)} H#{width + 4} V4" fill="none" stroke="#50506b" stroke-width="3" stroke-linejoin="round"/></svg>)
  end

  def pic_grid(pic)
    size = pic["g"].to_i
    cells = Array(pic["cells"]).map(&:to_i)
    step = 18
    full = (size * step) + 4
    squares = Array.new(size * size) do |i|
      %(<rect x="#{2 + (i % size * step)}" y="#{2 + (i / size * step)}" width="#{step}" height="#{step}" fill="#{cells.include?(i) ? '#5048e5' : '#fff'}" stroke="#{LINE}"/>)
    end
    %(<svg class="pic-svg" width="#{full}" height="#{full}" viewBox="0 0 #{full} #{full}" aria-hidden="true">#{squares.join}</svg>)
  end

  def pic_poly(pic)
    unit = (pic["u"] || 20).to_f
    points = Array(pic["pts"])
    width = points.map { |x, _| x.to_f }.max.to_f * unit
    height = points.map { |_, y| y.to_f }.max.to_f * unit
    %(<svg class="pic-svg" width="#{pic_f(width + 6)}" height="#{pic_f(height + 6)}" viewBox="-3 -3 #{pic_f(width + 6)} #{pic_f(height + 6)}" aria-hidden="true">) +
      %(<polygon points="#{points.map { |x, y| "#{pic_f(x.to_f * unit)},#{pic_f(y.to_f * unit)}" }.join(' ')}" fill="#{pic_h(pic['c'])}" stroke="#27273d" stroke-width="2" stroke-linejoin="round"/></svg>)
  end

  # An isometric building, drawn back to front so nearer cubes cover farther ones.
  def pic_cubes(pic)
    side = 24
    at = ->(x, y, z) { [ (x - y) * side * 0.866, ((x + y) * side * 0.5) - (z * side) ] }
    list = Array(pic["list"]).map { |cube| cube.map(&:to_i) }.sort_by { |x, y, z| [ x + y, z ] }
    faces = list.map do |x, y, z|
      [ [ at.(x, y, z + 1), at.(x + 1, y, z + 1), at.(x + 1, y + 1, z + 1), at.(x, y + 1, z + 1) ],
        [ at.(x + 1, y, z), at.(x + 1, y + 1, z), at.(x + 1, y + 1, z + 1), at.(x + 1, y, z + 1) ],
        [ at.(x, y + 1, z), at.(x + 1, y + 1, z), at.(x + 1, y + 1, z + 1), at.(x, y + 1, z + 1) ] ]
    end
    all = faces.flatten(2)
    left, top = all.map(&:first).min - 3, all.map(&:last).min - 3
    width, height = all.map(&:first).max - left + 3, all.map(&:last).max - top + 3
    polygons = faces.map do |cube|
      cube.each_with_index.map do |face, i|
        opacity = [ "", %( fill-opacity=".6"), %( fill-opacity=".82") ][i]
        %(<polygon points="#{face.map { |x, y| "#{pic_f(x)},#{pic_f(y)}" }.join(' ')}" fill="#{pic_h(pic['c'])}"#{opacity} stroke="#{INK}" stroke-width="1.2" stroke-linejoin="round"/>)
      end.join
    end
    %(<svg class="pic-svg" width="#{pic_f(width)}" height="#{pic_f(height)}" viewBox="#{pic_f(left)} #{pic_f(top)} #{pic_f(width)} #{pic_f(height)}" aria-hidden="true">#{polygons.join}</svg>)
  end

  def pic_plates(pic)
    plates = Array(pic["n"]).map do |share|
      items = pic_emoji("e" => pic["e"], "s" => 15) * share.to_i
      %(<span class="pic-plate-wrap"><span class="pic-emoji" style="font-size:20px">🐻</span><span class="pic-plate">#{items}</span></span>)
    end
    %(<span class="pic-plates">#{plates.join}</span>)
  end

  def pic_sock(pic)
    colour = pic_h(pic["c"])
    pattern =
      case pic["pat"]
      when "s" then %(<rect x="10" y="9" width="18" height="4" fill="#fff"/><rect x="10" y="18" width="18" height="4" fill="#fff"/>)
      when "d" then %(<circle cx="16" cy="12" r="2.6" fill="#fff"/><circle cx="23" cy="20" r="2.6" fill="#fff"/><circle cx="16" cy="28" r="2.6" fill="#fff"/>)
      else ""
      end
    %(<svg class="pic-svg" width="40" height="54" viewBox="0 0 44 58" aria-hidden="true">) +
      %(<path d="M10 2 H28 V30 L38 38 Q44 44 38 50 L30 55 Q24 58 18 53 L10 45 Z" fill="#{colour}" stroke="#27273d" stroke-width="1.5"/>#{pattern}</svg>)
  end

  def pic_cut(pic)
    shape = %(fill="#fde68a" stroke="#27273d" stroke-width="2")
    line = ->(x1, y1, x2, y2) { %(<line x1="#{pic_f(x1)}" y1="#{pic_f(y1)}" x2="#{pic_f(x2)}" y2="#{pic_f(y2)}" stroke="#e11d48" stroke-width="3"/>) }
    a = pic["a"].to_f
    body =
      case pic["shape"]
      when "rect"
        cross = pic["b"] ? line.(5, 5 + (50 * pic["b"].to_f), 85, 5 + (50 * pic["b"].to_f)) : ""
        %(<rect x="5" y="5" width="80" height="50" #{shape}/>#{line.(5 + (80 * a), 5, 5 + (80 * a), 55)}#{cross})
      when "circle"
        x = 19 + (52 * a)
        reach = Math.sqrt([ (26**2) - ((x - 45)**2), 0 ].max)
        %(<circle cx="45" cy="30" r="26" #{shape}/>#{line.(x, 30 - reach, x, 30 + reach)})
      else
        %(<rect x="20" y="5" width="50" height="50" #{shape}/>#{a.zero? ? line.(20, 5, 70, 55) : line.(20, 5, 70, 5 + (50 * (1 - a)))})
      end
    %(<svg class="pic-svg" width="90" height="60" viewBox="0 0 90 60" aria-hidden="true">#{body}</svg>)
  end

  def pic_column(pic)
    glyphs = Array.new(pic["n"].to_i) { pic_emoji("e" => pic["e"], "s" => pic["s"] || 22) }
    %(<span class="pic-column">#{glyphs.join}</span>)
  end

  def pic_clock(pic)
    hours, minutes = pic["h"].to_i, pic["m"].to_i
    size = (pic["s"] || 110).to_i
    hand = lambda do |degrees, length, width, colour|
      radians = degrees * Math::PI / 180
      %(<line x1="50" y1="50" x2="#{pic_f(50 + (length * Math.sin(radians)))}" y2="#{pic_f(50 - (length * Math.cos(radians)))}" stroke="#{colour}" stroke-width="#{width}" stroke-linecap="round"/>)
    end
    numbers = (1..12).map do |n|
      radians = n * Math::PI / 6
      %(<text x="#{pic_f(50 + (36 * Math.sin(radians)))}" y="#{pic_f(50 - (36 * Math.cos(radians)) + 5)}" font-size="13" font-weight="800" text-anchor="middle" fill="#27273d" font-family="#{NUNITO}">#{n}</text>)
    end
    %(<svg class="pic-svg" width="#{size}" height="#{size}" viewBox="0 0 100 100" role="img" aria-label="#{hours}:#{minutes.to_s.rjust(2, '0')}">) +
      %(<circle cx="50" cy="50" r="46" fill="#fff" stroke="#50506b" stroke-width="4"/>#{numbers.join}) +
      %(#{hand.(minutes * 6, 32, 3.5, '#5048e5')}#{hand.((((hours % 12) + (minutes / 60.0)) * 30), 20, 6, '#27273d')}<circle cx="50" cy="50" r="4" fill="#f59e0b"/></svg>)
  end

  def pic_coins(pic)
    coins = Array(pic["list"]).map do |value|
      two = value.to_i == 2
      %(<svg class="pic-svg" width="44" height="44" viewBox="0 0 46 46" role="img" aria-label="#{value.to_i} €">) +
        %(<circle cx="23" cy="23" r="21" fill="#{two ? '#c9cbd3' : '#e8c35a'}" stroke="#8a7a3a" stroke-width="1.5"/>) +
        %(<circle cx="23" cy="23" r="13.5" fill="#{two ? '#e8c35a' : '#c9cbd3'}"/>) +
        %(<text x="23" y="28" font-size="13" font-weight="900" text-anchor="middle" fill="#27273d" font-family="#{NUNITO}">#{value.to_i}€</text></svg>)
    end
    %(<span class="pic-row" style="max-width:170px;gap:3px">#{coins.join}</span>)
  end

  def pic_slot(_pic) = %(<span class="pic-slot">?</span>)

  def pic_op(pic) = %(<span class="pic-op">#{pic_h(pic['t'])}</span>)

  def pic_arrow(pic) = %(<span class="pic-arrow">#{pic_h(pic['t'])}</span>)

  def pic_vline(pic) = %(<span class="pic-vline" style="height:#{(pic['h'] || 70).to_i}px"></span>)

  def pic_group(pic)
    inner = Array(pic["items"]).map { |item| picture(item) }.join
    classes = [ "pic-group", ("pic-group-col" if pic["dir"] == "col"), ("pic-box" if pic["box"]) ].compact.join(" ")
    %(<span class="#{classes}" style="gap:#{(pic['gap'] || 8).to_i}px">#{inner}</span>)
  end
end
