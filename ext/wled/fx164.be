# WLED "Drift" (ID 164), mode_2DDrift() by Stepko and Andrew Tuline
# in wled00/FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  var w = f.width(), h = f.height()
  var cx = (w + 1) / 2, cy = (h + 1) / 2
  var radius = (w > h ? w : h) / 2
  if radius <= 1 f.fill(e.col[0]) return end
  var t = e.now / (32 - (e.sx >> 3))
  f.fade(129)
  var i = 1.0
  while i < radius
    var a = (t % 1440) * (radius - i) * 0.017453293
    var x = int(math.sin(a) * i), y = int(math.cos(a) * i)
    var c = pixmat.color(e.palb, (int(i * 20) + t / 20) & 255)
    f.set(cx + x, cy + y, c)
    if e.o1 f.set(cx + y, cy + x, c) end
    i += 0.25
  end
  f.blur(e.ix >> (e.o2 ? 2 : 3))
end, {"only2d": true, "ix": 0}]
