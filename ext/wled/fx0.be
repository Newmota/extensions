# WLED "Solid" (ID 0), ported from mode_static() in wled00/FX.cpp of WLED,
# EUPL-1.2; see README.md. Returns [function(engine, frame), defaults].
return [def (e, f) f.fill(e.col[0]) end, {}]
