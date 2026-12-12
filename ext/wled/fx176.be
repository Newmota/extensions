# WLED "Lissajous" (ID 176), mode_2DLissajous() by Andrew Tuline
# in wled00/FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  var w = f.width() - 1, h = f.height() - 1
  f.fade(e.ix == 0 || e.ix == 255 ? e.ix : e.ix + 1)
  var phase = (e.now * (1 + e.cx3)) >> 6
  var base = e.now / 100, i = 0
  while i < 256
    var x = (4 * e.sin8(phase + (i*e.sx)/32) * w / 511 + 1) / 2
    var y = (4 * e.sin8(phase + i*2 + 64) * h / 511 + 1) / 2
    f.set(x, y, e.cfi(base + i, 0, 255))
    i += 1
  end
  f.blur(e.cx1 >> (e.o1 ? 4 : 1))
end, {"only2d": true, "c1": 0}]
