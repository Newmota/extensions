# WLED "Sparkle" (ID 20), ported from mode_sparkle() in wled00/FX.cpp of WLED,
# EUPL-1.2; see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  if !e.o2 e.fillmap(f, 1) end
  var it = e.now / (10 + (255 - e.sx) * 2)
  if it != e.step e.aux0 = e.r16(e.len) e.step = it end
  f.set(e.aux0, 0, e.col[0])
end, {}]
