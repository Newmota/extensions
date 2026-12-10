# WLED "Wipe" (ID 3), ported from mode_color_wipe() in wled00/FX.cpp of WLED,
# EUPL-1.2; see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var n = e.len
  if n <= 1 f.fill(e.col[0]) return end
  var cycle = 750 + (255 - e.sx) * 150
  var prog = int((e.now % cycle) * 65535.0 / cycle)
  var back = prog > 32767
  if back prog -= 32767 end
  var led = (prog * n) >> 15
  var rem = (((prog * n) * 2) & 0xFFFF) / (e.ix + 1)
  if rem > 255 rem = 255 end
  e.fillmap(f, 0)
  var c1 = e.col[1]
  if led >= n return end
  var c0 = e.cfp(led, 0)
  if back
    f.fill(c1, 0, 0, led, 1)
    f.set(led, 0, e.blend(c0, c1, rem))
  else
    f.fill(c1, led, 0, n - led, 1)
    f.set(led, 0, e.blend(c1, c0, rem))
  end
end, {}]
