# WLED "Sunrise" (ID 104), ported from mode_sunrise() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var n = e.len
  if n <= 1 f.fill(e.col[0]) return end
  if e.call == 0 || e.sx != e.aux0 e.step = e.now e.aux0 = e.sx end
  var stage = 65535
  if e.sx > 120
    var t = ((e.now >> 1) * (((e.sx - 120) >> 1) + 1)) & 65535
    stage = (t & 32768) ? (65535 - t) * 2 : t * 2
  elif e.sx
    var target = (e.sx > 60 ? e.sx - 60 : e.sx) * 60000
    var elapsed = e.now - e.step
    stage = elapsed >= target ? 65535 : int(elapsed * 65535.0 / target)
    if e.sx > 60 stage = 65535 - stage end
  end
  var i = 0
  while i <= n / 2
    var wave = (i * stage / n) * 2
    wave = (wave >> 8) + ((wave * e.ix) >> 15)
    var c = e.cfi(wave > 240 ? 240 : wave, 255, 255)
    f.set(i, 0, c) f.set(n - 1 - i, 0, c)
    i += 1
  end
end, {"pal": 35, "sx": 60}]
