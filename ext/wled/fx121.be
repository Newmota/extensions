# WLED Blobs, Stepko and Blaz Kristan, FX.cpp, EUPL-1.2, see README.md.
def speed(e, n)
  return (3 + (n > 3 ? e.r16(n - 3) : 0)) / (256.0 - e.sx)
end
def move(e, p, k, n)
  var x = p[k], v = p[k + 2], r = p[4]
  if x + r >= n - 1 x += v * ((n - 1 - x) / r + 0.005)
  elif x <= r x += v * (x / r + 0.005)
  else x += v end
  if x < 0.01 x = 0.01 p[k + 2] = speed(e, n)
  elif x > n - 1.01 x = n - 1.01 p[k + 2] = -speed(e, n) end
  p[k] = x
end
return [def (e, f)
  import math
  var w = f.width(), h = f.height()
  if !e.call
    e.data = []
    for i: 1 .. 8
      e.data.push([e.r16(w - 1), e.r16(h - 1), speed(e, w), speed(e, h),
                   1.0 + e.r16(math.max(1, w / 4 - 1)), false, e.r8()])
    end
  end
  f.fade((e.cx2 >> 3) + 2)
  var change = e.now >= e.step || e.step - e.now > 2000
  if change e.step = e.now + 2000 end
  var i = 0
  while i <= e.ix >> 5
    var p = e.data[i], x = int(p[0] + 0.5), y = int(p[1] + 0.5)
    if change p[6] = (p[6] + 4) & 255 end
    var dr = math.max(math.abs(p[2]), math.abs(p[3])) * 0.05
    p[4] = math.max(0.1, p[4] + (p[5] ? dr : -dr))
    if p[4] < 1 p[5] = true elif p[4] >= math.min(w / 4.0, 2.0) p[5] = false end
    var c = e.cfi(p[6], 0, 255), r = p[4] > 1 ? int(p[4] + 0.5) : 0
    var j = -r
    while j <= r
      var dx = int(math.sqrt(r*r - j*j))
      f.fill(c, x - dx, y + j, 2 * dx + 1, 1)
      j += 1
    end
    move(e, p, 0, w) move(e, p, 1, h)
    i += 1
  end
  f.blur(e.cx1 >> 2)
end, {"only2d": true, "c1": 8}]
