# WLED "Noise 1" (ID 70), ported from mode_noise16_1() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  e.step += 1 + e.sx / 16
  var x = e.beatsin8(11, 0, 255), y = e.step / 42
  var i = 0
  while i < e.len
    var n = (e.support((i + x) * 320, (i + y) * 320, e.step, true) >> 8) & 255
    f.set(i, 0, e.cfi(e.sin8(n * 3), 0, 255))
    i += 1
  end
end, {"pal": 20, "support": "noise"}]
