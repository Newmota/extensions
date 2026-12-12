# WLED "Chase Flash Rnd" (ID 32), ported from mode_chase_flash_random() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  if e.call == 0 e.data = 0 end
  e.support(e, f, true)
end, {"support": "chase_flash"}]
