# WLED phased_base() in wled00/FX.cpp, EUPL-1.2, see README.md.
return def (e, f, noisy)
  if noisy && e.data == nil e.data = compile(e.PKG + "noise.be", "file", true)() end
  e.step += e.sx / 32.0
  if e.step >= 512 e.step -= 512 end
  var index = e.now / 64, delta = e.len > 256 ? 1 : 256 / e.len
  var i = 0
  while i < e.len
    var mod = noisy ? e.data(i * 20) / 16 : 5
    if mod == 0 mod = 1 end
    var x = (i + 1) * 16 + int(e.step * (i % mod + 1) / 2)
    var b = e.cubic8(x) - (255 - e.ix)
    f.set(i, 0, e.blend(e.col[1], e.cfi(index, 0, 255), b > 0 ? b : 0))
    index += delta
    i += 1
  end
end
