# WLED "Phased Noise" (ID 109), ported from mode_phased_noise() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  e.support(e, f, true)
end, {"support": "phased"}]
