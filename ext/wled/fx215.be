# WLED PS Sonic Boom, FX.cpp and FXparticleSystem.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  if e.data == nil e.data = e.support(e,48,true) end
  var p = e.data, w = p.xmax
  var a = p.sound(e), band = math.min(15,e.cx3/2), v = a[band]
  if band > 12 v *= 4 end
  var threshold = 150-e.ix/2
  if e.o2
    e.step = (e.step*31500+v*1268)>>15
    threshold = 20+threshold/2+e.step
  end
  if v > threshold
    if !e.aux1
      if e.cx2 < 128
        e.aux0 = w*e.cx2/127
      elif e.cx2 < 255
        var stride = w/((270-e.cx2)>>3)
        e.aux0 = (e.aux0+stride)%math.max(1,w)
        if e.aux0 < stride e.aux0 = stride/2 end
      else
        e.aux0 = (math.rand() & 0x7FFFFFFF)%math.max(1,w)
      end
    end
    e.aux1 = 1
    for i: 0 .. 2+e.ix/24
      if p.spawn(e.aux0,0,(i&1?1:-1)*(4+e.sx/12+e.r16(1+v/4)),0,e.cx1+(e.o1?a[19]:0),50,0) < 0 break end
    end
  else
    e.aux1 = 0
  end
  p.advance(0,0,254,0,0,255)
  p.render(e,f,45,e.o3?60:0,false,false)
end, {"support": "particles", "c2": 63, "c3": 0, "o2": true}]
