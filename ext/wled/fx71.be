# WLED "Noise 2" (ID 71), ported from mode_noise16_2() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  e.step += 1 + (e.sx >> 1)
  var x = e.step >> 6
  var i = 0, noise = e.support
  while i < e.len
    var n = (noise((i + x) * 1000, 0, 4223, true) >> 8) & 255
    f.set(i, 0, e.cfi(e.sin8(n * 3), 0, n))
    i += 1
  end
end, {"pal": 43, "support": "noise"}]
