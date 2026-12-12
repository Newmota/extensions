# WLED "Loading" (ID 47), ported from mode_loading() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  e.support(e, f, true)
end, {"ix": 16, "support": "gradient"}]
