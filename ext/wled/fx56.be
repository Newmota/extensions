# WLED "Tri Fade" (ID 56), ported from mode_tricolor_fade() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var phase = (((e.now * ((e.sx >> 3) + 1)) & 65535) * 768) >> 16
  var slot = phase >> 8, mix = phase & 255
  if slot == 0 f.fill(e.blend(e.col[0], e.col[1], mix)) return end
  var i = 0
  while i < e.len
    var c = e.cfp(i, 2)
    f.set(i, 0, slot == 1 ? e.blend(e.col[1], c, mix) : e.blend(c, e.col[0], mix))
    i += 1
  end
end, {}]
