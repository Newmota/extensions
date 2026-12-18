# WLED "Perlin Move" (ID 147), ported from mode_perlinmove() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  if e.len <= 1 f.fill(e.col[0]) return end
  e.fade_out(f, 255 - e.cx1)
  # WLED's uint32 now * 128 / d: the product wraps at 2^32, the quotient stays below 2^31.
  var d = 260 - e.sx, a = e.now & 0x1FFFFFF, t = a / d * 128 + a % d * 128 / d
  var i = 0, perlin = e.support
  while i <= e.ix / 16
    var noise = perlin(t + i * 15000, t, nil, true)
    var p = (noise - 12800) * (e.len - 1) / 36352
    if p >= 0 && p < e.len f.set(p, 0, e.cfi(p % 255, 0, 255)) end
    i += 1
  end
end, {"support": "noise"}]
