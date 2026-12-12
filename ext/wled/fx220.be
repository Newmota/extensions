# WLED Analog Clock 2D, Andras Fekete, FX.cpp, EUPL-1.2, see README.md.
def hand(e, f, x, y, angle, length, color, soft)
  import math
  var dx = int(x + length * math.sin(angle)) - x
  var dy = int(y - length * math.cos(angle)) - y
  var n = int(math.max(math.abs(dx), math.abs(dy)))
  f.set(x, y, color)
  var i = 1
  while i <= n
    var u = x + i * dx / real(n), v = y + i * dy / real(n)
    if !soft
      f.set(int(u + 0.5), int(v + 0.5), color)
    else
      var a = int(u), b = int(v), du = u - a, dv = v - b
      var k = 0
      while k <= 3
        var px = a + (k & 1), py = b + (k >> 1)
        var alpha = int(255 * (k & 1 ? du : 1 - du) * (k & 2 ? dv : 1 - dv))
        if alpha && f.get(px, py) != nil f.set(px, py, alpha == 255 ? color : e.blend(f.get(px, py), color, alpha)) end
        k += 1
      end
    end
    i += 1
  end
end
return [def (e, f)
  import math
  var t = e.support()
  if t == nil f.fill(e.col[0]) return end
  var cx = (f.width() - 1) / 2, cy = (f.height() - 1) / 2
  var radius = math.min(cx, cy), soft = radius > 6 && e.o2
  f.fade(241)
  # Distance to either the thin or thick clock rim, centred on a whole pixel.
  var y = -radius
  while y <= radius
    var x = -radius
    while x <= radius
      var d = math.sqrt(x*x + y*y) - radius
      if radius > 8 d = math.min(math.abs(d), math.abs(d + 1)) end
      d = math.abs(d)
      if d < (soft ? 1 : 0.5)
        f.set(cx + x, cy + y, 0x333333, soft ? int(255 * (1 - d)) : 255)
      end
      x += 1
    end
    y += 1
  end
  if e.o1 hand(e, f, cx, cy, (t % 60) * 0.10471976, radius*9/10, e.col[2] ? e.col[2] : 0xFF, soft) end
  hand(e, f, cx, cy, (t % 3600) * 0.001745329, radius*7/10, e.col[1] ? e.col[1] : 0xFF00, soft)
  hand(e, f, cx, cy, (t / 60 % 720) * 0.008726646, radius/2, e.col[0] ? e.col[0] : 0xFF0000, soft)
end, {"only2d": true, "o1": true, "o2": true, "support": "clock"}]
