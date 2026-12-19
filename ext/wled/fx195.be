# WLED PS Impact, FX.cpp and FXparticleSystem.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  if e.data == nil e.data = e.support(e,24,false) end
  var p = e.data, w = p.xmax, h = p.ymax
  if !e.call || !e.step && e.r8() < 1+e.sx/8
    e.aux0 = e.r16(p.w)*64 e.aux1 = 0 e.step = 10
  end
  if e.step
    # The descending meteor leaves sparks, then bursts upwards when it reaches the floor.
    e.aux1 = math.min(h,e.aux1+e.step)
    e.step += 2
    p.spawn(e.aux0,e.aux1,e.r16(9)-4,2,e.call,20,0)
    if e.aux1 == h
      var hue = e.r8()
      for i: 0 .. 2+e.ix/12
        if p.emit(e,e.aux0,h,128+e.r16(128),8+e.r16(8+e.cx1/2),hue+e.r16(30),50+e.r16(70),0) < 0 break end
      end
      e.step = 0
    end
  end
  p.advance(0,2,253,e.o1?2:(e.o2?1:0),1,e.cx2)
  if e.o3 p.collide(40,e.cx2) end
  p.render(e,f,50,e.cx3*4,false,false)
end, {"support": "particles", "only2d": true, "pal": 0, "sx": 32, "ix": 85, "c1": 70, "c2": 130, "c3": 0, "o3": true}]
