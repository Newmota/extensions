# WLED "Frizzles" (ID 177), mode_2DFrizzles() by Stepko and Andrew Tuline
# in wled00/FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  var w = f.width() - 1, h = f.height() - 1
  f.fade(e.o1 ? 27 : 17)
  var c = pixmat.color(e.palb, e.beatsin8(12, 0, 255))
  var i = 8
  while i > 0
    e.add_xy(f, e.beatsin8(e.sx/8 + i, 0, w), e.beatsin8((e.ix/8 - i) & 65535, 0, h), c)
    i -= 1
  end
  f.blur(e.cx1 >> (e.o1 ? 4 : 3))
end, {"only2d": true}]
