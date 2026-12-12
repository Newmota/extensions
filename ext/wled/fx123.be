# WLED Drift Rose, mode_2Ddriftrose() in FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  var w = f.width(), h = f.height(), n = math.min(w, h)
  f.fade(33 + (e.sx >> 3))
  var i = 1
  while i <= 36
    var a = math.rad(i * 10), r = e.beatsin8(i, 0, n) - n * 0.5
    var x = int((w / 2 - 0.5 + math.sin(a) * r) * 255)
    var y = int((h / 2 - 0.5 + math.cos(a) * r) * 255)
    e.support(e, f, x, y, e.wheel(i * 10))
    i += 1
  end
  f.blur(e.ix >> 4)
end, {"only2d": true, "pal": 11, "support": "wu"}]
