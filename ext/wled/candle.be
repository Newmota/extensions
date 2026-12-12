# WLED candle() in wled00/FX.cpp, EUPL-1.2, see README.md.
return def (e, f, multi)
  if e.call && e.now - e.aux0 < 24 && e.now >= e.aux0 return end
  e.aux0 = e.now
  var count = multi ? e.len : 1
  if e.data == nil e.data = bytes() e.data.resize(count * 3) end
  var data = e.data, random = e.ix >> 1
  var factor = e.sx > 252 ? 1 : (e.sx > 99 ? 2 : (e.sx > 49 ? 3 : 4))
  var i = 0
  while i < count
    var off = i * 3, value = data[off], target = data[off + 1], step = data[off + 2]
    if step == 0 value = 128 target = 130 + e.r16(4) step = 1 end
    var reached
    if target > value
      value += step
      reached = value >= target
      if value > 255 value = 255 end
    else
      value -= step
      reached = value <= target
      if value < 0 value = 0 end
    end
    if reached
      target = e.r16(random) + e.r16(random)
      if target < (random >> 1) target = (random >> 1) + e.r16(random) end
      target += 255 - e.ix
      step = (target > value ? target - value : value - target) >> factor
      if step == 0 step = 1 end
    end
    data[off] = value data[off + 1] = target data[off + 2] = step
    if multi f.set(i, 0, e.blend(e.col[1], e.cfp(i, 0), value))
    else
      var j = 0
      while j < e.len f.set(j, 0, e.blend(e.col[1], e.cfp(j, 0), value)) j += 1 end
    end
    i += 1
  end
end
