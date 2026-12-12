# WLED "TV Simulator" (ID 116), ported from mode_tv_simulator() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  # Scene start and duration, hue, saturation and brightness, then color timing.
  if e.data == nil e.data = [0, 0, 0, 0, 0, 0, 0, 0, 0] end
  var d = e.data, speed = 1 + e.sx * 19 / 255, intensity = 10 + e.ix * 20 / 255
  var settings = (e.sx << 8) | e.ix
  if e.call == 0 || settings != e.aux1 || e.now - d[0] >= d[1] || e.now < d[0]
    e.aux1 = settings
    d[0] = e.now d[1] = 15000 * speed + e.r16(30000) * speed
    d[2] = e.r16(768) d[3] = 100 + e.r16(30 + intensity) d[4] = 200 + e.r16(40)
    d[6] = 0
  end
  var elapsed = e.now - d[5]
  if elapsed >= d[6] || elapsed < 0
    var hue = (d[2] + e.r16(8 * intensity) - 4 * intensity + 768) % 768
    var sat = d[3] - e.r16(2 * intensity), bri = d[4] - e.r16(100)
    var x = (((hue & 255) * sat >> 8) * bri) >> 8
    var s = ((256 - sat) * bri) >> 8
    # WLED's hue sextant table s, x + s, bri - x, s, x + s, read from offset hue >> 8.
    var k = hue >> 8, lo = x + s, hi = bri - x
    d[7] = d[8]
    d[8] = k == 0 ? (hi << 16) | (lo << 8) | s : k == 1 ? (s << 16) | (hi << 8) | lo : (lo << 16) | (s << 8) | hi
    d[5] = e.now d[6] = 250 + e.r16(2250)
    e.step = e.r16(10) < 3 ? 0 : e.r16(d[6])
    elapsed = 0
  end
  f.fill(elapsed < e.step ? e.blend(d[7], d[8], elapsed * 255 / e.step) : d[8])
end, {}]
