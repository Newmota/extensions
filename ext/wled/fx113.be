# WLED "Washing Machine" (ID 113), ported from mode_washing_machine() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var t = (e.now >> 7) & 255, direction = 127
  if t > 127 t -= 127 direction = -127 end
  var speed = 0
  if t < 15 speed = t * direction / 15
  elif t < 75 speed = direction
  elif t < 90 speed = (90 - t) * direction / 15
  end
  e.step = (e.step + speed * 2048 / (512 - e.sx)) & 32767
  var factor = (e.ix / 25 + 1) * 255
  var i = 0
  while i < e.len
    var index = e.sin8(factor * i / e.len + (e.step >> 7))
    f.set(i, 0, e.cfi(index, 3, 255))
    i += 1
  end
end, {}]
