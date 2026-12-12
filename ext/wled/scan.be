# WLED scan() in wled00/FX.cpp, EUPL-1.2, see README.md.
return def (e, f, dual)
  var n = e.len
  if n <= 1 f.fill(e.col[0]) return end
  var cycle = 750 + (255 - e.sx) * 150
  var prog = int((e.now % cycle) * 65535.0 / cycle)
  var width = 1 + ((e.ix * n) >> 9)
  var i = ((prog * (n - width) * 2) >> 16) - (n - width)
  if i < 0 i = -i end
  if !e.o2 f.fill(e.col[1]) end
  var last = i + width - 1
  if dual
    var slot = e.col[2] ? 2 : 0
    var j = i
    while j <= last
      var p = n - 1 - j
      f.set(p, 0, e.cfp(p, slot))
      j += 1
    end
  end
  var j = i
  while j <= last f.set(j, 0, e.cfp(j, 0)) j += 1 end
end
