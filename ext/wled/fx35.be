# WLED "Traffic Light" (ID 35), ported from mode_traffic_light() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var n = e.len
  if n <= 1 f.fill(e.col[0]) return end
  e.fillmap(f, 1)
  var state = e.aux0, delay = 500
  var i = 0
  while i + 2 < n
    if state < 2 f.set(i, 0, 0xFF0000) end
    # WLED's gamma32inv() of the amber in state 3 only cancels its output gamma.
    if state & 1 f.set(i + 1, 0, 0xEECC00) end
    if state == 2 f.set(i + 2, 0, 0x00FF00) end
    delay = 150 + (255 - e.sx) * ((state & 1) ? 20 : 100)
    i += 3
  end
  if e.now - e.step > delay
    e.aux0 = (state + 1) % 4
    if e.aux0 == 1 && e.ix > 140 e.aux0 = 2 end
    e.step = e.now
  end
end, {}]
