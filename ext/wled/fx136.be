# WLED Noisemeter, FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  var a = e.support(e), v = a[17], n = e.len, start = 0
  e.fade_out(f, 200 + e.sx*54/255)
  var stop = math.min(n, a[16]*2*e.ix/255*n/255)
  for i: start .. stop - 1
    var hue = pixmat.noise(i*v + e.aux0, e.aux1 + i*v)
    f.set(i, 0, e.cfi(hue, 0, 255))
  end
  e.aux0 = (e.aux0 + e.beatsin8(5, 0, 10)) & 65535
  e.aux1 = (e.aux1 + e.beatsin8(4, 0, 10)) & 65535
end, {"support": "sound", "ix": 128, "m12": 2}]
