# WLED Noisemove, FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  var a = e.support(e), delay = (256-e.sx)/96
  if delay <= 1 || !(e.call % delay) f.fade(4 + e.sx/4) end
  var t = e.now*e.sx
  for i: 0 .. e.ix*16/255-1
    var x = math.max(0, math.min(e.len-1, (pixmat.noise(t+i*50000, t, nil, true)-7500)*(e.len-1)/50500))
    f.set(x, 0, e.blend(e.col[1], e.cfi(i*64, 0, 255), math.min(255, a[i]*4)))
  end
end, {"support": "sound", "m12": 0}]
