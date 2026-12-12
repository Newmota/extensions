# WLED "Android" (ID 27), ported from mode_android() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var n = e.len, width = e.aux1 >> 1, shrinking = e.aux1 & 1
  if e.now - e.step >= 3 + 8 * (255 - e.sx) / n
    e.step = e.now
    if width > e.ix * n / 255 shrinking = 1 elif width < 2 shrinking = 0 end
    if shrinking
      e.aux0 += 1
      if e.aux0 >= n e.aux0 = 0 end
      if e.data != 1 width -= 1 end
    elif e.data == 1
      e.aux0 = (e.aux0 + 1) % n
    else
      width += 1
    end
    e.aux1 = width << 1 | shrinking
    e.data = e.data == nil ? 1 : (e.data + 1) % 3
  end
  e.fillmap(f, 1)
  var stop = (e.aux0 + width) % n
  if e.aux0 < stop
    f.fill(e.col[0], e.aux0, 0, stop - e.aux0, 1)
  else
    f.fill(e.col[0], e.aux0, 0, n - e.aux0, 1)
    if stop > 0 f.fill(e.col[0], 0, 0, stop, 1) end
  end
end, {"m12": 1}]
