# WLED "Wavesins" (ID 184), ported from mode_wavesins() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var i = 0
  while i < e.len
    var bri = e.sin8(e.now / 4 + i * e.ix)
    var index = e.beatsin8(e.sx, e.cx1, e.cx1 + e.cx2, i * (e.cx3 << 3))
    f.set(i, 0, e.cfi(index, 0, bri))
    i += 1
  end
end, {}]
