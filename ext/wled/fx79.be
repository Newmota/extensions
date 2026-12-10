# WLED "Ripple" (ID 79), ported from mode_ripple() in wled00/FX.cpp of WLED,
# EUPL-1.2; see README.md. Returns [function(engine, frame), defaults].
# Ripple: data holds 4 bytes per ripple: state, colour, position (16 bit).
return [def (e, f)
  var n = e.len
  if n <= 1 f.fill(e.col[0]) return end
  if e.cx1 || e.o2 e.fade_out(f, 250) else f.fill(e.col[1]) end
  var maxr = 1 + (n >> 2)
  if maxr > 100 maxr = 100 end
  if e.data == nil || size(e.data) != maxr * 4 e.data = bytes() e.data.resize(maxr * 4) end
  var rp = e.data
  var decay = (e.sx >> 4) + 1
  for r: 0 .. maxr - 1
    var st = rp[r * 4]
    if st
      var origin = rp.get(r * 4 + 2, 2)
      var c = e.cfi(rp[r * 4 + 1], 255, 255)
      var prop = (st / decay - 1) * (e.sx + 1)
      if prop >= 0
        var pi = prop >> 8
        var pf = prop & 255
        var amp = st < 17 ? e.tri8((st - 1) * 8) : 255 - (st - 17) * 253 / 238
        var left = origin - pi - 1
        var right = origin + pi + 2
        for v: 0 .. 3
          var mag = (e.cubic8((pf >> 2) + v * 64) * (amp + 1)) >> 8
          var x = left + v
          if x >= 0 && x < n f.set(x, 0, e.blend(f.get(x, 0), c, mag)) end
          x = right - v
          if x >= 0 && x < n f.set(x, 0, e.blend(f.get(x, 0), c, mag)) end
        end
      end
      st += decay
      rp[r * 4] = st > 254 ? 0 : st
    elif e.r16(15100) <= e.ix
      rp[r * 4] = 1
      rp.set(r * 4 + 2, e.r16(n), 2)
      rp[r * 4 + 1] = e.r8()
    end
  end
  if e.cx1 >> 1 f.blur(e.cx1 >> 1) end
end, {"c1": 0}]
