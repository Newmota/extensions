# WLED "Twinklefox" (ID 80), ported from mode_twinklefox() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  e.support(e, f, false)
end, {"support": "twinklefox"}]
