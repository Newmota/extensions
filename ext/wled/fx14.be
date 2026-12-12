# WLED "Theater Rainbow" (ID 14), ported from mode_theater_chase_rainbow() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var w = 3 + (e.ix >> 4)
  var it = e.now / (50 + (255 - e.sx))
  if e.aux0 >= w e.aux0 = 0 end
  f.fill(e.col[1])
  var c = e.wheel(e.step)
  var i = e.aux0
  while i < e.len f.set(i, 0, c) i += w end
  if it != e.step e.aux0 = (e.aux0 + 1) % w e.step = it end
end, {}]
