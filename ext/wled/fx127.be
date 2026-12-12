# WLED Waving Cell, Stepko, Blaz Kristan and dedehai, FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  var t = (e.now * (e.sx + 1)) >> 3, ax = e.cx1 / 16 + 9, ay = e.cx2 / 16 + 1
  var s = e.s8, i = 0, b = e.rampb
  b.resize(e.len) e.rampk = nil
  var w = f.width(), h = f.height(), y = 0
  while y < h
    var a = s[((((y << 8) + t) * ay) >> 8) & 255]
    var c = s[(y * (e.cx3 + 1) + 64) & 255] + (t >> (e.o2 ? 5 : 8))
    var x = 0
    while x < w
      b[i] = (s[(x * ax + a) & 255] + c) & 255
      i += 1
      x += 1
    end
    y += 1
  end
  f.palette(e.palb, b)
  f.blur(e.ix)
end, {"only2d": true, "ix": 0}]
