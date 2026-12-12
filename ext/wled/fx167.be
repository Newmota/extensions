# WLED Colored Bursts, ldirko and Andrew Tuline, FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  var w = f.width() - 1, h = f.height() - 1, speed = e.sx / 16, n = e.ix / 16 + 1
  e.aux0 = (e.aux0 + 1) & 255
  f.fade(e.o2 ? 33 : 41)
  var x = e.beatsin8(2 + speed, 0, w), y = e.beatsin8(1 + speed, 0, h)
  var i = 0
  while i < n
    var a = e.beatsin8(5 + speed, 0, w, i * 24)
    var b = e.beatsin8(3 + speed, 0, h, i * 48 + 64)
    var c = pixmat.color(e.palb, (i * 255 / n + e.aux0) & 255)
    var steps = int(math.max(math.abs(x - a), math.abs(y - b)) + 1)
    var j = 1
    while j <= steps
      var rate = j * 255 / steps
      var u = x + (a - x) * rate / 255, v = y + (b - y) * rate / 255
      e.add_xy(f, u, v, c)
      if e.o1 f.set(u, v, f.get(u, v), rate) end
      j += 1
    end
    if e.o3 f.set(x, y, 0xFFFFFF) f.set(a, b, 0x2F4F4F) end
    i += 1
  end
  f.blur(e.cx3 >> 1)
end, {"only2d": true}]
