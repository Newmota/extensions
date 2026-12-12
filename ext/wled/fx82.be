# WLED Halloween Eyes, mode_halloween_eyes() in FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  var w = f.width(), h = f.height(), gap = math.max(2, w >> (h > 1 ? 4 : 5))
  var eye = gap / 2, span = eye * 2 + gap, bg = e.col[1]
  if span >= w f.fill(e.col[0]) return end
  if !e.o2 f.fill(bg) end
  # step is the beginning of the on/off interval, aux1 is the end of a blink.
  # data holds x, y, color and the phase: 0 new eyes, 1 open, 2 closed.
  if e.data == nil e.data = [0, 0, 0, 0] end
  var d = e.data
  if !d[3] || e.now < e.step
    e.step = e.now
    d[0] = e.r16(w - span) d[1] = e.r16(h) d[2] = e.r8() d[3] = 1
    e.aux0 = 128 + e.r16(e.ix * 64)
    e.aux1 = 0
  end
  if d[3] == 2
    if e.now - e.step >= math.min(e.aux0, e.sx * 256) d[3] = 0 end
    return
  end
  var elapsed = e.now - e.step, duration = math.min(e.aux0, 128 + e.ix * 64)
  if elapsed > duration
    e.step = e.now
    e.aux0 = e.sx * 128 + e.r16(e.sx * 128)
    d[3] = 2
    return
  end
  if e.now < e.aux1 return end
  var fade = elapsed * 2048 / duration
  if fade >= 256 && elapsed > 1024 && duration - elapsed > 1024 && e.r8() < 4
    e.aux1 = e.now + 8 + e.r16(120)
    return
  end
  var c = e.cfi(d[2], 0, 255)
  if fade < 256 c = e.blend(bg, c, fade) end
  f.fill(c, d[0], d[1], eye, 1)
  f.fill(c, d[0] + gap + eye, d[1], eye, 1)
end, {"xy": true}]
