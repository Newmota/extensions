# WLED "Colorloop" (ID 8), ported from mode_rainbow() in wled00/FX.cpp of WLED,
# EUPL-1.2; see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var c = e.wheel(((e.now * ((e.sx >> 2) + 2)) & 0xFFFF) >> 8)
  if e.ix < 128 c = e.blend(c, 0xFFFFFF, 128 - e.ix) end
  f.fill(c)
end, {}]
