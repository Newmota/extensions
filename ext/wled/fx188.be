# WLED PS Fire, FX.cpp and FXparticleSystem.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  if e.data == nil e.data = e.support(e,48,false) end
  var p = e.data, b = p.b, w = p.xmax, h = p.ymax
  var count = 1+e.ix/48
  for i: 1 .. count
    if p.spawn(e.r16(p.w)*64,h,(e.cx2-128)/16+e.r16(1+e.cx3)-e.cx3/2,-5-e.sx/6-e.r16(5),255,20+e.cx1/2,0) < 0 break end
  end
  if e.o3
    for at: 0 .. p.n-1
      var off = at*16
      if b[off+12] b.set(off+8,b.geti(off+8,2)+(pixmat.noise(b.geti(off,4),e.now/4)-128)/32,2) end
    end
  end
  p.advance(0,-1,250,e.o2?2:0,0,255)
  p.render(e,f,55,e.o1?24:0,true,false)
end, {"support": "particles", "only2d": true, "pal": 35, "sx": 110, "c1": 110, "c2": 50, "c3": 31, "o1": true}]
