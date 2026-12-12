# WLED "Pride 2015" (ID 63), ported from mode_pride_2015() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  e.support(e, f, true)
end, {"support": "pride"}]
