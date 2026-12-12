# WLED "Colorwaves" (ID 67), ported from mode_colorwaves() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  e.support(e, f, false)
end, {"pal": 26, "support": "pride"}]
