# WLED "Wipe Random" (ID 4), ported from mode_color_wipe_random() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  e.support(e, f, false, true)
end, {"support": "wipe"}]
