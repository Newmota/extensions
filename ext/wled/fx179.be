# WLED "Flow Stripe" (ID 179), ported from mode_FlowStripe() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  if e.len <= 1 f.fill(e.col[0]) return end
  var half = e.len * 10 / 13, hue = e.now / (e.sx + 1), time = e.now / (e.ix / 8 + 1)
  var i = 0
  while i < e.len
    var d = i - half
    if d < 0 d = -d end
    var c = e.sin8(d * 127 / half)
    c = e.sin8(c / 2 + time)
    f.set(i, 0, e.cfi(e.sin8(c + time / 8) + hue, 3, 255))
    i += 1
  end
end, {"pal": 11}]
