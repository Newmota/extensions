# WLED PS Fuzzy Noise, FX.cpp and FXparticleSystem.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  if e.data == nil e.data = e.support(e,24,false) end
  var p = e.data, b = p.b
  var count = math.min(p.n,1+e.ix*p.n/255)
  for i: 0 .. p.n-1
    var at = i*16
    if i>=count b[at+12] = 0
    elif !b[at+12]
      b.set(at,e.r16(p.w)*64,4) b.set(at+4,e.r16(p.h)*64,4)
      b.set(at+8,0,2) b.set(at+10,0,2)
      b[at+12] = 200 b[at+13] = 200 b[at+14] = e.r8()
    else
      var angle = pixmat.noise(b.geti(at,4)*(1+e.cx3)/16,b.geti(at+4,4)*(1+e.cx3)/16,e.now/32)
      b[at+14] = angle
      b.set(at+8,(e.sin8(angle+64)-128)*(2+e.sx/5)/128,2)
      b.set(at+10,(e.sin8(angle)-128)*(2+e.sx/5)/128,2)
    end
  end
  p.advance(0,0,256-e.cx2/4,e.o1?2:1,1,e.cx1)
  if e.o3 p.collide(48,e.cx1) end
  p.render(e,f,50,e.o2?45:0,false,false)
end, {"support": "particles", "only2d": true, "pal": 64, "sx": 50, "ix": 200, "c1": 130, "c2": 30, "c3": 5}]
