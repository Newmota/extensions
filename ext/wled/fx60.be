# WLED "Scanner Dual" (ID 60), ported from mode_dual_larson_scanner() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  e.support(e, f, true)
end, {"m12": 0, "c1": 0, "support": "larson"}]
