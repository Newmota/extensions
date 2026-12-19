# WLED PS Attractor, FX.cpp and FXparticleSystem.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  if e.data == nil e.data = e.support(e,24,false) end
  var p = e.data, b = p.b, w = p.xmax, h = p.ymax
  if e.call % (1+(255-e.ix)/32) == 0 p.spawn(e.r16(p.w)*64,e.r16(p.h)*64,e.r16(21)-10,e.r16(21)-10,e.r8(),200,e.cx1) end
  var cx = w/2, cy = h/2
  if e.o2 cx = e.beatsin8(8,0,255)*w/255 cy = e.beatsin8(11,0,255)*h/255 end
  for i: 0 .. p.n-1
    var at = i*16
    if b[at+12]
      var dx = cx-b.geti(at,4), dy = cy-b.geti(at+4,4), dist = math.max(32,int(math.sqrt(real(dx)*dx+real(dy)*dy)))
      b.set(at+8,b.geti(at+8,2)+dx*(1+e.sx/16)/dist,2)
      b.set(at+10,b.geti(at+10,2)+dy*(1+e.sx/16)/dist,2)
      if e.o3 && dist < 40 b[at+12] = 0 end
    end
  end
  p.advance(0,0,256-e.cx3/2,1,1,240)
  if e.cx2 p.collide(48,e.cx2) end
  p.render(e,f,35,0,e.o1,false)
end, {"support": "particles", "only2d": true, "pal": 9, "sx": 100, "ix": 82, "c1": 2, "c2": 0}]
