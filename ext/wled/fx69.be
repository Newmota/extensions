# WLED "Fill Noise" (ID 69), ported from mode_fillnoise8() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  if e.call == 0 e.step = e.r8() << 16 | e.r8() << 8 | e.r8() end
  # Palette 0 is colour 1 whatever the noise.
  if e.pal == 0
    f.fill(e.col[0])
  else
    var i = 0, n = e.len, noise = e.support, t = e.step
    while i < n
      var x = i * n
      f.set(i, 0, e.cfi(noise(x, t + x), 0, 255))
      i += 1
    end
  end
  e.step += e.beatsin8(e.sx, 1, 6)
end, {"support": "noise"}]
