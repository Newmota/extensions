# WLED "Ripple" (ID 79), ported from mode_ripple() in wled00/FX.cpp of WLED,
# EUPL-1.2; see README.md. Returns [function(engine, frame), defaults].
# Ripple: data holds 4 bytes per ripple: state, colour, position (16 bit).
# Soft circle from WLED FX_2Dfcn.cpp. Sample one octant, then reflect it.
def circle(e, f, cx, cy, r, color)
  import math
  var x = 0, y = r, last = 0
  while x < y
    var yf = math.sqrt(r*r - x*x)
    var fade = int(255 * (math.ceil(yf) - yf))
    if last > fade y -= 1 end
    last = fade
    var i = 0
    while i <= 15
      var a = i >= 8 ? y - 1 : y
      var dx = (i & 4) ? a : x, dy = (i & 4) ? x : a
      var px = cx + ((i & 1) ? -dx : dx)
      var py = cy + ((i & 2) ? -dy : dy)
      var old = f.get(px, py)
      if old != nil f.set(px, py, e.blend(old, color, i >= 8 ? fade : 255 - fade)) end
      i += 1
    end
    x += 1
  end
end
return [def (e, f)
  var n = e.len
  if n <= 1 f.fill(e.col[0]) return end
  if e.fx == 99
    if !e.call e.aux0 = e.r8() e.aux1 = e.r8() end
    if e.aux0 == e.aux1 e.aux1 = e.r8()
    else e.aux0 += e.aux1 > e.aux0 ? 1 : -1 end
    f.fill(e.blend(e.wheel(e.aux0), 0, 235))
  elif e.cx1 || e.o2 e.fade_out(f, 250) else f.fill(e.col[1]) end
  var w = f.width(), matrix = f.height() > 1
  var maxr = 1 + (n >> 2)
  if maxr > 100 maxr = 100 end
  if e.data == nil || size(e.data) != maxr * 4 e.data = bytes() e.data.resize(maxr * 4) end
  var rp = e.data
  var decay = (e.sx >> 4) + 1
  var r = 0
  while r < maxr
    var st = rp[r * 4]
    if st
      var origin = rp.get(r * 4 + 2, 2)
      var c = e.cfi(rp[r * 4 + 1], 255, 255)
      var prop = (st / decay - 1) * (e.sx + 1)
      if prop >= 0
        var pi = prop >> 8
        var pf = prop & 255
        var amp = st < 17 ? e.tri8((st - 1) * 8) : 255 - (st - 17) * 253 / 238
        if matrix
          var radius = pi >> 1
          if radius > 0
            var x = origin % w, y = origin / w
            var old = f.get(x + radius, y)
            var mag = e.sin8(pf >> 2) * (amp + 1) >> 8
            circle(e, f, x, y, radius, e.blend(old == nil ? 0 : old, c, mag))
          end
        else
          var left = origin - pi - 1
          var right = origin + pi + 2
          var v = 0
          while v <= 3
            var mag = (e.cubic8((pf >> 2) + v * 64) * (amp + 1)) >> 8
            var x = left + v
            if x >= 0 && x < n f.set(x, 0, e.blend(f.get(x, 0), c, mag)) end
            x = right - v
            if x >= 0 && x < n f.set(x, 0, e.blend(f.get(x, 0), c, mag)) end
            v += 1
          end
        end
      end
      st += decay
      rp[r * 4] = st > 254 ? 0 : st
    elif e.r16(15100) <= (matrix ? e.ix >> 3 : e.ix)
      rp[r * 4] = 1
      rp.set(r * 4 + 2, e.r16(n), 2)
      rp[r * 4 + 1] = e.r8()
    end
    r += 1
  end
  if e.fx == 79 && e.cx1 >> 1 f.blur(e.cx1 >> 1) end
end, {"xy": true, "c1": 0}]
