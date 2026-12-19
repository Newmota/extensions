# WLED Puddles, FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  var a = e.support(e), v = a[16], start = e.r16(e.len)
  e.fade_out(f, 224 + e.sx*30/255)
  if v <= 1 return end
  var count = math.min(e.len - start, 1 + v*e.ix/256/8)
  var c = e.cfi(e.now, 0, 255)
  f.fill(c, start, 0, count, 1)
end, {"support": "sound", "m12": 0}]
