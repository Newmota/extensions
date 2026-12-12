# WLED "Heartbeat" (ID 100), ported from mode_heartbeat() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var ms = 60000 / (40 + (e.sx >> 3)), elapsed = e.now - e.step
  e.aux1 = e.aux1 * 2042 / (2048 + e.ix)
  if elapsed > ms
    e.aux1 = 65535 e.aux0 = 0 e.step = e.now
  elif elapsed > ms / 3 && !e.aux0
    e.aux1 = 65535 e.aux0 = 1
  end
  var i = 0
  while i < e.len f.set(i, 0, e.blend(e.col[1], e.cfp(i, 0), e.aux1 >> 8)) i += 1 end
end, {"m12": 1}]
