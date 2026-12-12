# WLED "Solid Pattern Tri" (ID 84), ported from mode_tri_static_pattern() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var width = (e.ix >> 5) + 1
  var i = 0
  while i < e.len f.set(i, 0, e.col[(i / width) % 3]) i += 1 end
end, {"pal": 0}]
