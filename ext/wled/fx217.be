# WLED PS Galaxy, FX.cpp and FXparticleSystem.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  if e.data == nil e.data = e.support(e,48,false) end
  var p = e.data, b = p.b, w = p.xmax, h = p.ymax
  if !e.call || e.r8() < 10+e.ix/2
    var x = e.o2?w/2:e.r16(p.w)*64, y = e.o2?h/2:e.r16(p.h)*64
    p.emit(e,x,y,e.r8(),2+e.sx/16,e.call*math.max(1,e.cx3)/16,180,e.cx1)
  end
  for i: 0 .. p.n-1
    var at = i*16
    if b[at+12]
      var dx = w/2-b.geti(at,4), dy = h/2-b.geti(at+4,4)
      var d = math.max(64,int(math.sqrt(real(dx)*dx+real(dy)*dy)))
      var v = 2+e.sx/16
      if e.o2
        b.set(at+8,b.geti(at+8,2)-dx/128,2) b.set(at+10,b.geti(at+10,2)-dy/128,2)
      else
        b.set(at+8,(-dy*v+dx*3)/d,2) b.set(at+10,(dx*v+dy*3)/d,2)
      end
      if e.cx3 == 0 b[at+14] = d/16 & 255
      elif e.cx3 == 31 b[at+14] = b[at+12] end
    end
  end
  p.advance(0,0,256,e.o2?0:1,e.o2?0:1,255)
  p.render(e,f,e.o3?10:255,0,false,false)
end, {"support": "particles", "only2d": true, "pal": 59, "sx": 80, "c1": 1, "c3": 4}]
