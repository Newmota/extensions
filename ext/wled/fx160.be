# WLED Funky Plank, adapted by Will Tatam, FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  var t = (e.now * 2 / (256 - e.sx) + 1) & 255
  if e.call && t == e.aux0 return end
  e.aux0 = t
  var n = e.cx1 * 15 / 255 + 1, w = f.width(), bands = e.support(e)
  var width = math.max(1, w / n), step = math.max(1, n / w), i = 0, x = 0
  while i < n && x < w
    var v = bands[i]
    f.fill(pixmat.color(nil, v, 10 + v * 245 / 255), x, 0, width, 1)
    i += step x += width
  end
  f.blit(f, 0, 1)
end, {"only2d": true, "support": "sound"}]
