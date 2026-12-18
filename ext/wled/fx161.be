# WLED "Shimmer" (ID 161), ported from mode_shimmer() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var radius = ((e.cx1 * e.len) >> 7) + 1
  var distance = (e.len + 2 * radius) << 8
  var speed = (distance << 5) / (200 + (255 - e.sx) * 80)
  var settings = (e.ix << 8) | e.cx1, pos = e.step
  if e.call == 0 || settings != e.aux1
    pos = -(radius << 8)
    e.step = pos e.aux0 = 0 e.aux1 = settings e.data = e.now
  end
  if e.sx
    var delta = (e.now - e.data) & 127
    e.data = e.now
    if e.aux0 > 0
      e.aux0 -= delta
    else
      pos += 1 + ((speed * delta) >> 5)
      if pos > ((e.len + radius) << 8)
        e.aux0 = e.ix * 236
        if e.o3 e.aux0 = int(e.r8() * (e.aux0 + 1000) / 256.0) end
        pos = -(radius << 8)
      end
      e.step = pos
    end
    if e.o2 pos = (e.len << 8) - pos end
  else
    pos = e.len << 7
  end
  var i = 0, noise = e.support
  while i < e.len
    var d = pos - (i << 8)
    if d < 0 d = -d end
    var color = e.col[1]
    if d < (radius << 8)
      var idx = i * 255 / e.len, bri = 255
      if e.cx2
        var phase = (e.now * e.cx3) << 5
        bri = e.o1 ? (e.sin16((i * e.cx2 << 6) + phase) >> 8) + 128 :
                     (noise(i * e.cx2 << 7, phase, nil, true) >> 8) & 255
      end
      color = e.blend(e.cfi(idx, 0, bri), e.col[1], d / radius)
    end
    f.set(i, 0, color)
    i += 1
  end
end, {"pal": 15, "sx": 220, "ix": 10, "c2": 0, "c3": 0, "support": "noise"}]
