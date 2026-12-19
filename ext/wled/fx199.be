# WLED PS GEQ Nova, FX.cpp and FXparticleSystem.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  if e.data == nil e.data = e.support(e,48,true) end
  var p = e.data, w = p.xmax, h = p.ymax
  var a = p.sound(e), dir = e.o2?1:-1
  e.aux0 = (e.aux0+dir*e.cx1/8)&255
  for i: 0 .. 15
    if e.r8() < a[i]*e.ix/255
      if p.emit(e,w/2,h/2,e.aux0+i*16+e.r16(e.cx3+1),3+a[i]*(e.sx+1)/1024,i*17+e.call*e.cx2/64,100,0) < 0 break end
    end
  end
  p.advance(0,0,256,0,0,255)
  p.render(e,f,45,0,false,false)
end, {"support": "particles", "only2d": true, "pal": 13, "ix": 180, "c1": 0, "c2": 0, "c3": 8}]
