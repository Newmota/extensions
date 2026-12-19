# WLED PS Fire 1D, FX.cpp and FXparticleSystem.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  if e.data == nil e.data = e.support(e,48,false) end
  var p = e.data, w = p.xmax
  for i: 0 .. e.ix/64
    if p.spawn(e.o2 && (e.call&1)?w:0,0,(e.o2 && (e.call&1)?-1:1)*(3+e.sx/8+e.r16(20)),0,255,20+(255-e.cx1)/2,0) < 0 break end
  end
  p.advance(0,0,252,0,0,255)
  p.render(e,f,45,e.cx2,true,false)
end, {"support": "particles", "pal": 35, "sx": 100, "ix": 50, "c1": 80, "c2": 100, "c3": 28, "o1": true, "o2": true}]
