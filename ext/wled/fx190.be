# WLED PS Vortex, FX.cpp and FXparticleSystem.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  if e.data == nil e.data = e.support(e,48,false) end
  var p = e.data, w = p.xmax, h = p.ymax
  if e.cx2 && e.call % math.max(1,260-e.cx2) == 0 e.aux1 = 1-e.aux1 end
  var dir = e.cx2 ? e.aux1 : int(e.o2)
  if e.o3 && e.cx2 && e.r8() < 2 e.aux1 = 1-e.aux1 end
  e.aux0 = (e.aux0+(dir?1:-1)*(1+e.sx/20)) & 255
  var arms = 1+e.cx1/32
  for i: 0 .. arms-1
    if p.emit(e,w/2,h/2,e.aux0+i*256/arms+e.r16(e.cx3+1),2+e.ix/4,i*256/arms,100,0) < 0 break end
  end
  p.advance(0,0,256,0,0,255)
  p.render(e,f,80,e.o1?90:0,false,false)
end, {"support": "particles", "only2d": true, "pal": 27, "c1": 200, "c2": 0, "c3": 0}]
