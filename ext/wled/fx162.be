# WLED "Pulser" (ID 162), mode_2DPulser() by ldirko and Andrew Tuline
# in wled00/FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  f.fade(9 - (e.ix >> 5))
  var a = e.now / (18 - e.sx / 16), last = f.height() - 1
  var y = last - (e.sin8(a*5) + e.sin8(a*4) + e.sin8(a*2)) * last / 765
  f.set((a / 14) % f.width(), y, pixmat.color(e.palb, last ? y * 255 / last : 0))
  f.blur(e.ix >> 4)
end, {"only2d": true}]
