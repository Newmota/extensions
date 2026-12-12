# WLED "Blink Rainbow" (ID 26), ported from mode_blink_rainbow() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  e.support(e, f, false, true)
end, {"support": "blink"}]
