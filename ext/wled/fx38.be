# WLED "Aurora" (ID 38), ported from mode_aurora() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var n = e.len, count = 2 + e.ix * 18 / 255
  if e.data == nil || size(e.data) != count
    e.data = []
    for j: 1 .. count e.data.push([0.0, 0, 0, 0, 0.0, 0, 0]) end
  end
  var back = int(bool(e.col[0])) + int(bool(e.col[1])) + int(bool(e.col[2]))
  # WLED's gamma8inv() of the backlight only cancels its output gamma.
  f.fill(back * 0x010101)
  var w = 0
  while w < count
    var wave = e.data[w]
    w += 1
    # Center, age, lifetime, radius, velocity, opacity, color.
    wave[0] += wave[4] * e.sx
    wave[1] += 1
    var radius = wave[3]
    if wave[1] > wave[2] || wave[0] < -radius || wave[0] > n + radius
      wave[0] = e.r16(101) * n / 100.0
      wave[1] = 0 wave[2] = 500 + e.r16(1001)
      radius = 1 + n / 20 + e.r16(n / 6 - n / 20)
      wave[3] = radius
      wave[4] = (10 + e.r16(21)) * 0.0002352941 * ((e.r8() & 1) ? 1 : -1)
      wave[5] = 60 + e.r16(40)
      wave[6] = e.cfi(e.r8(), e.r16(3), 255)
    end
    var center = wave[0], age = wave[1], ttl = wave[2]
    var amplitude = (age < ttl / 2 ? age : ttl - age) * 5.1 * wave[5] / ttl
    var lo = int(center - radius), hi = int(center + radius)
    if lo < 0 lo = 0 end
    if hi >= n hi = n - 1 end
    while lo <= hi
      var d = center - lo
      if d < 0 d = -d end
      var bri = int(amplitude * (radius - d) / radius)
      if bri > 0 e.add_xy(f, lo, 0, e.blend(0, wave[6], bri)) end
      lo += 1
    end
  end
end, {"sx": 24, "pal": 50}]
