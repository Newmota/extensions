# WLED "Sinelon" (ID 92), ported from mode_sinelon() in wled00/FX.cpp of WLED,
# EUPL-1.2; see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var n = e.len
  if n <= 1 f.fill(e.col[0]) return end
  e.fade_out(f, e.ix)
  var pos = e.beatsin16(e.sx / 10, 0, n - 1)
  if e.call == 0 e.aux0 = pos end
  var c = e.cfp(pos, 0)
  f.set(pos, 0, c)
  if e.aux0 < pos f.fill(c, e.aux0, 0, pos - e.aux0, 1)
  elif e.aux0 > pos f.fill(c, pos + 1, 0, e.aux0 - pos, 1)
  end
  e.aux0 = pos
end, {}]
