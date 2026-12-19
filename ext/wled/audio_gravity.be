# WLED Gravcenter family, FX.cpp, EUPL-1.2, see README.md.
return def (e, f, a)
  import math
  var n = e.len, mid = n/2, meter = e.fx == 132
  var v = a[17]*e.ix/255, bar = math.min(meter ? n-1 : mid, v*(meter ? n-1 : mid)/128)
  e.fade_out(f, meter ? 249 : (e.fx == 157 ? 253 : (e.fx == 158 ? 250 : 251)))
  var top = e.aux0, off = meter ? 0 : 1, gravity = 8-e.sx/32
  if bar >= top + off top = bar - off
  elif e.call % gravity == 0 top = math.max(-1,top-1) end
  e.aux0 = top
  for i: 0 .. bar-1
    var hue = e.fx == 157 ? v*3+e.now/200 : (e.fx == 158 ? a[19] : pixmat.noise(i*v/4+e.now,5000+i*v/4))
    var c = e.cfi(hue,0,255)
    if e.fx == 156 || meter c = e.blend(e.col[1],c,math.min(255,v*2)) end
    if meter f.set(i,0,c)
    else f.set(mid+i,0,c) f.set(mid-1-i,0,c) end
  end
  if top >= 0
    var c = e.fx == 157 || e.fx == 158 ? 0x808080 : e.cfi(e.now,0,255)
    if meter f.set(top,0,c)
    else f.set(mid+top,0,c) f.set(mid-1-top,0,c) end
  end
end
