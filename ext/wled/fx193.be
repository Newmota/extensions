# WLED PS Box, FX.cpp and FXparticleSystem.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  if e.data == nil e.data = e.support(e,24,false) end
  var p = e.data, b = p.b
  var count = 1+e.ix*p.n/256
  # Limit the populated portion of the pool according to particle count and size.
  count = math.max(1,count/(1+e.cx3/12))
  for i: 0 .. p.n-1
    var at = i*16
    if i>=count b[at+12] = 0
    elif !b[at+12]
      b.set(at,e.r16(p.w)*64,4) b.set(at+4,e.r16(p.h)*64,4)
      b.set(at+8,e.r16(31)-15,2) b.set(at+10,e.r16(31)-15,2)
      b[at+12] = 255 b[at+13] = 255 b[at+14] = e.r8()
    else b[at+12] = 255 end
    b[at+15] = math.min(255,e.cx3*8)
  end
  var angle = e.beatsin8(1+e.sx/32,0,255)
  if e.o1 angle = e.r8()
  elif e.o2 angle = (e.call*(1+e.sx/32))&255
  elif e.o3 angle = e.beatsin8(5,32,96) end
  p.advance((e.sin8(angle+64)-128)*e.cx1/8192,(e.sin8(angle)-128)*e.cx1/8192,255,1,1,e.cx2)
  p.collide(32+e.cx3*3,e.cx2)
  p.render(e,f,255,0,false,false)
end, {"support": "particles", "only2d": true, "pal": 53, "ix": 50, "c3": 1, "o1": true}]
