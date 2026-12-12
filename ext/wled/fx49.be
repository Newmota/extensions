# WLED "Fairy" (ID 49), ported from mode_fairy() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var n = e.len, seed = 5100
  if e.ix == 0
    var i = 0
    while i < n
      seed = (seed * 2053 + 1384) & 65535
      f.set(i, 0, e.cfi(seed >> 8, 0, 255))
      i += 1
    end
    return
  end
  var distance = (255 - e.ix) / 28 + 1, count = n / distance + 1
  # Four bytes per light, then one weight byte per light of a zone.
  if e.data == nil || size(e.data) != count * 5
    e.data = bytes() e.data.resize(count * 5)
  end
  var now = e.now & 65535, data = e.data, zones = count / 6
  if zones == 0 zones = 1 end
  var per_zone = count / zones, weights = count * 4
  seed = 0
  var zone = 0
  while zone < zones
    var first = zone * per_zone, length = zone == zones - 1 ? count - first : per_zone
    var sum = 0
    var j = 0
    while j < length
      var offset = (first + j) * 4
      var start = data.get(offset, 2), duration = data[offset + 2], on = data[offset + 3]
      var elapsed = (now - start) & 65535
      if elapsed > duration * 10
        on ^= 1
        duration = on ? 12 + e.r16(12 + ((255 - e.sx) >> 2)) : 20 + e.r16(6 + ((255 - e.sx) >> 2))
        start = now
        if elapsed < 255
          start -= 255 - elapsed
          duration += 26 - elapsed / 10
          elapsed = 255 - elapsed
        else
          elapsed = 0
        end
        data.set(offset, start & 65535, 2)
        data[offset + 2] = duration data[offset + 3] = on
      end
      if elapsed > 255 elapsed = 255 end
      var bri = on ? elapsed : 255 - elapsed
      data[weights + j] = bri sum += bri
      j += 1
    end
    var peak = 255 - ((sum / length * 92) >> 8)
    j = 0
    while j < length
      var p = (first + j) * distance
      var i = 0
      while i < distance && p + i < n
        seed = (seed * 2053 + 1384) & 65535
        var c = e.cfi(seed >> 8, 0, i == 0 ? 255 : peak)
        if i == 0 c = e.blend(e.col[1], c, data[weights + j] * peak / 255) end
        f.set(p + i, 0, c)
        i += 1
      end
      j += 1
    end
    zone += 1
  end
end, {}]
