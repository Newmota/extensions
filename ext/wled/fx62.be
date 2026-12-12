# WLED "Oscillate" (ID 62), ported from mode_oscillate() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var n = e.len
  if e.call == 0 e.data = [[n/4, 1, 1], [n/4*3, 1, 2], [n/4*2, -1, 1]] end
  var it = e.now / (20 + 2 * (255 - e.sx)), width = n / (3 + e.ix / 8)
  var j = 0
  while j <= 2
    var osc = e.data[j]
    j += 1
    if it != e.step osc[0] += osc[1] * osc[2] end
    if osc[0] < 0
      osc[0] = 0 osc[1] = 1 osc[2] = 1 + int(e.sx > 100) + e.r16(2)
    elif osc[0] >= n - 1
      osc[0] = n - 1 osc[1] = -1 osc[2] = 1 + int(e.sx > 100) + e.r16(2)
    end
  end
  e.step = it
  var i = 0
  while i < n
    var c = 0
    var j = 0
    while j <= 2
      var p = e.data[j][0]
      if i >= p - width && i <= p + width
        c = c ? e.blend(c, e.col[j], 128) : e.col[j]
      end
      j += 1
    end
    f.set(i, 0, c)
    i += 1
  end
end, {}]
