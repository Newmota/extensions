# WLED "Black Hole" (ID 183), mode_2DBlackHole() by Stepko and Andrew Tuline
# in wled00/FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  var w = f.width(), h = f.height(), t = e.now / 128
  f.fade(17 + (e.sx >> 3))
  var ring = 0
  while ring <= 1
    var bx = ring ? w/4 : 0, by = ring ? h/4 : 0
    var sx = (ring ? e.cx2 : e.cx1) >> 3, sy = ring ? e.cx3 : e.ix >> 3
    var i = 0
    while i <= (ring ? 3 : 7)
      var phase = (i & 1 ? 128 : 0) + t*i
      var x = e.beatsin8(sx, bx, w - 1 - bx, phase)
      var y = e.beatsin8(sy, by, h - 1 - by, phase + 64)
      e.add_xy(f, x, y, e.cfi(ring ? 255 - i*64 : i*32, e.o1 ? 0 : 255, 255))
      i += 1
    end
    ring += 1
  end
  f.set(w/2, h/2, 0xFFFFFF)
  if e.o3 f.blur(16) end
end, {"only2d": true, "pal": 11}]
