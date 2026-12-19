# WLED Rocktaves, FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  var a = e.support(e), hz = a.get(20,2), oct = 0, v = a[16]
  f.fade(16)
  while hz > 249 hz /= 2 oct += 1 end
  var hue = int(math.abs(hz - 132)*2.1) & 255
  var bri = v < 48 ? 0 : math.min(255,32+v*3/2)
  var x = e.beatsin8(8 + oct*4, 0, 255, oct*8)*(e.len-1)/255
  e.add_xy(f,x,0,e.blend(e.col[1],e.cfi(hue,0,255),bri))
end, {"support": "sound", "m12": 1}]
