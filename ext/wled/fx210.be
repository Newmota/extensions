# WLED PS Chase, FX.cpp and FXparticleSystem.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  if e.data == nil e.data = e.support(e,48,false) e.aux0 = -1 end
  var p = e.data, b = p.b, w = p.xmax
  var count = math.min(p.n,1+e.ix*p.n/256/(1+e.cx1/64))
  if count != e.aux0 || e.cx2 != e.aux1
    b.clear() b.resize(p.n*16) p.cursor = 0
    for i: 0 .. count-1 p.spawn(i*(w+64)/count,0,1+e.sx/4,0,e.cx2==255?e.r8():i*(1+e.cx2*8/count),255,e.cx1) end
    e.aux0 = count e.aux1 = e.cx2
  end
  for i: 0 .. count-1
    var at = i*16, speed = 1+e.sx/4
    if e.o1 speed += e.beatsin8(9,0,speed) b[at+14] = (b[at+14]+1)&255 end
    b.set(at+8,speed,2) b[at+12] = 255 b[at+15] = e.cx1
  end
  p.advance(0,0,256,2,0,255)
  p.render(e,f,255-math.min(240,e.cx3*8),0,false,e.o3)
end, {"support": "particles", "pal": 11, "sx": 50, "c2": 5, "c3": 0}]
