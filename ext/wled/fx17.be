# WLED "Twinkle" (ID 17), ported from mode_twinkle() in wled00/FX.cpp of WLED,
# EUPL-1.2; see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  e.fade_out(f, 224)
  var it = e.now / (20 + (255 - e.sx) * 5)
  var n = e.len
  if it != e.step
    var maxon = 1 + e.ix * (n - 1) / 255
    if e.aux0 >= maxon e.aux0 = 0 e.aux1 = e.r8() << 8 | e.r8() end
    e.aux0 += 1
    e.step = it
  end
  var r = e.aux1
  var i = 0
  while i < e.aux0
    r = (r * 2053 + 13849) & 0xFFFF
    var j = (n * r) >> 16
    f.set(j, 0, e.cfp(j, 0))
    i += 1
  end
end, {}]
