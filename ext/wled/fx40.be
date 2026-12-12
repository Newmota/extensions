# WLED "Scanner" (ID 40), ported from mode_larson_scanner() in wled00/FX.cpp of WLED,
# EUPL-1.2; see README.md. Returns [function(engine, frame), defaults].
# Scanner (Larson): WLED keeps the pause end in step, or a frame count when slow.
return [def (e, f)
  e.support(e, f, e.o1)
end, {"c1": 0, "support": "larson"}]
