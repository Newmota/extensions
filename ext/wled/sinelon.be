# WLED sinelon_base() in wled00/FX.cpp, EUPL-1.2, see README.md.
return def (e, f, dual, rainbow)
  var n = e.len
  if n <= 1 f.fill(e.col[0]) return end
  e.fade_out(f, e.ix)
  var p = e.beatsin16(e.sx / 10, 0, n - 1)
  if e.call == 0 e.aux0 = p end
  var a = e.aux0 < p ? e.aux0 : p, b = e.aux0 > p ? e.aux0 : p
  var c = rainbow ? e.wheel((p & 7) * 32) : e.cfp(p, 0)
  f.fill(c, a, 0, b - a + 1, 1)
  if dual
    var d = e.col[2] ? e.col[2] : c
    f.fill(d, n - 1 - b, 0, b - a + 1, 1)
  end
  e.aux0 = p
end
