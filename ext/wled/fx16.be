# WLED "Saw" (ID 16), ported from mode_saw() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var scale = e.ix >> 2, t = (e.now * e.sx) >> 9
  var i = 0
  while i < e.len
    var a = (i * scale - t) & 255
    a = a < 16 ? 192 + a * 8 : 64 + (a - 16) * 128 / 239
    f.set(i, 0, e.blend(e.col[1], e.cfp(i, 0), e.sin8(255 - a)))
    i += 1
  end
end, {}]
