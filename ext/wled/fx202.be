# WLED PS DripDrop, FX.cpp and FXparticleSystem.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  if e.data == nil e.data = e.support(e,24,false) end
  var p = e.data, b = p.b, w = p.xmax
  if !e.call || e.call % (1+300/(1+e.ix)) == 0
    p.spawn(e.o1?e.r16(p.w)*64:w,0,-1-e.sx/8,0,e.r8(),200,e.o3?120:0)
  end
  var gravity = -1-e.cx3/8
  for i: 0 .. p.n-1
    var at = i*16
    # The original drops have life 200 at birth. Detect impact in this frame
    # before advance() bounces the drop, and never turn a splash into another splash.
    if b[at+12] && b[at+13] == 200 && b.geti(at,4)+b.geti(at+8,2)+gravity <= 0
      if e.cx1
        var hue = b[at+14] b[at+12] = 0
        for j: 0 .. e.cx1/48
          if p.spawn(0,0,3+e.r16(1+e.cx1/4),0,hue,30+e.r16(50),0) < 0 break end
        end
      else
        b[at+12] = math.min(30,b[at+12])
        b[at+13] = 30
      end
    end
  end
  p.advance(gravity,0,256,1,1,e.o2?180:90)
  if e.o2 p.collide(40,200) end
  p.render(e,f,100,e.cx2,false,false)
end, {"support": "particles", "pal": 0, "sx": 150, "ix": 25, "c1": 220, "c2": 30, "c3": 21}]
