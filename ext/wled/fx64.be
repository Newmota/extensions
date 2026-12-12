# WLED "Juggle" (ID 64), ported from mode_juggle() in wled00/FX.cpp of WLED,
# EUPL-1.2; see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var n = e.len
  if n <= 1 f.fill(e.col[0]) return end
  f.fade(193 - (3 * e.ix / 4))   # WLED's fadeToBlackBy(f) is fade(f + 1)
  var hue = 0
  var i = 0
  while i <= 7
    var x = e.beatsin88((16 + e.sx) * (i + 7), 0, n - 1)
    var c = e.pal == 0 ? e.blend(pixmat.color(nil, hue), 0xFFFFFF, 35) : pixmat.color(e.palb, hue)
    var o = f.get(x, 0)
    f.set(x, 0, ((o & 0xFF0000) > (c & 0xFF0000) ? o & 0xFF0000 : c & 0xFF0000) |
                ((o & 0xFF00) > (c & 0xFF00) ? o & 0xFF00 : c & 0xFF00) |
                ((o & 0xFF) > (c & 0xFF) ? o & 0xFF : c & 0xFF))
    hue += 32
    i += 1
  end
end, {"sx": 64}]
