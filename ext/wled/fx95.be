# WLED "Popcorn" (ID 95), ported from mode_popcorn() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  import math
  var bars = f.height() > 1, n = bars ? f.height() : f.width()
  var width = bars ? f.width() : 1
  if n <= 1 f.fill(e.col[0]) return end
  var available = 640 / (width * 20) + 1
  if available > 24 available = 24 end
  var count = e.ix * available / 255
  if count < 1 count = 1 end
  if e.data == nil e.data = bytes() e.data.resize(width * available * 9) end
  var data = e.data, gravity = (-0.0001 - e.sx / 200000.0) * n
  if !e.o2 f.fill(e.col[2] ? 0 : e.col[1]) end
  var x = 0
  while x < width
    var i = 0
    while i < count
      var off = (x * available + i) * 9
      var pos = data.getfloat(off), speed = data.getfloat(off + 4)
      var hue = data[off + 8]
      if pos >= 0.0
        pos += speed speed += gravity
      elif e.r8() < 2
        pos = 0.01
        var peak = ((128 + e.r16(128)) * (n - 1)) >> 8
        speed = math.sqrt(-2.0 * gravity * peak)
        hue = e.pal ? e.r8() : e.r16(3)
        if !e.pal && (!e.col[2] || !e.col[hue]) hue = 0 end
      end
      if pos >= 0.0
        var p = int(pos)
        if p < n
          var c = !e.pal && hue < 3 ? e.col[hue] : e.wheel(hue)
          f.set(bars ? x : p, bars ? n - 1 - p : 0, c)
        end
      end
      data.setfloat(off, pos) data.setfloat(off + 4, speed) data[off + 8] = hue
      i += 1
    end
    x += 1
  end
end, {"m12": 1, "bars": true}]
