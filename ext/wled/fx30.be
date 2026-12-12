# WLED "Chase Rainbow" (ID 30), ported from mode_chase_rainbow() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  e.support(e, f)
end, {"support": "chase"}]
