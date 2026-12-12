# WLED "Chase Flash" (ID 31), ported from mode_chase_flash() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  e.support(e, f, false)
end, {"support": "chase_flash"}]
