# WLED PS Fireworks, FX.cpp and FXparticleSystem.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  if e.data == nil e.data = e.support(e,48,false) end
  var p = e.data, w = p.xmax, h = p.ymax
  # The first phase launches a rocket which bursts near its apex.
  if e.step == 0 && (!e.call || e.r8() < 1+e.sx/12)
    e.aux0 = e.r16(p.w)*64 e.aux1 = h e.step = 1
  end
  if e.step > 0
    var limit = math.max(1, h/(10+e.cx1/4))
    e.aux1 = math.max(0,e.aux1-8-e.cx1/4)
    e.step += 1
    p.spawn(e.aux0,e.aux1,0,0,40,4,0)
    if e.step >= limit || e.aux1 == 0
      var hue = e.r8(), count = 4+e.ix/8
      for i: 0 .. count-1
        if p.emit(e,e.aux0,e.aux1,e.r8(),8+e.r16(8+e.ix/3),e.o3?e.r8():hue,45+e.r16(45),0) < 0 break end
      end
      e.step = 0
    end
  end
  p.advance(0,1+e.cx3/8,254,e.o1?2:0,e.o2?1:0,180)
  p.render(e,f,35,e.cx2,false,false)
end, {"support": "particles", "only2d": true, "pal": 11, "ix": 50, "c1": 40, "c2": 0, "c3": 12}]
