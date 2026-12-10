# WLED "Fire 2012" (ID 66), ported from mode_fire_2012() in wled00/FX.cpp of WLED,
# EUPL-1.2; see README.md. Returns [function(engine, frame), defaults].
# Fire 2012 by Mark Kriegsman: heat cells, palette (Fire by default) without blending above 240.
return [def (e, f)
  var n = e.len
  if n <= 1 f.fill(e.col[0]) return end
  if e.data == nil || size(e.data[0]) != n || e.data[1] != e.palb
    var h = bytes() h.resize(n)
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
  var i = 0
  while i < n
    var t = heat[i] - ((e.r8() * cmax) >> 8)
    var mt = i < ign ? (ign - i) / 4 + 16 : 0
    heat[i] = t < mt ? mt : t
    i += 1
  end
  if fast
    var k = n - 1
    while k > 1 heat[k] = (heat[k - 1] + (heat[k - 2] << 1)) / 3 k -= 1 end
    if e.r8() <= e.ix
      var y = (e.r8() * ign) >> 8
      var boost = (17 + e.cx3) * (ign - y / 2) / ign
      var lo = 96 + 2 * boost
      var v = heat[y] + lo + ((e.r8() * (207 + boost - lo)) >> 8)
      heat[y] = v > 255 ? 255 : v
    end
    e.step = it
  end
  f.palette(e.data[2], heat)
end, {"pal": 35, "sx": 64, "ix": 160, "c2": 128}]
