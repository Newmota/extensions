# WLED "Sparkle+" (ID 22), ported from mode_hyper_sparkle() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  e.support(e, f, true)
end, {"m12": 0, "support": "sparkle"}]
