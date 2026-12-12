# WLED "Colortwinkles" (ID 74), ported from mode_colortwinkle() in wled00/FX.cpp of WLED,
# EUPL-1.2; see README.md. Returns [function(engine, frame), defaults].
# Colortwinkles: all pixels fade down natively; the rising ones are kept as index, colour pairs.
return [def (e, f)
  if e.now - e.step < 23 return end
  e.step = e.now
  if e.data == nil e.data = [] end
  var up = 8 + (e.sx >> 2)
  f.fade(8 + (e.sx >> 3))
  var rising = e.data
  var k = size(rising) - 2
  while k >= 0
    var i = rising[k]
    var c = rising[k + 1]
    var r = (c >> 16) & 255 var g = (c >> 8) & 255 var b = c & 255
    r += r ? (r * up >> 8) + 1 : 0
    g += g ? (g * up >> 8) + 1 : 0
    b += b ? (b * up >> 8) + 1 : 0
    if r > 255 r = 255 end if g > 255 g = 255 end if b > 255 b = 255 end
    c = (r << 16) | (g << 8) | b
    f.set(i, 0, c)
    if r == 255 || g == 255 || b == 255 rising.remove(k + 1) rising.remove(k) else rising[k + 1] = c end
    k -= 2
  end
  var n = e.len
  var j = 0
  while j <= n / 50
    if e.r8() <= e.ix
      var t = 0
      while t <= 4
        var i = e.r16(n)
        if f.get(i, 0) == 0
          var c = pixmat.color(e.palb, e.r8(), 64)
          f.set(i, 0, c)
          rising.push(i) rising.push(c)
          break
        end
        t += 1
      end
    end
    j += 1
  end
end, {}]
