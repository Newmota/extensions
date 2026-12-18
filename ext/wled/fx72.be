# WLED "Noise 3" (ID 72), ported from mode_noise16_3() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  e.step += 1 + e.sx
  var i = 0, noise = e.support, t = e.step * 8
  while i < e.len
    var n = (noise((i + 4223) * 800, (i + 1234) * 800, t, true) >> 8) & 255
    f.set(i, 0, e.cfi(e.sin8(n * 3), 0, n))
    i += 1
  end
end, {"pal": 35, "support": "noise"}]
