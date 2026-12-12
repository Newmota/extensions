# WLED "Stream 2" (ID 61), ported from mode_random_chase() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var it = e.now / (25 + 3 * (255 - e.sx)), n = e.len
  if e.call == 0 e.step = e.r8() << 16 | e.r8() << 8 | e.r8() e.aux0 = e.r8() << 8 | e.r8() end
  var color = e.step, seed = e.aux0
  var i = n - 1
  while i >= 0
    var c = 0, shift = 16
    while shift >= 0
      seed = (seed * 2053 + 13849) & 65535
      var channel = (color >> shift) & 255
      if ((seed >> 8) * 6) >> 8 == 0
        seed = (seed * 2053 + 13849) & 65535
        channel = seed >> 8
      end
      c |= channel << shift
      shift -= 8
    end
    color = c
    f.set(i, 0, color)
    if i == n - 1 && e.aux1 != (it & 65535) e.step = color e.aux0 = seed end
    i -= 1
  end
  e.aux1 = it & 65535
end, {}]
