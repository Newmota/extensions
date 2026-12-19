# WLED PS Hourglass, FX.cpp and FXparticleSystem.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  if e.data == nil e.data = e.support(e,24,false) end
  var p = e.data, w = p.xmax
  var dir = e.aux0?1:-1
  var count = e.ix ? 1+e.ix*p.n/256 : p.n
  # Count scheduled releases even if some grains have expired or the pool is full.
  # Start pauses between passes. Fast Reset shortens the interval on the return pass.
  var pause = (100+e.len)*24, remaining = e.step-e.now
  if (remaining <= 0 || remaining > math.max(25500,pause)) && (e.o2 || e.aux1)
    if e.aux1 >= count
      e.aux0 = 1-e.aux0
      e.aux1 = 0
      e.step = e.now+pause
    else
      p.spawn(dir>0?0:w,0,dir*(1+e.cx3),0,e.cx1+(e.o1&&e.aux0?128:0),240,0)
      e.aux1 += 1
      e.step = e.now+(e.o3 && e.aux0 ? 100 : math.max(100,e.sx*100))
    end
  end
  p.advance(dir*(1+e.cx3/4),0,256,1,0,20)
  p.collide(40,20)
  p.render(e,f,120,e.cx2,false,false)
end, {"support": "particles", "pal": 34, "sx": 5, "ix": 200, "c1": 140, "c2": 80, "c3": 4, "o1": true, "o2": true, "o3": true}]
