# WLED spots_base() in wled00/FX.cpp, EUPL-1.2, see README.md.
return def (e, f, threshold)
  var n = e.len
  if n <= 1 f.fill(e.col[0]) return end
  if !e.o2 f.fill(e.col[1]) end
  var zones = 1 + ((e.ix * (n >> 2)) >> 8), width = n / zones
  var offset = (n - zones * width) >> 1
  var z = 0
  while z < zones
    var i = 0
    while i < width
      var wave = i * 65535 / width
      wave = (wave & 32768) ? (65535 - wave) * 2 : wave * 2
      if wave > threshold
        var p = offset + z * width + i
        var mix = (wave - threshold) * 255 / (65535 - threshold)
        f.set(p, 0, e.blend(e.col[1], e.cfp(p, 0), mix))
      end
      i += 1
    end
    z += 1
  end
end
