# WLED "Sparkle Dark" (ID 21), ported from mode_flash_sparkle() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  e.support(e, f, false)
end, {"m12": 0, "support": "sparkle"}]
