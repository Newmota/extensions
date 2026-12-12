# WLED mode_chase_flash() and mode_chase_flash_random(), EUPL-1.2.
return def (e, f, random)
  var n = e.len
  if n <= 1 f.fill(e.col[0]) return end
  var pos = e.aux0, next = (pos + 1) % n, stage = e.aux1 % 9
  var advance = e.now >= e.step || e.step - e.now > 4000
  if random
    if pos > 0 f.fill(e.wheel(e.data), 0, 0, pos, 1) end
  else
    e.fillmap(f, 0)
  end
  var delay = random ? 1 + 10 * (255 - e.sx) / n : 10 + 30 * (255 - e.sx) / n
  if stage < 8
    if !(stage & 1)
      var c = e.col[random ? 0 : 1]
      f.set(pos, 0, c) f.set(next, 0, c)
      delay = 20
    else
      if random f.set(pos, 0, e.wheel(e.data)) f.set(next, 0, e.col[1]) end
      delay = 30
    end
  elif advance
    e.aux0 = next
    if random && next == 0 e.data = e.next_hue(e.data) end
  end
  if advance e.aux1 += 1 e.step = e.now + delay end
end
