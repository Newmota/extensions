# WLED "Gradient" (ID 46), ported from mode_gradient() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  e.support(e, f, false)
end, {"ix": 16, "support": "gradient"}]
