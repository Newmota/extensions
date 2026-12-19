# WLED PS Springy, FX.cpp and FXparticleSystem.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  if e.data == nil e.data = e.support(e,24,false) e.aux0 = -1 end
  var p = e.data, b = p.b, w = p.xmax
  var count = math.min(p.n,2+e.cx1*p.n/256)/(e.o2?2:1)
  count = math.max(1,count)
  var spacing = w/count, mode = math.min(31,e.cx3)
  if count != e.aux0
    b.clear() b.resize(p.n*16) p.cursor = 0
    for i: 0 .. count-1 p.spawn(spacing/2+i*spacing,0,0,0,e.cx2+i*255/count,255,e.o2?160:0) end
    e.aux0 = count
  end
  # Coupled springs: keep ordered positions, with both ends anchored at the strip boundaries.
  for i: 1 .. count-1
    var at = i*16, x = b.geti(at,4), left = b.geti(at-16,4)
    if x < left b.set(at,left,4) b.set(at-16,x,4) end
  end
  var stiffness = 5+e.sx*30/255
  for i: 0 .. count-1
    var at = i*16, x = b.geti(at,4)
    var left = i==0 ? -spacing/2 : b.geti(at-16,4)
    var right = i==count-1 ? w+spacing/2 : b.geti(at+16,4)
    var force = math.max(-120,math.min(120,(left+right-2*x)*stiffness/64))
    var v = b.geti(at+8,2)+force
    b.set(at+8,v,2) b[at+12] = 255
    b[at+15] = e.o2?160:0
    b[at+14] = (e.cx2 == 255 ? int(math.min(240,math.abs(v)*4)) : (e.cx2 ? i*e.cx2/4 : math.min(255,int(math.abs(right-left-2*spacing))*2))) & 255
  end
  # Excite at either end or the center, with a pulse, sinusoidal drive, or selected audio bin.
  if e.o3
    if p.sound == nil p.sound = compile(e.PKG + "sound.be", "file", true)() end
    var a = p.sound(e), band = mode*14/31, v = a[band]+a[band+1]
    var at = count/2*16+8
    if v > 80 b.set(at,b.geti(at,2)<0?-v/8:v/8,2) end
  elif mode <= 10
    var at = mode>5?count/2*16+8:8
    if e.now-e.step >= 7500-e.sx*8-(mode>5?mode-6:mode)*1024
      b.set(at,b.geti(at,2)+40+e.cx1/4,2) e.step = e.now
    end
  elif mode <= 30
    var at = mode>20?count/2*16+8:8
    b.set(at,(e.sin8(e.now*(mode%10+1)/100)-128)*(5+e.cx1/4)/128,2)
  elif e.r8() < 3
    var at = count/2*16+8
    b.set(at,b.geti(at,2)+e.r16(121)-60,2)
  end
  p.advance(0,0,256-e.ix/8,1,0,220)
  p.render(e,f,e.o1?25:100,20,false,false)
end, {"support": "particles", "pal": 54, "c2": 0, "c3": 23}]
