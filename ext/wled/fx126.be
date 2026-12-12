# WLED Octopus, Stepko, Sutaburosu and Blaz Kristan, FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  var w = f.width(), h = f.height()
  if e.data == nil || e.aux0 != e.cx1 || e.aux1 != e.cx2
    e.aux0 = e.cx1 e.aux1 = e.cx2 e.step = 0
    var cx = w / 2 + (e.cx1 - 128) * w / 255, cy = h / 2 + (e.cx2 - 128) * h / 255
    var scale = 180 / math.max(w, h), m = bytes()
    for y: 0 .. h - 1
      for x: 0 .. w - 1
        var dx = x - cx, dy = y - cy
        m.add(int(40.7436 * math.atan2(dy, dx)), 1)
        m.add(int(math.sqrt(dx*dx + dy*dy) * scale), 1)
      end
    end
    e.data = m
  end
  var t = (e.step + e.sx / 32 + 1) & 511, legs = e.cx3 / 4 + 1
  e.step = t
  var i = 0, m = e.data, s = e.s8
  var y = 0
  while y < h
    var x = 0
    while x < w
      var a = m[i], r = m[i+1]
      var v = s[(s[((a*4 - r) / 4 + t / 2) & 255] + r - t + a * legs) & 255]
      f.set(x, y, pixmat.color(e.palb, (t / 2 - r) & 255, v))
      i += 2
      x += 1
    end
    y += 1
  end
end, {"only2d": true}]
