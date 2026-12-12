# WLED "Twinklecat" (ID 81), ported from mode_twinklecat() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  e.support(e, f, true)
end, {"support": "twinklefox"}]
