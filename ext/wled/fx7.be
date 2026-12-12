# WLED "Dynamic" (ID 7), ported from mode_dynamic() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  e.support(e, f, e.o1)
end, {"support": "dynamic"}]
