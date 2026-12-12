# WLED gradient_base() in wled00/FX.cpp, EUPL-1.2, see README.md.
return def (e, f, loading)
  var n = e.len
  if n <= 1 f.fill(e.col[0]) return end
  var pos = e.call == 0 ? 0 : ((((e.now * ((e.sx >> 2) + 1)) & 65535) * n) >> 16)
  var width = e.ix / 2
  var i = 0
  while i < n
    var d = pos - i
    if loading
      if d < 0 d += n end
    else
      if d < 0 d = -d end
      if d * 2 > n d = n - d end
    end
    var mix = d < width ? d * 255 / width : 255
    f.set(i, 0, e.blend(e.col[0], e.cfp(i, 1), mix))
    i += 1
  end
end
