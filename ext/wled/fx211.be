# WLED PS Starburst, FX.cpp and FXparticleSystem.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  if e.data == nil e.data = e.support(e,24,false) end
  var p = e.data, w = p.xmax
  if !e.call || e.r8() < 1+e.sx/8
    var x = e.r16(p.w)*64, hue = e.r8()
    for i: 0 .. 2+e.ix/12
      if p.spawn(x,0,e.r16(65)-32,0,e.o2?e.r8():hue,15+e.cx3*3,e.cx1) < 0 break end
    end
  end
  p.advance(e.o1?-2:0,0,250,0,0,255)
  if e.o3 p.collide(32,200) end
  p.render(e,f,75,e.cx2,false,false)
end, {"support": "particles", "pal": 52, "sx": 150, "ix": 150, "c1": 120, "c2": 0, "c3": 21}]
