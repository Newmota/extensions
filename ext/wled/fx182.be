# WLED DNA Spiral, ldirko and Andrew Tuline, FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  var w = f.width() - 1, h = f.height(), speed = e.sx / 2, t = e.now / 20
  f.fade(136)
  var y = 0
  while y < h
    if !((y + t / 8) & 3) y += 1 continue end
    var a = y * (e.ix / 8)
    var x = (e.beatsin8(speed + 7, 0, w, a) + e.beatsin8(speed, 0, w, a + 128)) / 2
    var x1 = (e.beatsin8(speed + 7, 0, w, a + 128) + e.beatsin8(speed, 0, w, a + 192)) / 2
    var c = pixmat.color(e.palb, (y * 128 / h + t) & 255)
    var steps = int(math.abs(x - x1) + 1)
    var k = 0
    while k < steps
      var u = x1 >= x ? x + k : x - k
      e.add_xy(f, u, y, c)
      f.set(u, y, f.get(u, y), (k + 1) * 255 / steps)
      k += 1
    end
    f.set(x, y, 0x2F4F4F)
    f.set(x1, y, 0xFFFFFF)
    y += 1
  end
  f.blur(e.cx1 * 3 / (e.o1 ? 7 : 6))
end, {"only2d": true, "c1": 0}]
