# WLED color_wipe() in wled00/FX.cpp, EUPL-1.2, see README.md.
return def (e, f, reverse, random)
  var n = e.len
  if n <= 1 f.fill(e.col[0]) return end
  var cycle = 750 + (255 - e.sx) * 150
  var prog = int((e.now % cycle) * 65535.0 / cycle)
  var back = prog > 32767
  if back
    prog -= 32767
    if e.step == 0 e.step = 1 end
  elif e.step == 2
    e.step = 3
  end
  if random
    if e.call == 0 e.aux0 = e.r8() e.step = 3 end
    if e.step == 1 e.aux1 = e.next_hue(e.aux0) e.step = 2 end
    if e.step == 3 e.aux0 = e.next_hue(e.aux1) e.step = 0 end
  end
  var edge = (prog * n) >> 15
  var mix = ((prog * n * 2) & 65535) / (e.ix + 1)
  if mix > 255 mix = 255 end
  var old = random ? e.wheel(e.aux0) : e.col[0]
  var next = random ? e.wheel(e.aux1) : e.col[1]
  if random f.fill(old) else e.fillmap(f, 0) end
  if back
    var i = reverse ? n - 1 - edge : edge
    var c = random ? old : e.cfp(i, 0)
    if edge > 0 f.fill(next, reverse ? n - edge : 0, 0, edge, 1) end
    if edge < n f.set(i, 0, e.blend(c, next, mix)) end
  else
    if edge < n
      var c = random ? old : e.cfp(edge, 0)
      f.fill(next, edge, 0, n - edge, 1)
      f.set(edge, 0, e.blend(next, c, mix))
    end
  end
end
