# WLED "Bouncing Balls" (ID 91), ported from mode_bouncing_balls() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var bars = f.height() > 1, n = bars ? f.height() : f.width()
  var width = bars ? f.width() : 1
  if n <= 1 f.fill(e.col[0]) return end
  var count = e.ix * 15 / 255 + 1
  # Cap total particle state on wide matrices, preserving at least one ball per column.
  var max_count = 512 / width
  if max_count > 16 max_count = 16 end
  if count > max_count count = max_count end
  if e.data == nil
    e.data = bytes() e.data.resize(width * max_count * 6)
    for i: 0 .. width * max_count - 1 e.data.set(i * 6, e.now, 4) end
  end
  if !e.o2 f.fill(e.col[2] ? 0 : e.col[1]) end
  var data = e.data, time_scale = 1000.0 * ((255 - e.sx) / 64 + 1)
  var x = 0
  while x < width
    var i = 0
    while i < count
      var offset = (x * max_count + i) * 6
      var elapsed = (e.now - data.get(offset, 4)) / time_scale
      var v = data.get(offset + 4, 2) / 4096.0
      var height = (-4.905 * elapsed + v) * elapsed
      if height <= 0.0 || elapsed < 0.0
        height = 0.0
        v *= 0.9 - i * 1.0 / (count * count)
        if v < 0.015 v = 0.44294469 * (5 + e.r16(6)) end
        data.set(offset, e.now, 4) data.set(offset + 4, int(v * 4096), 2)
      end
      if height <= 1.0
        var p = int(height * (n - 1) + 0.5)
        var c = e.pal ? e.wheel(i * (256 / (count > 8 ? count : 8))) : e.col[e.col[2] ? i % 3 : 0]
        f.set(bars ? x : p, bars ? n - 1 - p : 0, c)
      end
      i += 1
    end
    x += 1
  end
end, {"m12": 1, "bars": true}]
