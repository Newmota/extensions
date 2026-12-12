# WLED "Two Dots" (ID 50), ported from mode_two_dots() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var n = e.len
  if n <= 1 f.fill(e.col[0]) return end
  var dt = 1 + (e.period << 3) / n
  var offset = (e.now / (dt * 16 - e.sx * dt * 15 / 255)) % n
  var w = (n * (e.ix + 1)) >> 9
  if w == 0 w = 1 end
  if !e.o2 f.fill(e.col[2]) end
  var other = e.col[1] == e.col[2] ? e.col[0] : e.col[1]
  var i = 0
  while i < w
    f.set((offset + i) % n, 0, e.col[0])
    f.set((offset + i + n / 2) % n, 0, other)
    i += 1
  end
end, {}]
