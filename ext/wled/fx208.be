# WLED PS Spray 1D, FX.cpp and FXparticleSystem.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  if e.data == nil e.data = e.support(e,48,false) end
  var p = e.data, w = p.xmax
  for i: 0 .. e.ix/64
    if p.spawn(w*e.cx1/255,0,(e.sx-128)/2+e.r16(15)-7,0,e.call,120,0) < 0 break end
  end
  p.advance((e.cx3-16)/4,0,255,e.o2?1:0,0,200)
  p.render(e,f,45,e.cx2,e.o1,e.o3)
end, {"support": "particles", "sx": 200, "ix": 220, "c1": 0, "c2": 0}]
