# WLED "Chunchun" (ID 111), ported from mode_chunchun() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  if e.len <= 1 f.fill(e.col[0]) return end
  e.fade_out(f, 254)
  var phase = e.now * (6 + (e.sx >> 4)), birds = 2 + (e.len >> 3)
  var gap = (e.ix << 8) / birds
  var i = 0
  while i < birds
    phase -= gap
    var p = ((e.sin16(phase) + 32768) * e.len) >> 16
    f.set(p, 0, e.cfi(i * 255 / birds, 0, 255))
    i += 1
  end
end, {}]
