# WLED PS Ballpit, FX.cpp and FXparticleSystem.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  if e.data == nil e.data = e.support(e,24,false) end
  var p = e.data, w = p.xmax
  if e.call % (1+(255-e.ix)/32) == 0 p.spawn(e.r16(p.w)*64,0,0,4,e.r8(),250,e.cx1) end
  p.advance(0,1+e.sx/32,256,e.o1?2:(e.o2?1:0),e.o3?1:0,e.cx2)
  p.collide(32+e.cx1/3,e.cx2)
  p.render(e,f,255,0,false,false)
end, {"support": "particles", "only2d": true, "pal": 11, "sx": 100, "ix": 220, "c1": 70, "c2": 180, "c3": 31, "o3": true}]
