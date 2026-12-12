# WLED chase() in wled00/FX.cpp, EUPL-1.2, see README.md.
return def (e, f)
  var n = e.len, a = (((e.now * ((e.sx >> 2) + 1)) & 65535) * n) >> 16
  var c0 = e.col[0], c1 = e.col[1], c2 = e.col[2] ? e.col[2] : c0
  if e.fx == 28
    e.fillmap(f, 1)
  elif e.fx == 29
    if a < e.step e.aux1 = e.aux0 e.aux0 = e.next_hue(e.aux0) end
    f.fill(e.wheel(e.aux0))
    f.fill(e.wheel(e.aux1), a, 0, n - a, 1)
  elif e.fx == 30
    var spacing = n > 256 ? 1 : 256 / n
    f.fill(e.wheel(e.step * spacing + e.call))
    c2 = c0 c0 = c1
  else
    f.fill(c0)
    c2 = e.wheel(e.step * 256 / n + e.call)
    c0 = e.wheel(((e.step + 1) % n) * 256 / n + e.call)
  end
  e.step = a
  var w = 1 + ((e.ix * n) >> 10)
  var i = 0
  while i < w f.set((a + i) % n, 0, c2) i += 1 end
  i = w
  while i < 2 * w f.set((a + i) % n, 0, c0) i += 1 end
end
