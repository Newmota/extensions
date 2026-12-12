# WLED "ICU" (ID 58), ported from mode_icu() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var n = e.len, gap = n / ((e.ix >> 3) + 2), pos = e.aux1
  if e.data == nil e.data = 0 end
  var state = e.data
  var c = e.cfi(pos * 255 / (n - gap), 0, 255)
  f.fill(e.o2 ? 0 : e.col[1])
  if state != 1
    f.set(pos, 0, c) f.set(pos + gap, 0, c)
    if state == 3 && pos != e.aux0
      pos += pos < e.aux0 ? 1 : -1
      f.set(pos, 0, c) f.set(pos + gap, 0, c)
    end
  end
  if e.now < e.step && e.step - e.now < 2000 return end
  if state == 0 && e.r16(6) == 0
    e.data = 1 e.step = e.now + 200
  elif state < 2
    e.data = 2 e.step = e.now + 500 + e.r16(1000)
  elif state == 2
    e.aux0 = e.r16(n - gap) e.data = 3 e.step = e.now
  else
    e.aux1 = pos
    e.step = e.now + 5 + 50 * (255 - e.sx) / n
    if e.aux0 == pos e.data = 0 e.step = e.now + 500 + e.r16(1000) end
  end
end, {}]
