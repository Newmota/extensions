# WLED "Drip" (ID 96), ported from mode_drip() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var bars = f.height() > 1, n = bars ? f.height() : f.width()
  var width = bars ? f.width() : 1
  if n <= 1 f.fill(e.col[0]) return end
  if e.data == nil e.data = bytes() e.data.resize(width * 4 * 10) end
  var data = e.data, gravity = (-0.0005 - e.sx / 50000.0) * (n - 1)
  var count = 1 + (e.ix >> 6)
  if !e.o2 f.fill(e.col[1]) end
  var source = e.blend(0, e.col[0], 12)
  var x = 0
  while x < width
    var j = 0
    while j < count
      var off = (x * 4 + j) * 10
      var p = data.getfloat(off), v = data.getfloat(off + 4)
      var bri = data[off + 8], state = data[off + 9]
      if state == 0 p = n - 1 v = 0.0 bri = 12 state = 1 end
      f.set(bars ? x : n - 1, 0, source)
      if state == 1
        f.set(bars ? x : n - 1, 0, e.blend(0, e.col[0], bri))
        bri += 1 + e.sx * 5 / 255
        if bri > 255 bri = 255 end
        if e.r8() < bri / 10 state = 2 bri = 255 end
      end
      if state > 1
        if p > 0
          p += v
          if p < 0 p = 0 end
          v += gravity
          var i = 1
          while i <= 6 - state
            var index = int(p) + i
            if index >= n index = n - 1 end
            f.set(bars ? x : index, bars ? n - 1 - index : 0, e.blend(0, e.col[0], bri / i))
            i += 1
          end
          if state > 2
            f.set(bars ? x : 0, bars ? n - 1 : 0, e.blend(e.col[0], 0, bri))
          end
        elif state > 2
          state = 0 bri = 12
        else
          v = -v / 4.0 p = v
          bri = 24 state = 5
        end
      end
      data.setfloat(off, p) data.setfloat(off + 4, v)
      data[off + 8] = bri data[off + 9] = state
      j += 1
    end
    x += 1
  end
end, {"m12": 1, "bars": true}]
