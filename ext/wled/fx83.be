# WLED "Solid Pattern" (ID 83), ported from mode_static_pattern() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var on = 1 + e.sx, cycle = on + 1 + e.ix
  var i = 0
  while i < e.len
    f.set(i, 0, i % cycle < on ? e.cfp(i, 0) : e.col[1])
    i += 1
  end
end, {"pal": 0}]
