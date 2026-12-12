# WLED "Meteor" (ID 76), ported from mode_meteor() in wled00/FX.cpp of WLED,
# EUPL-1.2; see README.md. Returns [function(engine, frame), defaults].
# Meteor (not the "Smooth" variant): random decaying trail behind 1 to 8 meteors.
return [def (e, f)
  var n = e.len
  if n <= 1 f.fill(e.col[0]) return end
  if e.data == nil || size(e.data) != n e.data = bytes() e.data.resize(n) end
  var trail = e.data
  var size_m = 1 + n / 20
  var num = 1 + (e.cx1 >> 5)
  if num > n num = n end
  var counter = e.now * (e.o2 ? (e.sx >> 4) + 1 : (e.sx >> 2) + 8)
  var start = ((counter * n) >> 16) & 0xFFFF
  var mx = (e.pal == 5 || !e.o1) ? 240 : 255
  var keep = 255 - e.ix
  var i = 0
  while i < n
    if e.r8() <= keep
      var t = (trail[i] * (1 + 128 + ((e.r8() * 127) >> 8))) >> 8
      trail[i] = t
      if e.o1
        f.set(i, 0, e.cfi(t, 255, (e.pal == 35 || e.pal == 36) ? 255 : t))
      else
        f.set(i, 0, e.cfi(i * mx / n, 0, t))
      end
    end
    i += 1
  end
  var m = 0
  while m < num
    var s = (start + m * n / num) % n
    var j = 0
    while j < size_m
      var x = (s + j) % n
      trail[x] = mx
      f.set(x, 0, e.o1 ? e.cfi(mx, 255, 255) : e.cfi(x * mx / n, 0, 255))
      j += 1
    end
    m += 1
  end
end, {"c1": 0, "c3": 1}]
