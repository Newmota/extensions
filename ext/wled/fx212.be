# WLED PS GEQ 1D, FX.cpp and FXparticleSystem.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  if e.data == nil e.data = e.support(e,48,true) end
  var p = e.data, w = p.xmax
  var a = p.sound(e)
  for i: 0 .. 15
    if e.r8() < a[i]*e.ix/255 && p.spawn(i*w/15,0,(e.r16(17)-8)*(1+e.sx/32),0,i*17,30+a[i]/2,e.cx1) < 0 break end
  end
  p.advance(0,0,252,e.o2?1:0,0,240)
  p.render(e,f,55,e.cx2,false,false)
end, {"support": "particles", "pal": 0, "sx": 50, "ix": 200, "c1": 0, "c2": 0, "c3": 0, "o1": true, "o2": true}]
