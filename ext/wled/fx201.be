# WLED PS Blobs, FX.cpp and FXparticleSystem.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  if e.data == nil e.data = e.support(e,24,true) end
  var p = e.data, b = p.b, w = p.xmax, h = p.ymax
  var a = p.sound(e), count = 1+e.ix/32
  if e.call % 10 == 0
    for i: 0 .. count-1
      if p.spawn(e.r16(p.w)*64,e.r16(p.h)*64,e.r16(15)-7,e.r16(15)-7,e.r8(),30+e.cx2/2,e.cx1) < 0 break end
    end
  end
  for i: 0 .. p.n-1
    var at = i*16
    if b[at+12]
      if e.o1
        var angle = pixmat.noise(i*123,e.now/8)
        b.set(at+8,(e.sin8(angle+64)-128)*(1+e.sx/8)/128,2)
        b.set(at+10,(e.sin8(angle)-128)*(1+e.sx/8)/128,2)
      end
      if e.o3 b[at+15] = math.min(255,e.cx1/2+a[17]/2) end
    end
  end
  p.advance(0,0,256,1,1,255)
  if e.o2 p.collide(40+e.cx1/2,220) end
  p.render(e,f,90,e.cx3*4,false,false)
end, {"support": "particles", "only2d": true, "sx": 30, "ix": 64, "c1": 200, "c2": 130, "c3": 0, "o3": true}]
