# WLED "Stream" (ID 39), ported from mode_running_random() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var it = e.now / (25 + 3 * (255 - e.sx))
  if e.call == 0 e.aux0 = (e.r8() << 8) | e.r8() end
  var width = ((255 - e.ix) >> 4) + 1, r = e.aux0
  var zone = it % width, new_zone = zone == 0 && (it & 65535) != e.aux1
  var i = e.len - 1
  while i >= 0
    if new_zone || zone >= width
      var old = r >> 8, diff = 0
      while diff > -42 && diff < 42
        r = (r * 2053 + 13849) & 65535
        diff = (r >> 8) - old
      end
      if new_zone e.aux0 = r new_zone = false end
      zone = 0
    end
    f.set(i, 0, e.wheel(r >> 8))
    zone += 1 i -= 1
  end
  e.aux1 = it & 65535
end, {}]
