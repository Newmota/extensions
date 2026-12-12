# WLED Julia, Andrew Tuline, FX.cpp, EUPL-1.2, see README.md.
def clamp(v, lo, hi) return v < lo ? lo : (v > hi ? hi : v) end
return [def (e, f)
  if !e.call e.data = [0.0, 0.0, 1.0] end
  var d = e.data
  d[0] += (e.cx1 - 128) / 100000.0
  d[1] += (e.cx2 - 128) / 100000.0
  d[2] = clamp(d[2] + (e.cx3 - 16) / 12500.0, 0.01, 1.0)
  var w = f.width(), h = f.height(), limit = e.ix / 2
  var xmin = clamp(d[0] - d[2], -1.2, 1.2), y = clamp(d[1] - d[2], -0.8, 1.0)
  var dx = (clamp(d[0] + d[2], -1.2, 1.2) - xmin) / w
  var dy = (clamp(d[1] + d[2], -0.8, 1.0) - y) / h
  var re = -0.94299 + e.sin16(e.now * 34) / 655340.0
  var im = 0.3162 + e.sin16(e.now * 26) / 655340.0
  var j = 0
  while j < h
    var x = xmin
    var i = 0
    while i < w
      var a = x, b = y, n = 0
      while n < limit
        var aa = a*a, bb = b*b
        if aa + bb > 16 break end
        b = 2*a*b + im
        a = aa - bb + re
        n += 1
      end
      f.set(i, j, n == limit ? 0 : e.cfi(n * 255 / limit, 0, 255))
      x += dx
      i += 1
    end
    y += dy
    j += 1
  end
  if e.o1 f.blur(100) end
end, {"only2d": true, "ix": 24}]
