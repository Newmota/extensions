# WLED "Dynamic Smooth" (ID 117), ported from mode_dynamic_smooth() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  e.support(e, f, true)
end, {"support": "dynamic"}]
