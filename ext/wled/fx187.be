# WLED PS Volcano, FX.cpp and FXparticleSystem.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  if e.data == nil e.data = e.support(e,24,false) end
  var p = e.data, w = p.xmax, h = p.ymax
  if e.call % (11-e.ix/25) == 0
    var x = w/2
    if e.cx1 x = e.beatsin8(1+e.cx1/16,0,255)*w/255 end
    p.spawn(x,h,e.r16(2+e.cx3*2)-e.cx3,-8-e.sx/4-e.r16(6),e.call,200,0)
  end
  p.advance(0,2,256,e.o2?1:0,1,e.cx2)
  if e.o3 p.collide(48,e.cx2) end
  p.render(e,f,25,0,e.o1,false)
end, {"support": "particles", "only2d": true, "pal": 35, "sx": 100, "ix": 190, "c1": 0, "c2": 160, "c3": 6, "o1": true}]
