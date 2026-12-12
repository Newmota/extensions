# WLED "Fairytwinkle" (ID 51), ported from mode_fairytwinkle() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
var g8                                     # WLED's gamma8() table
return [def (e, f)
  if g8 == nil g8 = compile(e.PKG + "gamma.be", "file", true)() end
  var n = e.len
  if e.data == nil e.data = bytes() e.data.resize(n * 4) end
  var now = e.now & 65535, rise = 400 + (255 - e.sx) * 3, seed = 5100
  var maximum = rise / 100 + ((255 - e.ix) >> 2) + 13 + ((255 - e.ix) >> 1)
  var i = 0
  while i < n
    var offset = i * 4, data = e.data
    var duration = data[offset + 2], on = data[offset + 3]
    var elapsed = (now - data.get(offset, 2)) & 65535
    if elapsed > duration * 100 || duration == 0
      var start = now
      elapsed = 0
      on ^= 1
      var window = 12 + ((255 - e.ix) >> 1)
      if duration == 0
        start -= rise elapsed = rise
        duration = rise / 100 + e.r16(window) + 5
      elif on
        duration = rise / 100 + ((255 - e.ix) >> 2) + e.r16(window) + 1
      else
        duration = rise / 100 + e.r16(3 + ((255 - e.sx) >> 6)) + 1
      end
      data.set(offset, start & 65535, 2) data[offset + 3] = on
    end
    if on && duration > maximum duration = maximum end
    data[offset + 2] = duration
    var bri = g8[255 - (elapsed >= rise ? rise : elapsed) * 255 / rise]
    if on bri = 255 - bri end
    # WLED's output gamma applies to this in-effect gamma8() fade once more; Newmota sends
    # colours without gamma, so apply it here to give the same fade on the LEDs.
    bri = g8[bri]
    var last = seed, diff = 0
    while diff < 16384 && diff > -16384
      seed = (seed * 2053 + 1384) & 65535
      diff = seed - last
    end
    f.set(i, 0, e.blend(e.col[1], e.cfi(seed >> 8, 0, 255), bri))
    i += 1
  end
end, {"m12": 0}]
