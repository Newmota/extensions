# WLED Spaceships, Stepko and Blaz Kristan, FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  var w = f.width(), h = f.height(), t = e.now >> 12
  if ((e.step - t) & 0xFFFFF) > 3
    e.aux0 = (e.aux0 + e.r16(3)) & 7
    e.step = t + e.r16(4)
  end
  f.fade(249 - e.sx * 232 / 255)
  var d = e.aux0
  if d != 2 && d != 6 f.blit(f, d >= 3 && d <= 5 ? 1 : -1, 0) end
  if d & 3 f.blit(f, 0, d > 4 ? 1 : -1) end
  var bx = w > 4 ? 2 : 0, by = h > 4 ? 2 : 0
  var i = 0
  while i <= 7
    var x = e.beatsin8(12 + i, bx, w - bx - 1), y = e.beatsin8(15 + i, by, h - by - 1)
    var c = pixmat.color(e.palb, e.beatsin8(12 + i, 0, 255))
    e.add_xy(f, x, y, c)
    if w > 24 || h > 24
      e.add_xy(f, x - 1, y, c) e.add_xy(f, x + 1, y, c)
      e.add_xy(f, x, y - 1, c) e.add_xy(f, x, y + 1, c)
    end
    i += 1
  end
  f.blur(e.ix >> 3)
end, {"only2d": true}]
