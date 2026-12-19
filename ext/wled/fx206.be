# WLED PS Sparkler, FX.cpp and FXparticleSystem.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  if e.data == nil e.data = e.support(e,48,false) end
  var p = e.data, w = p.xmax
  var x = e.o1 ? (e.now*(1+e.sx/64)/10)%math.max(1,w) : e.beatsin8(1+e.sx/16,0,255)*w/255
  for i: 0 .. e.cx3/6
    if p.spawn(x,0,e.r16(41)-20,0,e.r8()*e.cx1/255+e.call,12+e.ix/4,e.o3?180:0) < 0 break end
  end
  p.advance(0,0,253,e.o2?1:0,0,230)
  p.render(e,f,45,e.cx2,false,false)
end, {"support": "particles", "pal": 0, "sx": 255, "c1": 0, "c2": 0, "c3": 6}]
