# WLED Sun Radiation, ldirko and Andrew Tuline, FX.cpp, EUPL-1.2, see README.md.
var heat = bytes("0000000055FF0000AAFFFF00FFFFFFFF")
return [def (e, f)
  import math
  var w = f.width(), h = f.height(), stride = w + 2, n = math.min(w, h)
  var mag = n <= 32 ? 8 : (n < 64 ? 46 : 56), scale = n > 63 ? 2 : (n > 42 ? 3 : 4)
  if !e.call e.data = bytes() e.data.resize(stride * (h + 2)) end
  var t = e.now / 4, s = e.sx / 4, b = e.data, noise = e.support, i = 0
  var y = 0
  while y <= h + 1
    var x = 0
    while x <= w + 1
      b[i] = 128 + (noise(x*s, y*s, t) - 127) / scale
      i += 1
      x += 1
    end
    y += 1
  end
  i = stride + 1
  y = 0
  while y < h
    var x = 0
    while x < w
      var dx = (x - w/2)*7 - b[i+1] + b[i-1]
      var dy = (y - h/2)*7 - b[i+stride] + b[i-stride]
      var v = 255 - (dx*dx + dy*dy) / mag
      f.set(x, y, v <= 0 ? 0 : pixmat.color(heat, v * 128 / (384 - e.ix)))
      i += 1
      x += 1
    end
    i += 2
    y += 1
  end
end, {"only2d": true, "support": "noise"}]
