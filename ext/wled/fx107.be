# WLED "Noise Pal" (ID 107), ported from mode_noisepal() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  # The displayed palette, then the palette it fades towards.
  if e.data == nil
    e.data = [bytes("0000000055000000AA000000FF000000"), bytes("0000000055000000AA000000FF000000")]
  end
  var data = e.data[0], target = e.data[1]
  if e.now - e.step > 4000 + e.sx * 10 || e.now < e.step
    e.step = e.now
    var base = e.r8()
    var j = 0
    while j <= 3
      var h = base + (j == 1 ? 128 : e.r16(j == 0 ? 64 : 92))
      # WLED's minimum brightness gamma8inv(128) only cancels its output gamma.
      var c = pixmat.color(nil, h & 255, 128 + e.r16(127))
      if j == 2 c = e.blend(c, 0xBBBBBB, 63) end
      target.set(j * 4 + 1, c, -3)
      j += 1
    end
  end
  var p = e.palb
  if e.pal == 0
    var j = 0
    while j <= 3
      var base = j * 4 + 1
      var k = 0
      while k <= 2
        var a = data[base + k], b = target[base + k]
        if a != b data[base + k] = a + (a < b ? 1 : -1) end
        k += 1
      end
      j += 1
    end
    p = data
  end
  var scale = 15 + (e.ix >> 2), noise = e.support, n = e.len, t = e.aux0
  var i = 0
  while i < n
    var x = i * scale
    f.set(i, 0, pixmat.color(p, noise(x, t + x) & 255))
    i += 1
  end
  e.aux0 = (e.aux0 + e.beatsin8(10, 1, 4)) & 65535
end, {"support": "noise"}]
