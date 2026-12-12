# WLED "Sinelon Dual" (ID 93), ported from mode_sinelon_dual() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  e.support(e, f, true, false)
end, {"support": "sinelon"}]
