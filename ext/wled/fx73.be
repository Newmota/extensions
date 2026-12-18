# WLED "Noise 4" (ID 73), ported from mode_noise16_4() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var t = ((e.now * e.sx) >> 7) & 0x1FFFFFF
  # Palette 0 is colour 1 whatever the noise.
  if e.pal == 0 f.fill(e.col[0]) return end
  var i = 0, noise = e.support
  while i < e.len
    f.set(i, 0, e.cfi(noise(i << 12, t, nil, true), 0, 255))
    i += 1
  end
end, {"pal": 26, "support": "noise"}]
