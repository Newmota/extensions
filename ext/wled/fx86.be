# WLED "Spots Fade" (ID 86), ported from mode_spots_fade() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var t = (e.now * ((e.sx >> 2) + 8)) & 65535
  t = (t & 32768) ? (65535 - t) * 2 : t * 2
  e.support(e, f, (t >> 1) + (t >> 2))
end, {"support": "spots"}]
