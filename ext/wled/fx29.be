# WLED "Chase Random" (ID 29), ported from mode_chase_random() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  e.support(e, f)
end, {"support": "chase"}]
