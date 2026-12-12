# WLED "Solid Glitter" (ID 103), ported from mode_solid_glitter() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  f.fill(e.col[0])
  if e.ix > e.r8() f.set(e.r16(e.len), 0, e.col[2] ? e.col[2] : 0xFFFFFF) end
end, {"m12": 0}]
