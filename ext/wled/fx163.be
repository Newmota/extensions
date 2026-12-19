# WLED Blurz, FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  var a = e.support(e), delay = (256-e.sx)/32
  if delay <= 1 || !(e.call % delay) e.fade_out(f,e.sx) end
  if !e.call || e.now - e.step >= 1 + (255-e.sx)*10/e.len
    var v = a[e.aux0]
    f.set(e.r16(e.len), 0, e.blend(e.col[1], e.cfi(2*v*240/math.max(1,e.len-1),0,255), math.min(255,2*v)))
    e.aux0 = (e.aux0 + 1) & 15 e.step = e.now
    f.blur(e.ix)
  end
end, {"support": "sound", "m12": 0}]
