# WLED "Multi Comet" (ID 59), ported from mode_multi_comet() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var it = e.now / (10 + 255 - e.sx)
  if it == e.step return end
  if e.data == nil e.data = [0,0,0,0,0,0,0,0] end
  e.fade_out(f, e.ix / 2 + 128)
  var i = 0
  while i <= 7
    var p = e.data[i]
    if p < e.len
      f.set(p, 0, e.col[2] && !(i & 1) ? e.col[2] : e.cfp(p, 0))
      e.data[i] = p + 1
    elif e.r16(e.len) == 0
      e.data[i] = 0
    end
    i += 1
  end
  e.step = it
end, {}]
