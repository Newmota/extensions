# WLED PS GEQ 2D, FX.cpp and FXparticleSystem.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  if e.data == nil e.data = e.support(e,48,true) end
  var p = e.data, w = p.xmax, h = p.ymax
  var a = p.sound(e), count = math.min(p.w,16)
  for i: 0 .. count-1
    var band = i*16/count, level = a[band]
    if e.r8() < level*e.ix/255
      if p.spawn(i*w/math.max(1,count-1),h,e.r16(1+e.cx1/2)-e.cx1/4,-2-level*(e.sx+1)/1024,band*17,110,0) < 0 break end
    end
  end
  p.advance(0,1+e.cx3/8,256,e.o1?2:(e.o2?1:0),e.o3?1:0,e.cx2)
  p.render(e,f,50,0,false,false)
end, {"support": "particles", "only2d": true, "pal": 0, "sx": 155, "ix": 200, "c1": 0}]
