# WLED "Dancing Shadows" (ID 112), ported from mode_dancing_shadows() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var n = e.len
  if n <= 1 f.fill(e.col[0]) return end
  var count = 2 + e.ix * 47 / 255
  var init = count != e.aux0
  if init
    e.aux0 = count e.data = []
    for i: 1 .. count e.data.push([0, 0, 0, 0, 0, 0.0]) end
  end
  f.clear()
  var s = 0
  while s < count
    var spot = e.data[s]
    s += 1
    # Position, width, timestamp, palette index, shape, velocity.
    var p = spot[0], width = spot[1], speed = spot[5]
    var delta = int((e.now - spot[2]) * speed * ((1.0 + e.sx) / 100))
    if delta != 0 p += delta spot[0] = p spot[2] = e.now end
    if init || p > n + 2 || p < -width - 2
      width = 1 + e.r16(9)
      speed = 1.0 / (4 + e.r16(46))
      var reverse = e.r8() & 1
      p = init ? e.r16(n) : (reverse ? n + width : -width)
      spot[0] = p spot[1] = width spot[2] = e.now
      spot[3] = e.r8() spot[4] = e.r16(6) spot[5] = reverse ? -speed : speed
    end
    var color = e.cfi(spot[3], 255, 255), shape = spot[4]
    var stride = shape > 2 ? shape - 1 : 1, j = 0
    while j < width
      var i = p + j
      if i >= 0 && i < n
        var mix = width > 1 && (shape == 1 || shape == 2) ? e.cubic8(j * 255 * shape / (width - 1)) : 128
        f.set(i, 0, e.blend(f.get(i, 0), color, mix))
      end
      j += stride
    end
  end
end, {}]
