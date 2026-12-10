# WLED "Fade" (ID 12), ported from mode_fade() in wled00/FX.cpp of WLED,
# EUPL-1.2; see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var c = (e.now * ((e.sx >> 3) + 10)) & 0xFFFF
  var lum = (c < 0x8000 ? c * 2 : 0xFFFF - (c - 0x8000) * 2) >> 8
  e.fillmap(f, 0)
  f.fade(255 - lum, e.col[1])
end, {}]
