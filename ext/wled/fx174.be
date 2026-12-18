# WLED Polar Lights, Kostyantyn Matviyevskyy, Andrew Tuline and dedehai,
# FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  var w = f.width(), h = f.height()
  var height = h > 32 ? 98304 / h : 7168 - (math.max(8, h) - 8) * 512 / 3
  var scale = w > 64 ? math.max(31, 7168 / w) : 310 - (math.max(8, w) - 8)*247/56
  var base = h <= 48 ? 30 : 18, start = w <= 48 ? 128 : 196
  var row = base + e.ix * (scale - base) / 255, speed = start + e.sx * (16 - start) / 255
  var i = e.step, noise = e.support
  var x = 0
  while x < w
    var y = 0
    while y < h
      i += 1
      var v = noise((i & 1) + x*row, y*16 + (i & 15), i / speed)
      v = math.max(0, v - ((int(math.abs((h+1)/2 - y)) * height) >> 8))
      f.set(x, y, pixmat.color(e.palb, e.o1 ? 255 - v : v, v))
      y += 1
    end
    x += 1
  end
  e.step = (e.step + math.min(768, e.len)) & 0x7FFFFFFF
end, {"only2d": true, "pal": 71, "support": "noise"}]
