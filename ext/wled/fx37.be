# WLED "Chase 2" (ID 37), ported from mode_running_color() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var w = 1 + (e.ix >> 4), cycle = w * 2
  var it = e.now / (50 + (255 - e.sx))
  e.fillmap(f, 0)
  var i = 0
  while i < e.len
    var p = (i - e.aux0) % cycle
    if p < 0 p += cycle end
    if p >= w f.set(i, 0, e.col[1]) end
    i += 1
  end
  if it != e.step e.aux0 = (e.aux0 + 1) % cycle e.step = it end
end, {}]
