# WLED "Running Dual" (ID 52), ported from mode_running_dual() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var scale = e.ix >> 2, t = (e.now * e.sx) >> 9
  var i = 0
  while i < e.len
    var a = i * scale - t, b = (e.len - 1 - i) * scale - t
    var s = (a & 256) ? 0 : e.sin8(a + 192)
    var u = (b & 256) ? 0 : e.sin8(b + 192)
    var x = e.blend(e.col[1], e.cfp(i, 0), s)
    var y = e.blend(e.col[1], e.cfp(i, 2), u)
    f.set(i, 0, e.blend(x, y, 127))
    i += 1
  end
end, {}]
