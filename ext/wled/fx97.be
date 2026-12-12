# WLED "Plasma" (ID 97), ported from mode_plasma() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  if e.call == 0 e.aux0 = e.r16(2) end
  var a = e.beatsin8(6 + e.aux0, -64, 64), b = e.beatsin8(7 + e.aux0, -64, 64)
  var x = 2 + 3 * (e.sx >> 5), y = 1 + 2 * (e.sx >> 5)
  var cutoff = e.beatsin8(7, 0, 128 - (e.ix >> 1))
  var i = 0
  while i < e.len
    var index = e.cubic8(i * x + a) / 2 + e.sin8(i * y + b + 64) / 2
    f.set(i, 0, e.cfi(index, 0, index > cutoff ? index - cutoff : 0))
    i += 1
  end
end, {}]
