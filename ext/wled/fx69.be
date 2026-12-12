# WLED "Fill Noise" (ID 69), ported from mode_fillnoise8() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  if e.call == 0 e.step = e.r8() << 16 | e.r8() << 8 | e.r8() end
  var i = 0
  while i < e.len
    var x = i * e.len
    f.set(i, 0, e.cfi(e.support(x, e.step + x), 0, 255))
    i += 1
  end
  e.step += e.beatsin8(e.sx, 1, 6)
end, {"support": "noise"}]
