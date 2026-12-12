# WLED Fireworks 1D, mode_exploding_fireworks() in FX.cpp, EUPL-1.2, see README.md.
def draw(f, x, y, rows, c)
  if f.height() > 1 f.set(int(x), rows - int(y) - 1, c)
  else f.set(x ? rows - int(y) - 1 : int(y), 0, c) end
end
return [def (e, f)
  import math
  if e.len <= 1 f.fill(e.col[0]) return end
  var matrix = f.height() > 1, cols = matrix ? f.width() : 1, rows = matrix ? f.height() : e.len
  var gravity = (-0.0004 - e.sx / 800000.0) * rows
  e.fade_out(f, 252)
  if e.step > 0 e.step -= 1 return end
  if e.data == nil
    var x = matrix ? (cols > 5 ? 2 + e.r16(cols - 5) : e.r16(cols)) : int(e.ix > e.r8())
    var peak = ((75 + e.r16(180)) * (rows - 1)) >> 8
    e.data = [[x, 0, matrix ? (e.r16(9) - 4) / 64.0 : 0, math.sqrt(-2 * gravity * peak)]]
    e.aux0 = 255
  end
  # Each entry holds x, y, horizontal velocity, vertical velocity and (for sparks) hue.
  var d = e.data, flare = d[0]
  if size(d) == 1
    if flare[3] > 12 * gravity
      draw(f, flare[0], flare[1], rows, e.aux0 * 0x010101)
      if matrix flare[0] = math.max(0, math.min(cols - 1, flare[0] + flare[2])) end
      flare[1] = math.max(0, math.min(rows - 1, flare[1] + flare[3]))
      flare[3] += gravity
      e.aux0 = math.max(0, e.aux0 - 2)
      return
    end
    var n = math.min(128, math.max(4, int(flare[1]) + e.r16(4)))
    var i = 1
    while i < n
      var vx = matrix ? (e.r16(20001) / 10000.0 - 1) * flare[0] / cols : 0
      var vy = (e.r16(20001) / 10000.0 - 0.9) * (rows < 32 ? 0.5 : 1)
      d.push([flare[0], flare[1], vx, vy * flare[1] / rows * -gravity * 50, e.r8()])
      i += 1
    end
    e.aux0 = 345
    e.aux1 = gravity / 2
  end
  var p = e.aux0 - 4
  if p <= 0 e.data = nil e.step = 3 + e.r16(10) return end
  e.aux0 = p
  var i = 1, count = size(d)
  while i < count
    var s = d[i]
    s[0] += s[2] s[1] += s[3]
    if matrix s[2] += e.aux1 end
    s[3] += e.aux1
    if s[1] <= 0 || s[1] >= rows || (matrix && (s[0] < 0 || s[0] >= cols)) i += 1 continue end
    var c = e.cfi(s[4], 0, 255)
    if p > 300 c = e.blend(c, 0xFFFFFF, (p - 300) * 5)
    else
      c = e.blend(0, c, math.max(0, p - 45))
      var cool = (300 - p) >> 5
      c = (c & 0xFF0000) | (math.max(0, ((c >> 8) & 255) - cool) << 8) | math.max(0, (c & 255) - 2 * cool)
    end
    draw(f, s[0], s[1], rows, c)
    i += 1
  end
  e.aux1 *= 0.8
  if e.o3 f.blur(16) end
end, {"xy": true, "pal": 11}]
