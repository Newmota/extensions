# WLED "DNA" (ID 152), mode_2Ddna() by ldirko, Preyy and Andrew Tuline
# in wled00/FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  var h = f.height() - 1, bpm = e.sx / 8, t = e.now / 17
  f.fade(65)
  var w = f.width(), i = 0
  while i < w
    var c = (i * 5 + t) & 255
    f.set(i, e.beatsin8(bpm, 0, h, i*4), pixmat.color(e.palb, c, e.beatsin8(5, 55, 255, i*10)))
    f.set(i, e.beatsin8(bpm, 0, h, i*4 + 128), pixmat.color(e.palb, c ^ 128, e.beatsin8(5, 55, 255, i*10 + 128)))
    i += 1
  end
  f.blur(e.ix / (e.o1 ? 6 : 8))
end, {"only2d": true, "ix": 0}]
