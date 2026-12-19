# WLED PS Sonic Stream, FX.cpp and FXparticleSystem.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  if e.data == nil e.data = e.support(e,24,true) end
  var p = e.data
  var a = p.sound(e), v = e.o2?a[math.min(15,e.cx3/2)]:a[17]
  if v > 4
    p.spawn(0,0,2+e.sx/8+v/8,0,e.cx1+(e.o1?a[19]:0),60+e.ix/2,0)
  end
  if e.o3 p.collide(40,200) end
  p.advance(0,0,256,0,0,255)
  p.render(e,f,55,e.cx2,false,false)
end, {"support": "particles", "c3": 0, "o2": true}]
