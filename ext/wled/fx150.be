# WLED "Squared Swirl" (ID 150), mode_2Dsquaredswirl() by Mark Kriegsman
# and Andrew Tuline in wled00/FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  var w = f.width(), h = f.height()
  var bx = w > 3 ? 2 : 0, by = h > 3 ? 2 : 0
  var xmax = bx ? w - bx : w - 1, ymax = by ? h - by : h - 1
  f.fade(2 + e.ix / 5)
  f.blur(e.cx3 >> 1)
  e.add_xy(f, e.beatsin8(19, bx, xmax), e.beatsin8(18, by, ymax), pixmat.color(e.palb, (e.now/29) & 255))
  e.add_xy(f, e.beatsin8(22, bx, xmax), e.beatsin8(15, by, ymax), pixmat.color(e.palb, (e.now/41) & 255))
  e.add_xy(f, e.beatsin8(17, bx, xmax), e.beatsin8(20, by, ymax), pixmat.color(e.palb, (e.now/73) & 255))
end, {"only2d": true}]
