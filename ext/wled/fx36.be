# WLED "Sweep Random" (ID 36), ported from mode_color_sweep_random() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  e.support(e, f, true, true)
end, {"support": "wipe"}]
