# WLED "Lighthouse" (ID 41), ported from mode_comet() in wled00/FX.cpp of WLED,
# EUPL-1.2; see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var n = e.len
  if n <= 1 f.fill(e.col[0]) return end
  var index = (((e.now * ((e.sx >> 2) + 1)) & 0xFFFF) * n) >> 16
  if e.call == 0 e.aux0 = index end
  e.fade_out(f, e.ix)
  f.set(index, 0, e.cfp(index, 0))
  var i = 0
  if index > e.aux0 i = e.aux0
  elif index < e.aux0 && index < 10 i = 0
  else i = index
  end
  while i < index f.set(i, 0, e.cfp(i, 0)) i += 1 end
  e.aux0 = index
end, {}]
