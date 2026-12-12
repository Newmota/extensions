# WLED Game Of Life, Ewoud Wijma and Brandon Butler, FX.cpp, EUPL-1.2, see README.md.
# One byte per cell: alive, oscillator snapshot, glider snapshot, pending toggle.
return [def (e, f)
  var w = f.width(), h = f.height(), n = e.len, bg = e.col[1]
  if e.step - e.now > 2000 e.step = 0 end
  if !e.aux0 && e.now >= e.step
    var a = h, b = w
    while b var t = a % b a = b b = t end
    e.aux1 = n / a * 4
    e.data = bytes()
    var i = 0
    while i < n
      var alive = !e.r16(3)
      e.data.add(int(alive), 1)
      f.set(i % w, i / w, alive ? e.cfi(e.r8(), 0, 255) : bg)
      i += 1
    end
    e.step = e.now + 1280
    e.aux0 = 1
    return
  end
  var cells = e.data
  var update = e.now - e.step >= 1000 / (1 + e.sx * 41 / 255)
  var fade = update ? 255 - e.cx1 * 251 / 255 : 2
  var same16 = true, sameGlider = true, empty = true, p0 = 0, p1 = 0, p2 = 0
  var birth = pixmat.color(e.palb, 128)
  var i = n
  while i
    i -= 1
    var x = i % w, y = i / w, v = cells[i], alive = v & 1
    if update
      if alive empty = false end
      if (v & 2) != alive * 2 same16 = false end
      if (v & 4) != alive * 4 sameGlider = false end
      if !(e.aux0 % 16) v = (v & ~2) | (alive << 1) end
      if !(e.aux0 % e.aux1) v = (v & ~4) | (alive << 2) end
      var count = 0, np = 0
      var dy = -1
      while dy <= 1
        var row = ((y + h + dy) % h) * w
        var dx = -1
        while dx <= 1
          if dx || dy
            var k = row + (x + w + dx) % w
            if cells[k] & 1
              count += 1
              if count <= 3 && !(cells[k] & 8)
                if np == 0 p0 = k elif np == 1 p1 = k else p2 = k end
                np += 1
              end
            end
          end
          dx += 1
        end
        dy += 1
      end
      if alive
        if count < 2 || count > 3 v |= 8 end
      else
        var mutate = e.o3 && !e.r16(128)
        if count == (mutate ? 2 : 3)
          v |= 8
          if np
            var r = e.r16(np), p = r == 0 ? p0 : r == 1 ? p1 : p2
            birth = f.get(p % w, p / w)
          end
          f.set(x, y, birth)
        end
      end
      cells[i] = v
    end
    if !((v & 1) ^ (v >> 3))
      var old = f.get(x, y)
      if old != bg
        var c = e.blend(old, bg, fade)
        f.set(x, y, c == old || fade == 255 ? bg : c)
      end
    end
  end
  if !update return end
  i = 0
  while i < n
    if cells[i] & 8 cells[i] ^= 9 end
    i += 1
  end
  if empty || same16 || sameGlider
    e.aux0 = 0 e.step = e.now + 1024
  else
    e.aux0 += 1 e.step = e.now
  end
end, {"only2d": true, "pal": 11}]
