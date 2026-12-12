# WLED Ghost Rider, Stepko and Blaz Kristan, FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  var w = f.width(), h = f.height(), xmax = (w - 1) * 10, ymax = (h - 1) * 10
  if !e.call
    var x = w / 2 * 10, y = h / 2 * 10
    e.data = [[x, y, e.r16(360), e.r16(20) - 10]]
    for i: 0 .. math.min(w + h, 64) - 1 e.data.push([x, y + i, 0, 2 * i]) end
  elif e.now >= e.step && e.now - e.step < 1024 / (w + h) return end
  e.step = e.now
  f.fade((e.sx >> 2) + 65)
  var p = e.data[0]
  e.support(e, f, p[0] * 256 / 10, p[1] * 256 / 10, 0xFFFFFF)
  p[0] = int(p[0] + 5 * math.sin(math.rad(p[2])))
  p[1] = int(p[1] + 5 * math.cos(math.rad(p[2])))
  p[2] = (p[2] + p[3]) % 360
  if p[0] < 0 p[0] = xmax elif p[0] > xmax p[0] = 0 end
  if p[1] < 0 p[1] = ymax elif p[1] > ymax p[1] = 0 end
  var i = 1, count = size(e.data)
  while i < count
    var s = e.data[i]
    s[3] += 5 + e.r16(15)
    if s[3] >= 255 || s[0] <= 0 || s[0] >= xmax || s[1] <= 0 || s[1] >= ymax
      s[0] = p[0] s[1] = p[1] s[2] = p[2] + e.r16(20) - 10 s[3] = 0
    else
      s[0] = int(s[0] - 7 * math.sin(math.rad(s[2])))
      s[1] = int(s[1] - 7 * math.cos(math.rad(s[2])))
    end
    e.support(e, f, s[0] * 256 / 10, s[1] * 256 / 10, pixmat.color(e.palb, -s[3] & 255))
    i += 1
  end
  f.blur(e.ix >> 3)
end, {"only2d": true, "support": "wu"}]
