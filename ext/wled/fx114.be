# WLED Rotozoomer, ldirko and Blaz Kristan, FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  var w = f.width(), h = f.height(), ms = e.now / 15
  if !e.call e.data = bytes() e.data.resize(e.len) e.step = 0.0 end
  var plasma = e.data, noise = e.support, xor = e.o1, i = 0
  var y = 0
  while y < h
    var x = 0
    while x < w
      plasma[i] = xor ? (((x*4 ^ y*4) + ms / 6) & 255) : noise(x*40, y*40, ms)
      i += 1
      x += 1
    end
    y += 1
  end
  var scale = (math.sin(e.step/2) + (128 - e.ix) / 128.0 + 1.1) / 1.5
  var c = math.cos(e.step) * scale, s = math.sin(e.step) * scale
  y = 0
  while y < h
    var x = 0
    while x < w
      var u = int(math.abs(x*c - y*s)) % w, v = int(math.abs(x*s + y*c)) % h
      f.set(x, y, pixmat.color(e.palb, plasma[v*w + u]))
      x += 1
    end
    y += 1
  end
  e.step -= 0.03 + (e.sx - 128) * 0.0002
  if e.step < -6283.1853 e.step += 6283.1853 end
end, {"only2d": true, "pal": 54, "support": "noise"}]
