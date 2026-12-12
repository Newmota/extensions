# WLED "Lightning" (ID 57), ported from mode_lightning() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var n = e.len
  if n <= 1 f.fill(e.col[0]) return end
  var start = e.r16(n), count = 1 + e.r16(n - start), bri = 255 / (1 + e.r16(2))
  if e.aux1 == 0
    e.aux1 = (4 + e.r16(e.ix / 20)) * 2
    bri = 52 e.aux0 = 200
  end
  if !e.o2 f.fill(e.col[1]) end
  if e.aux1 > 3 && !(e.aux1 & 1)
    var i = start
    while i < start + count f.set(i, 0, e.cfi(i * 255 / n, 0, bri)) i += 1 end
    e.aux1 -= 1
    e.step = e.now
  elif e.now - e.step > e.aux0
    e.aux1 -= 1
    if e.aux1 < 2 e.aux1 = 0 end
    e.aux0 = e.aux1 == 2 ? e.r16(255 - e.sx) * 100 : 50 + e.r16(100)
    e.step = e.now
  end
end, {}]
