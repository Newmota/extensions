# WLED Swirl, mode_2DSwirl() in FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  var w = f.width(), h = f.height(), volume = e.support(e)[16]
  f.blur(e.cx1)
  var i = e.beatsin8(27 * e.sx / 255, w > 3 ? 2 : 0, w > 3 ? w - 2 : w - 1)
  var j = e.beatsin8(41 * e.sx / 255, h > 3 ? 2 : 0, h > 3 ? h - 2 : h - 1)
  var a = w - i - 1, b = h - j - 1, t = volume * 4
  var v = math.min(255, volume * e.ix / 64)
  e.add_xy(f, i, j, pixmat.color(e.palb, (e.now/11 + t) & 255, v))
  e.add_xy(f, j, i, pixmat.color(e.palb, (e.now/13 + t) & 255, v))
  e.add_xy(f, a, b, pixmat.color(e.palb, (e.now/17 + t) & 255, v))
  e.add_xy(f, b, a, pixmat.color(e.palb, (e.now/29 + t) & 255, v))
  e.add_xy(f, i, b, pixmat.color(e.palb, (e.now/37 + t) & 255, v))
  e.add_xy(f, a, j, pixmat.color(e.palb, (e.now/41 + t) & 255, v))
end, {"only2d": true, "ix": 64, "support": "sound"}]
