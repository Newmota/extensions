# WLED "Scanner" (ID 40), ported from mode_larson_scanner() in wled00/FX.cpp of WLED,
# EUPL-1.2; see README.md. Returns [function(engine, frame), defaults].
# Scanner (Larson): WLED keeps the pause end in step, or a frame count when slow.
return [def (e, f)
  var n = e.len
  if n <= 1 f.fill(e.col[0]) return end
  var speed = e.period * (96 - e.sx * 94 / 255)
  var px = n / speed
  e.fade_out(f, 255 - e.ix)
  var delay = e.cx1 * 25
  var remaining = e.step - e.now
  if remaining > 0 && remaining < delay return end
  var index = e.aux1 + px
  if px == 0
    var s = e.step
    e.step += 1
    if s < speed / n return end
    e.step = 0
    index += 1
  end
  if index > n
    e.aux0 = e.aux0 ? 0 : 1
    e.aux1 = 0
    e.step = (e.aux0 || e.o2) ? e.now + delay : 0
  else
    var i = e.aux1
    while i < index
      var j = e.aux0 ? i : n - 1 - i
      var c = e.cfp(j, 0)
      f.set(j, 0, c)
      if e.o1 f.set(n - 1 - j, 0, e.col[2] ? e.col[2] : c) end
      i += 1
    end
    e.aux1 = index
  end
end, {"c1": 0}]
