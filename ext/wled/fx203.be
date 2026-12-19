# WLED PS Pinball, FX.cpp and FXparticleSystem.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  if e.data == nil e.data = e.support(e,24,false) end
  var p = e.data
  if e.call % (1+(255-e.ix)/25) == 0 p.spawn(0,0,8+e.sx/4+e.r16(20),0,e.r8(),200,e.cx1) end
  p.advance(e.o2?0:-1-e.cx3/8,0,255,1,1,220)
  if e.o1 p.collide(32+e.cx1/3,200) end
  p.render(e,f,70,e.cx2,false,e.o3)
end, {"support": "particles", "pal": 0, "ix": 220, "c2": 0, "c3": 8, "o1": true}]
