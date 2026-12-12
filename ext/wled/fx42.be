# WLED Fireworks, mode_fireworks() in FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  if e.len == 1 f.fill(e.col[0]) return end
  var w = f.width()
  if !e.call e.aux0 = e.len e.aux1 = e.len end
  e.fade_out(f, 128)
  if e.fx == 42
    # Keep the two newest sparks sharp across the blur.
    var x = e.aux0 % w, y = e.aux0 / w, a = e.aux1 % w, b = e.aux1 / w
    var c = f.get(x, y), d = f.get(a, b)
    f.blur(16)
    if c != nil f.set(x, y, c) end
    if d != nil f.set(a, b, d) end
  end
  var i = 1, sparks = math.max(1, w / 20)
  while i <= sparks
    if !e.r16(129 - (e.ix >> 1))
      e.aux1 = e.aux0
      e.aux0 = e.r16(e.len)
      f.set(e.aux0 % w, e.aux0 / w, e.cfi(e.r8(), 0, 255))
    end
    i += 1
  end
end, {"xy": true, "ix": 192, "pal": 11}]
