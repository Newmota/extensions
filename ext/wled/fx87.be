# WLED "Glitter" (ID 87), ported from mode_glitter() in wled00/FX.cpp of WLED,
# EUPL-1.2; see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  if !e.o2
    var counter = e.sx ? ((e.now * ((e.sx >> 3) + 1)) & 0xFFFF) >> 8 : 0
    f.palette(e.rot(e.palb, -counter), e.ramp(e.sx ? 255 : 240))
  end
  if e.ix > e.r8() f.set(e.r16(e.len), 0, e.col[2] ? e.col[2] : 0xFFFFFF) end
end, {"pal": 11}]
