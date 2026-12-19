# WLED Puddlepeak, FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  var a = e.support(e), start = e.r16(e.len)
  e.fade_out(f, 224 + e.sx*30/255)
  if !a[18] || a[math.min(15, e.cx1)] < e.cx2/2 return end
  var count = math.min(e.len - start, 1 + a[17]*e.ix/256/4)
  var c = e.cfi(e.now, 0, 255)
  f.fill(c, start, 0, count, 1)
end, {"support": "sound", "c2": 0, "m12": 0}]
