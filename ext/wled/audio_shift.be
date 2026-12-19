# WLED scrolling audio effects, FX.cpp, EUPL-1.2, see README.md.
return def (e, f, a)
  import math
  var t = e.now*2/(256-e.sx), n = e.len, mid = n/2, c
  if e.call && t == e.step return end
  e.step = t
  if e.fx == 159
    c = ((a[15]/2 << 16) | (a[5]/2 << 8) | a[0]/2)
    c = e.blend(0,c,a[4])
  elif e.fx == 137 || e.fx == 138
    var hz = a.get(20,2), lo = 80+3*e.cx1, hi = 80+42*e.cx2
    var hue = hi == lo ? hz : (hz-lo)*255/(hi-lo)
    var v = math.min(255,a[17]*e.ix/256*(1+math.min(31,e.cx3)*9/31))
    c = hz < 80 ? 0 : pixmat.color(nil,hue & 255,v)
  elif e.fx == 140
    c = a[18] && a[math.min(15,e.cx1)] >= e.cx2/2 ? 0x52925D : e.blend(e.col[1],e.cfi(a[19]+e.ix,0,255),a[16])
  else
    c = e.blend(e.col[1],e.cfi(e.now,0,255),math.min(255,a[16]*e.ix/64))
  end
  if e.fx == 131
    f.blit(f,-1,0)
    f.set(n-1,0,c)
  elif e.fx == 140
    f.set(n-1,0,c)
    f.blit(f,-1,0)
  elif e.fx == 138
    f.set(0,0,c)
    f.blit(f,1,0)
  else
    # The virtual row is contiguous. Insert first, then copy both halves outwards.
    f.set(mid,0,c)
    var b = f._buf, stride = e.bpp
    b.setbytes((mid+1)*stride,b,mid*stride,(n-mid-1)*stride)
    b.setbytes(0,b,stride,mid*stride)
  end
end
