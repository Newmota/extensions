# WLED Tartan, Elliott Kember and Andrew Tuline, FX.cpp, EUPL-1.2, see README.md.
def stripe(e, angle, hue)
  var b = e.sin8(angle), v = b
  var i = 1
  while i <= (e.cx3 & 31) / 8 v = (v * b) >> 8 i += 1 end
  return pixmat.color(e.palb, hue & 255, v)
end
return [def (e, f)
  var xoff = e.beatsin16(3, -360, 360), yoff = e.beatsin16(2, -360, 360)
  var rate = e.beatsin16(10, 1, 10)
  var w = f.width(), h = f.height(), x = 0
  while x < w
    f.fill(stripe(e, x * e.sx / 2 + xoff, x * rate + yoff), x, 0, 1, h)
    x += 1
  end
  var y = 0
  while y < h
    var c = stripe(e, y * e.ix / 2 + yoff, y * 3 + xoff)
    x = 0
    while x < w e.add_xy(f, x, y, c) x += 1 end
    y += 1
  end
end, {"only2d": true}]
