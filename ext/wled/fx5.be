# WLED "Random Colors" (ID 5), ported from mode_random_color() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var cycle = 200 + (255 - e.sx) * 50
  var it = e.now / cycle, duration = (cycle * e.ix) >> 8
  var mix = duration ? (e.now % cycle) * 255 / duration : 255
  if e.call == 0 e.aux0 = e.r8() e.step = -1 end
  if it != e.step
    e.aux1 = e.aux0
    e.aux0 = e.next_hue(e.aux0)
    e.step = it
  end
  f.fill(e.blend(e.wheel(e.aux1), e.wheel(e.aux0), mix > 255 ? 255 : mix))
end, {}]
