# WLED "Candle Multi" (ID 102), ported from mode_candle_multi() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  e.support(e, f, true)
end, {"sx": 96, "ix": 224, "pal": 0, "support": "candle"}]
