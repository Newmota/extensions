# WLED PS Spray, FX.cpp and FXparticleSystem.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  if e.data == nil e.data = e.support(e,24,true) end
  var p = e.data, w = p.xmax, h = p.ymax
  var a = p.sound(e), speed = (4+e.sx/4)*math.max(64,a[17])/128
  var angle = (e.cx3*8+e.r16(17)-8)&255
  for i: 0 .. e.ix/64
    if p.emit(e,w*e.cx1/255,h*e.cx2/255,angle,speed,e.call+i*12,90,0) < 0 break end
  end
  p.advance(0,e.o1?2:0,256,e.o2?2:0,e.o2?1:0,200)
  if e.o3 p.collide(48,180) end
  p.render(e,f,45,0,false,false)
end, {"support": "particles", "only2d": true, "pal": 0, "sx": 150, "ix": 150, "c1": 220, "c2": 30, "c3": 21}]
