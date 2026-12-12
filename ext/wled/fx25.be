# WLED "Strobe Mega" (ID 25), ported from mode_multi_strobe() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  e.fillmap(f, 1)
  var delay = 50 + 20 * (255 - e.sx)
  var count = 2 * (e.ix / 10 + 1)
  if e.aux1 < count
    delay = 50
    if !(e.aux1 & 1) f.fill(e.col[0]) delay = 15 end
  end
  if e.now - e.step > delay
    e.aux1 = (e.aux1 + 1) % (count + 1)
    e.step = e.now
  end
end, {}]
