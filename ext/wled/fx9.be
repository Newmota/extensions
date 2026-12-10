# WLED "Rainbow" (ID 9), ported from mode_rainbow_cycle() in wled00/FX.cpp of WLED,
# EUPL-1.2; see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var counter = ((e.now * ((e.sx >> 2) + 2)) & 0xFFFF) >> 8
  f.palette(e.rot(e.wheelpal(), counter), e.ramp(16 << (e.ix / 29)))
end, {}]
