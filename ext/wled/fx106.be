# WLED "Twinkleup" (ID 106), ported from mode_twinkleup() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  # WLED's uint32 16 * now / d wraps at 2^32; sin8 uses t mod 256, so reduce now mod 256 * d.
  var d = 256 - e.sx, seed = 535, t = (e.now & 0xFFFFFFF) % (d << 8) * 16 / d
  var i = 0
  while i < e.len
    seed = (seed * 2053 + 13849) & 65535
    var bri = e.sin8((seed >> 8) + t)
    seed = (seed * 2053 + 13849) & 65535
    if (seed >> 8) > e.ix bri = 0 end
    seed = (seed * 2053 + 13849) & 65535
    f.set(i, 0, e.blend(e.col[1], e.cfi((seed >> 8) + e.now / 100, 0, 255), bri))
    i += 1
  end
end, {"m12": 0}]
