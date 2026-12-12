# WLED "Tetrix" (ID 44), ported from mode_tetrix() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var bars = f.height() > 1, n = bars ? f.height() : f.width()
  var columns = bars ? f.width() : 1
  if n <= 1 f.fill(e.col[0]) return end
  if e.data == nil
    e.data = bytes()
    e.data.resize(columns * 16)
    for x: 0 .. columns - 1 e.data.set(x * 16, e.now + 2000, 4) end
  end
  var d = e.data
  var x = 0
  while x < columns
    # State or fade deadline, height and falling speed, brick, stack, hue.
    var off = x * 16, phase = d.get(off, 4), stack = d.get(off + 13, 2)
    var hue = d[off + 15], brick = d[off + 12]
    if phase == 0
      var speed = e.sx ? e.sx : 1 + e.r16(254)
      brick = (e.ix ? (e.ix >> 5) + 1 : 1 + e.r16(4)) * (1 + (n >> 6))
      if !e.o1 hue = e.r16(15) << 4 end
      d.setfloat(off + 4, n)
      d.setfloat(off + 8, n * e.period * 1.0 / (5000 - (speed - 1) * 4750 / 254))
      phase = 1
    end
    if phase == 1 && (e.r8() >> 6) phase = 2 end
    if phase == 2
      var position = d.getfloat(off + 4)
      if position > stack
        position -= d.getfloat(off + 8)
        if position < stack position = stack end
        d.setfloat(off + 4, position)
        var first = int(position), c = e.cfi(hue, 0, 255)
        var i = first
        while i < n
          f.set(bars ? x : i, bars ? n - 1 - i : 0, i < first + brick ? c : e.col[1])
          i += 1
        end
      else
        stack += brick
        phase = stack >= n ? e.now + 2000 : 0
      end
    end
    if phase > 2
      brick = 0
      if phase > e.now && phase - e.now <= 2000
        var i = 0
        while i < n
          var px = bars ? x : i, y = bars ? n - 1 - i : 0
          f.set(px, y, e.blend(f.get(px, y), e.col[1], 25))
          i += 1
        end
      else
        stack = 0 phase = 0
        if e.o1 hue = (hue + 8) & 255 end
      end
    end
    d.set(off, phase, 4)
    d[off + 12] = brick
    d.set(off + 13, stack, 2)
    d[off + 15] = hue
    x += 1
  end
end, {"sx": 0, "ix": 0, "pal": 11, "m12": 1, "bars": true}]
