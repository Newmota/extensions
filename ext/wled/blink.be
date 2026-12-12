# WLED blink() in wled00/FX.cpp, EUPL-1.2, see README.md.
return def (e, f, strobe, rainbow)
  var cycle = (255 - e.sx) * 20
  var ontime = e.period + (strobe ? 0 : (cycle * e.ix) >> 8)
  cycle += e.period * 2
  var it = e.now / cycle
  if it != e.step || e.now % cycle <= ontime
    if rainbow f.fill(e.wheel(e.call)) else e.fillmap(f, 0) end
  else
    f.fill(e.col[1])
  end
  e.step = it
end
