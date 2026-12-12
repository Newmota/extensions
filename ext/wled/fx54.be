# WLED "Chase 3" (ID 54), ported from mode_tricolor_chase() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var w = 1 + (e.ix >> 4), n = e.len
  var pos = (e.now / (50 + 2 * (255 - e.sx))) % (w * 3)
  var i = 0
  while i < n
    var slot = ((pos + i) % (w * 3)) / w
    var c = slot == 2 ? e.cfp(i, 1) : e.col[slot == 0 ? 2 : 0]
    f.set(n - 1 - i, 0, c)
    i += 1
  end
end, {}]
