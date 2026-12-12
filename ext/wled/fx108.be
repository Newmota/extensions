# WLED "Sine" (ID 108), ported from mode_sinewave() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var index = e.now / 32, freq = e.ix / 4
  e.step = (e.step + e.sx / 16) & 255
  var i = 0
  while i < e.len
    var bri = e.cubic8(i * freq + e.step)
    var color = e.cfi(int(i * index / 255.0), 0, 255)
    f.set(i, 0, e.blend(e.col[1], color, bri))
    i += 1
  end
end, {}]
