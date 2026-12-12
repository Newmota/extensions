# WLED "Spots" (ID 85), ported from mode_spots() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  e.support(e, f, (255 - e.sx) << 8)
end, {"support": "spots"}]
