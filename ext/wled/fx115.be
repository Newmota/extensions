# WLED "Blends" (ID 115), ported from mode_blends() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var n = e.len, length = n > 255 ? 255 : n
  var shift = (e.now * ((e.sx >> 3) + 1)) >> 8
  var speed = 10 + e.ix * 118 / 255
  var i = 0
  while i < length
    var x = e.tri8((i + 1) * 16)
    var wave = x < 128 ? (x * x) >> 7 : 255 - (((255 - x) * (255 - x)) >> 7)
    var c = e.cfi(shift + wave + i * 3, 255, 255)
    f.set(i, 0, e.blend(f.get(i, 0), c, speed))
    i += 1
  end
  while i < n f.set(i, 0, f.get(i % length, 0)) i += 1 end
end, {}]
