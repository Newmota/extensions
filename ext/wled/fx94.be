# WLED "Sinelon Rainbow" (ID 94), ported from mode_sinelon_rainbow() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  e.support(e, f, false, true)
end, {"support": "sinelon"}]
