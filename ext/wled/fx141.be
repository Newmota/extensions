# WLED Freqpixels, FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  var a = e.support(e), delay = (256 - e.sx)/64
  if delay <= 1 || !(e.call % delay) e.fade_out(f, 1 + e.sx*e.sx*254/65535) end
  var hue = a[19], c = e.blend(e.col[1], e.cfi(e.ix + hue, 0, 255), a[16])
  for i: 0 .. e.ix / 32 f.set(e.r16(e.len), 0, c) end
end, {"support": "sound", "m12": 0}]
