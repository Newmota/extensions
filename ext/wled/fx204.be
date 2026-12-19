# WLED PS Dancing Shadows, FX.cpp and FXparticleSystem.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  if e.data == nil e.data = e.support(e,48,false) end
  var p = e.data, w = p.xmax
  if e.call % (1+(255-e.ix)/16) == 0
    var v = 2+e.sx/9+e.r16(12)
    p.spawn(e.call&1?0:w,0,e.call&1?v:-v,0,e.call*e.cx2/64,120,255)
  end
  p.advance(0,0,256,0,0,255)
  p.render(e,f,e.o3?35:100,e.o1?e.cx1/2:e.cx1,false,e.o2)
end, {"support": "particles", "sx": 100, "ix": 180, "c1": 0, "c2": 0}]
