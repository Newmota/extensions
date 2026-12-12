# WLED Waverly, Stepko and Andrew Tuline, FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  if !e.call e.data = compile(e.PKG + "noise.be", "file", true)() end
  var volume = e.support(e)[16], w = f.width(), h = f.height(), t = e.now / 2
  if e.sx f.fade(math.min(255, e.sx + 1)) end
  var x = 0
  while x < w
    var n = (1 + e.ix / 64) * e.data(x * 45, t, t) / 64 * volume * h / 512
    var y = 0, top = math.min(n, h)
    while y < top
      var c = pixmat.color(e.palb, 250 - y * 250 / n)
      e.add_xy(f, x, y, c)
      e.add_xy(f, w - x - 1, h - y - 1, c)
      y += 1
    end
    x += 1
  end
  if e.o3 f.blur(16) end
end, {"only2d": true, "ix": 64, "support": "sound"}]
