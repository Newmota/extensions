# WLED Crazy Bees, Stepko, Blaz Kristan and dedehai, FX.cpp, EUPL-1.2, see README.md.
# Fills bee p: position, target, distances, error and hue.
def aim(e, f, p, x, y)
  import math
  var a = e.r16(f.width()), b = e.r16(f.height())
  var dx = math.abs(a - x), dy = math.abs(b - y)
  p[0] = x p[1] = y p[2] = a p[3] = b p[4] = dx p[5] = dy p[6] = dx - dy p[7] = e.r8()
  return p
end
return [def (e, f)
  import math
  if !e.call
    e.data = []
    for i: 1 .. math.min(8, e.len / 256 + 1)
      var x = e.r16(f.width()), y = e.r16(f.height())
      e.data.push(aim(e, f, [0, 0, 0, 0, 0, 0, 0, 0], x, y))
    end
  elif e.now >= e.step && e.now - e.step < 368 / ((e.sx >> 4) + 1) return end
  e.step = e.now
  f.fade(33 + (e.o1 ? e.ix / 25 : 0))
  f.blur(e.ix / (e.o1 ? 11 : 2))
  var i = 0, count = size(e.data)
  while i < count
    var b = e.data[i], x = b[2], y = b[3], c = pixmat.color(e.palb, b[7])
    e.add_xy(f, x - 1, y, c) e.add_xy(f, x + 1, y, c)
    e.add_xy(f, x, y - 1, c) e.add_xy(f, x, y + 1, c)
    if x == b[0] && y == b[1] aim(e, f, b, x, y) i += 1 continue end
    f.set(b[0], b[1], b[7] * 360 / 256, 60, 255)
    var err = b[6] * 2
    if err > -b[5] b[6] -= b[5] b[0] += x > b[0] ? 1 : -1 end
    if err < b[4] b[6] += b[4] b[1] += y > b[1] ? 1 : -1 end
    i += 1
  end
end, {"only2d": true, "ix": 0, "pal": 11}]
