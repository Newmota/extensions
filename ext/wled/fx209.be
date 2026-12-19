# WLED PS 1D Balance, FX.cpp and FXparticleSystem.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  if e.data == nil e.data = e.support(e,24,false) end
  var p = e.data, w = p.xmax
  if e.call % (1+(255-e.ix)/16) == 0 p.spawn(e.r16(p.w)*64,0,e.r16(21)-10,0,e.r8(),220,0) end
  var tilt = e.o3?e.r16(17)-8:e.beatsin8(1+e.sx/20,0,16)-8
  p.advance(tilt*e.cx3/8,0,254,e.o2?2:1,0,e.cx1)
  p.collide(48,e.cx1)
  p.render(e,f,100,e.cx2,false,e.o1)
end, {"support": "particles", "pal": 18, "c2": 0, "c3": 4, "o1": true}]
