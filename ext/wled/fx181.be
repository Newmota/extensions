# WLED "Sindots" (ID 181), mode_2DSindots() by ldirko and Andrew Tuline
# in wled00/FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  var w = f.width() - 1, h = f.height() - 1
  var fade = (e.cx1 >> 3) + (e.o1 ? 24 : 0)
  if fade f.fade(fade + 1) end
  var t = e.now / (257 - e.sx)
  var t2 = e.sin8(t) / 4 * 2
  var i = 0
  while i <= 12
    var phase = i * e.ix / 8
    f.set(e.sin8(t + phase) * w / 255, e.sin8(t2 + phase) * h / 255, pixmat.color(e.palb, i * 255 / 13))
    i += 1
  end
  f.blur(e.cx2 >> (e.o1 ? 4 : 3))
end, {"only2d": true}]
