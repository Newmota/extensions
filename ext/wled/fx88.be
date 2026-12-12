# WLED "Candle" (ID 88), ported from mode_candle() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  e.support(e, f, false)
end, {"sx": 96, "ix": 224, "pal": 0, "support": "candle"}]
