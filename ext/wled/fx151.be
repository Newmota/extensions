# WLED PacMan strip animation, by Bob Loeffler, FX.cpp, EUPL-1.2, see README.md.
var colors = [0xFF0000, 0xB000B0, 0x00FFFF, 0xFF8800]
return [def (e, f)
  var n = e.len, ghosts = 2 + (e.cx3 & 31) * 6 / 31
  if n <= 16 + 2 * ghosts f.fill(e.col[0]) return end
  var dots = 1 + e.ix * (n / 10 - 1) / 255
  var controls = dots * 256 + ghosts
  if e.data == nil || controls != e.aux0
    var trail = [0]
    for i: 1 .. ghosts trail.push(-2 * (i + 1)) end
    var eaten = bytes()
    eaten.resize(dots)
    e.data = {"trail": trail, "eaten": eaten, "back": false, "furthest": 0,
              "dot_color": 0xFFCC00, "trail_color": 0x0000FF}
    e.aux0 = controls
  end
  var state = e.data, trail = state["trail"], eaten = state["eaten"]
  var back = state["back"], furthest = state["furthest"]
  if e.now != e.step
    e.step = e.now
    e.aux1 += 1
  end
  if !e.o2 f.clear() end
  if e.o1
    var i = n - 1, spacing = e.o3 ? 1 : 2
    while i > furthest
      f.set(i, 0, 0x999999)
      i -= spacing
    end
  end

  if e.aux1 % 10 == 0 state["dot_color"] = state["dot_color"] ? 0 : 0xFFCC00 end
  var blink_end = furthest < 20 ? 20 : furthest
  var blink_at = n < 64 ? n / 3 : 20 + e.cx1 * (blink_end - 20) / 255
  if back && trail[0] <= blink_at && e.aux1 % 15 == 0
    state["trail_color"] = state["trail_color"] == 0x0000FF ? 0x999999 : 0x0000FF
  end
  var spacing = ((n - 10) << 8) / dots
  var i = 0
  while i < dots
    if eaten[i] i += 1 continue end
    var pos = i == 0 ? n - 1 : 10 + ((i * spacing) >> 8)
    f.set(pos, 0, state["dot_color"])
    if trail[0] == pos
      back = true
      state["trail_color"] = 0x0000FF
      eaten[i] = 1
    end
    i += 1
  end
  if back && trail[0] <= 0
    back = false
    if eaten[0]
      i = 0
      while i < dots eaten[i] = 0 i += 1 end
      furthest = 0
    end
  end
  if e.aux1 % (15 - e.sx * 14 / 255) == 0
    var direction = back ? -1 : 1
    i = 0
    while i <= ghosts trail[i] += direction i += 1 end
  end
  f.set(trail[0], 0, 0xFFFF00)
  i = 1
  while i <= ghosts
    f.set(trail[i], 0, back ? state["trail_color"] : colors[(i - 1) & 3])
    i += 1
  end
  state["back"] = back
  state["furthest"] = trail[0] > furthest ? trail[0] : furthest
  if e.cx2 >> 1 f.blur(e.cx2 >> 1) end
end, {"m12": 0, "sx": 192, "ix": 64, "c1": 64, "c2": 0, "c3": 12, "o1": true, "o2": false}]
