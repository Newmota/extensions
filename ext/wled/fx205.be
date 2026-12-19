# WLED PS Fireworks 1D, FX.cpp and FXparticleSystem.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  if e.data == nil e.data = e.support(e,48,false) end
  var p = e.data, w = p.xmax, g = 1+e.sx/32
  # Rocket velocity decreases under gravity until it reaches its apex.
  if !e.call || e.step == 0 && e.r8() < 3
    e.aux0 = e.r8() < e.cx1 ? w : 0
    e.aux1 = e.aux0 ? -1 : 1
    e.step = e.aux1*math.max(1,int(math.sqrt(real(g)*math.max(1,w))))
  end
  if e.step
    e.aux0 = math.max(0,math.min(w,e.aux0+e.step))
    p.spawn(e.aux0,0,e.o2?-e.step/4:0,0,e.cx3*8,e.o2?15:4,0)
    e.step -= e.aux1*g
    if e.step*e.aux1 <= 0
      var hue = e.r8(), spread = 8+e.ix/3
      for i: 0 .. 3+e.ix/10
        if p.spawn(e.aux0,0,e.r16(2*spread+1)-spread,0,e.o1?e.r8():hue,40+e.r16(60),e.o3?128:0) < 0 break end
      end
      e.step = 0
    end
  end
  p.advance(-e.aux1*(e.sx?g:0),0,254,0,0,255)
  p.render(e,f,e.o2?30:90,e.cx2,e.cx3==31&&e.o1,e.cx3==31&&!e.o1)
end, {"support": "particles", "c2": 30, "o1": true}]
