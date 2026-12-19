# WLED Freqmap, FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  var a = e.support(e), delay = (256 - e.sx)/32
  if delay <= 1 || !(e.call % delay) e.fade_out(f, e.sx) end
  var hue = a[19], c = e.blend(e.col[1], e.cfi(e.ix + hue, 0, 255), a[16])
  f.set(hue * (e.len - 1) / 255, 0, c)
end, {"support": "sound", "m12": 0}]
