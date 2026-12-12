# WLED "Noise 4" (ID 73), ported from mode_noise16_4() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var t = ((e.now * e.sx) >> 7) & 0x1FFFFFF
  var i = 0
  while i < e.len
    f.set(i, 0, e.cfi(e.support(i << 12, t, nil, true), 0, 255))
    i += 1
  end
end, {"pal": 26, "support": "noise"}]
