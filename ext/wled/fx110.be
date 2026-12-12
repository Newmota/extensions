# WLED "Flow" (ID 110), ported from mode_flow() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var n = e.len
  if n <= 1 f.fill(e.cfi(0, 255, 255)) return end
  var offset = e.sx == 0 ? 0 : ((e.now * ((e.sx >> 2) + 1)) >> 8)
  var zones = (e.ix * (n / 6)) >> 8
  zones += zones & 1
  if zones < 2 zones = 2 end
  var width = n / zones
  zones = (n + width - 1) / width + 2
  var start = (n - zones * width) / 2
  var i = 0
  while i < n
    var p = i - start, j = p % width
    var rev = (p / width) & 1
    if e.mapping["rev"] rev ^= 1 end
    if !rev j = width - 1 - j end
    f.set(i, 0, e.cfi(j * 255 / width - offset, 255, 255))
    i += 1
  end
end, {"m12": 1}]
