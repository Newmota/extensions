# WLED Metaballs, Stefan Petrick and Andrew Tuline, FX.cpp, EUPL-1.2, see README.md.
def dist(x, y)
  import math
  return int(math.sqrt(x*x + y*y))
end
return [def (e, f)
  import math
  var w = f.width(), h = f.height(), speed = 1 + (e.sx >> 6), t = (e.now / 4) * speed + e.now % 4 * speed / 4
  var x2 = e.support(t, 25355, 685) * (w - 1) / 255
  var y2 = e.support(t, 355, 11685) * (h - 1) / 255
  var x3 = e.support(t, 55355, 6685) * (w - 1) / 255
  var y3 = e.support(t, 25355, 22685) * (h - 1) / 255
  var x1 = e.beatsin8(23 * speed / 4, 0, w - 1), y1 = e.beatsin8(7 * speed, 0, h - 1)
  var n = math.max(w, h), base = n <= 32 ? 1000 : (n <= 48 ? 1800 : 4800)
  var y = 0
  while y < h
    var x = 0
    while x < w
      var d = 2*dist(x-x1, y-y1) + dist(x-x2, y-y2) + dist(x-x3, y-y3)
      var c = d ? base / d : 255
      f.set(x, y, e.cfi(c > 0 && c < 60 ? (c - 1) * 255 / 58 : 0, 0, 255))
      x += 1
    end
    y += 1
  end
  f.set(x1, y1, 0xFFFFFF) f.set(x2, y2, 0xFFFFFF) f.set(x3, y3, 0xFFFFFF)
end, {"only2d": true, "support": "noise"}]
