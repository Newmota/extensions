# WLED "Running" (ID 15), ported from mode_running_lights() in wled00/FX.cpp of WLED,
# EUPL-1.2; see README.md. Returns [function(engine, frame), defaults].
# Running: a sine of colour 1 (or the palette) over colour 2.
return [def (e, f)
  var xs = e.ix >> 2
  var counter = ((e.now * e.sx) >> 9) & 255
  if e.pal == 0
    var key = [e.col[0], e.col[1]]
    if e.data == nil || e.data[0] != key[0] || e.data[1] != key[1]
      var b = bytes()
      for k: 0 .. 16
        var pos = k < 16 ? k * 16 : 255
        b.add(pos, 1) b.add(e.blend(e.col[1], e.col[0], e.sin8(pos)), -3)
      end
      e.data = [key[0], key[1], b]
    end
    f.palette(e.data[2], (-counter) & 255, xs)
  else
    var i = 0
    var n = e.len
    var c1 = e.col[1]
    while i < n
      f.set(i, 0, e.blend(c1, pixmat.color(e.palb, i * 255 / n), e.sin8(i * xs - counter)))
      i += 1
    end
  end
end, {}]
