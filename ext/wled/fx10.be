# WLED "Scan" (ID 10), ported from mode_scan() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  e.support(e, f, false)
end, {"support": "scan"}]
