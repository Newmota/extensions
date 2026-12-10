# WLED "Blink" (ID 1), ported from mode_blink() in wled00/FX.cpp of WLED,
# EUPL-1.2; see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var cycle = (255 - e.sx) * 20
  var ontime = e.period + ((cycle * e.ix) >> 8)
  cycle += e.period * 2
  var it = e.now / cycle
  if it != e.step || e.now % cycle <= ontime e.fillmap(f, 0) else f.fill(e.col[1]) end
  e.step = it
end, {}]
