# WLED "Percent" (ID 98), ported from mode_percent() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var n = e.len, percent = e.ix > 200 ? 200 : e.ix
  var value = percent <= 100 ? percent : 200 - percent
  var goal = (n * value + 50) / 100, current = e.aux1
  f.fill(e.col[1])
  if current > 0
    var first = percent <= 100 ? 0 : n - current
    if e.o1
      f.fill(e.cfi(value * 255 / 100, 0, 255), first, 0, current, 1)
    else
      var i = first
      while i < first + current f.set(i, 0, e.cfp(i, 0)) i += 1 end
    end
  end
  var speed = e.sx == 255 ? 255 : 1 + ((e.sx * n) >> 11)
  if goal > current e.aux1 = goal - current < speed ? goal : current + speed
  elif goal < current e.aux1 = current - goal < speed ? goal : current - speed
  end
end, {}]
