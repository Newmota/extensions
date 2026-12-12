# WLED "Strobe Rainbow" (ID 24), ported from mode_strobe_rainbow() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  e.support(e, f, true, true)
end, {"support": "blink"}]
