# WLED "Fire 2012" (ID 66), ported from mode_fire_2012() in wled00/FX.cpp of WLED,
# EUPL-1.2; see README.md. Returns [function(engine, frame), defaults].
# Fire 2012 by Mark Kriegsman: heat cells, palette (Fire by default) without blending above 240.
return [def (e, f)
  # Heat is in frame order so pixmat can colour it directly. In Bar mode
  # the base is the last row, and each column has its own ignition zone.
  var bars = e.width > 1 && e.height > 1 && e.mapping["m12"] == 1
  var cols = bars ? f.width() : 1
  var n = e.len / cols
  var stride = bars ? -cols : 1
  if n <= 1 f.fill(e.col[0]) return end
  if e.data == nil || e.data[1] != e.palb
    var h = bytes() h.resize(e.len)
    # The palette with everything above 240 at the colour of 240, as WLED's min(heat, 240).
    var p = e.palb
    var q = bytes()
    var k = 0
    while k < size(p) / 4
      if p[k * 4] < 240 q.add(p.get(k * 4, -4), -4) end
      k += 1
    end
    var top = pixmat.color(p, 240)
    q.add(240, 1) q.add(top, -3) q.add(255, 1) q.add(top, -3)
    e.data = [h, p, q]
  end
  var heat = e.data[0]
  var it = e.now >> 5
  var ign = n / 10 > 3 ? n / 10 : 3
  var fast = it != e.step
  var cmax = fast ? (((20 + e.sx / 3) * 16) / n) + 2 : 4
  if ign > n ign = n end
  var x = 0
  while x < cols
    var base = stride == 1 ? 0 : e.len - cols + x
    var i = 0, pos = base
    while i < n
      var t = heat[pos] - ((e.r8() * cmax) >> 8)
      var mt = i < ign ? (ign - i) / 4 + 16 : 0
      heat[pos] = t < mt ? mt : t
      i += 1
      pos += stride
    end
    if fast
      while i > 2
        pos -= stride
        heat[pos] = (heat[pos - stride] + (heat[pos - 2*stride] << 1)) / 3
        i -= 1
      end
      if e.r8() <= e.ix
        var y = (e.r8() * ign) >> 8
        var boost = (17 + e.cx3) * (ign - y / 2) / ign
        var lo = 96 + 2 * boost
        pos = base + y * stride
        var v = heat[pos] + lo + ((e.r8() * (207 + boost - lo)) >> 8)
        heat[pos] = v > 255 ? 255 : v
      end
    end
    x += 1
  end
  e.step = it
  f.palette(e.data[2], heat)
  if f.height() > 1
    var blur = e.cx2 >> 2
    if blur > 48 blur += blur - 48 end
    if blur >= 16
      f.blur(blur)
    elif e.cx2 > 1
      # WLED blurCols: no sideways spread at the low end of the slider.
      var b = f.buffer(), row = cols * e.bpp
      var keep = 255 - (e.cx2 >> 1)
      var j = 0
      while j < row
        var carry = 0, k = j
        while k < size(b)
          var part = b[k] * blur >> 8
          if k >= row b[k - row] += part end
          b[k] = (b[k] * keep >> 8) + carry
          carry = part
          k += row
        end
        j += 1
      end
    end
  end
end, {"bars": true, "m12": 1, "pal": 35, "sx": 64, "ix": 160, "c2": 128}]
