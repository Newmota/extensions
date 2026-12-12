# WLED "Fire Flicker" (ID 45), ported from mode_fire_flicker() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var it = e.now / (40 + 255 - e.sx)
  if e.call && it == e.step return end
  var c = e.col[0], r = c >> 16, g = (c >> 8) & 255, b = c & 255
  var peak = r > g ? r : g
  if b > peak peak = b end
  var lum = (e.pal == 0 ? peak : 255) / ((256 - e.ix) / 16 + 1)
  var i = 0
  while i < e.len
    var flicker = e.r16(lum)
    if e.pal == 0
      f.set(i, 0, ((r > flicker ? r - flicker : 0) << 16) |
                  ((g > flicker ? g - flicker : 0) << 8) | (b > flicker ? b - flicker : 0))
    else
      f.set(i, 0, e.cfi(i * 255 / e.len, 0, 255 - flicker))
    end
    i += 1
  end
  e.step = it
end, {}]
