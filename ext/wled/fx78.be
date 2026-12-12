# WLED "Railway" (ID 78), ported from mode_railway() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  if e.len <= 1 f.fill(e.col[0]) return end
  var duration = (256 - e.sx) * 40, ramp = (duration * e.ix) >> 8
  if e.step > duration e.step = 0 e.aux0 = !e.aux0 end
  var pos = ramp && e.step < ramp ? e.step * 255 / ramp : 255
  if e.aux0 pos = 255 - pos end
  var even = e.cfi(255 - pos, 255, 255), odd = e.cfi(pos, 255, 255)
  var i = 0
  while i < e.len f.set(i, 0, (i & 1) ? odd : even) i += 1 end
  e.step += e.period
end, {"pal": 3}]
