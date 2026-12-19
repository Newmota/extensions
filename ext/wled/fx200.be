# WLED PS Ghost Rider, FX.cpp and FXparticleSystem.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  if e.data == nil e.data = e.support(e,48,false) end
  var p = e.data, w = p.xmax, h = p.ymax
  var x = e.beatsin8(3+e.sx/12,0,255)*w/255, y = e.beatsin8(4+e.sx/14,0,255)*h/255
  var angle = e.call*(1+e.ix/12)
  p.emit(e,x,y,angle,e.cx3+1,e.call*e.cx2/64,110,0)
  p.advance(0,0,255,e.o2?1:0,e.o2?1:0,220)
  p.render(e,f,26,e.cx1/3,e.o1,false)
end, {"support": "particles", "only2d": true, "pal": 1, "sx": 70, "ix": 0, "c1": 220, "c2": 30, "c3": 21, "o1": true}]
