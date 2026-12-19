# WLED PS Waterfall, FX.cpp and FXparticleSystem.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  if e.data == nil e.data = e.support(e,24,false) end
  var p = e.data, w = p.xmax
  if e.call % (1+(255-e.ix)/48) == 0
    var x = math.max(0,math.min(w,w*e.cx3/31+e.r16(1+e.cx1*2)-e.cx1))
    p.spawn(x,0,e.r16(e.cx1/4+1)-e.cx1/8,5+e.sx/8,e.r8(),180,0)
  end
  p.advance(0,2+e.sx/64,256,e.o1?2:(e.o2?1:0),e.o3?1:0,e.cx2)
  if e.cx2 p.collide(40,e.cx2) end
  p.render(e,f,45,0,false,false)
end, {"support": "particles", "only2d": true, "pal": 9, "sx": 15, "ix": 200, "c1": 32, "c2": 160, "o3": true}]
