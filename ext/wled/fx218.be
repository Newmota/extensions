# WLED "Color Clouds" (ID 218), ported from mode_ColorClouds() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  if e.call == 0
    e.aux0 = (e.r8() << 8) | e.r8()
    e.aux1 = (e.r8() << 8) | e.r8()
  end
  # WLED's uint32 now * speed / 8: the product wraps at 2^32.
  var t = ((e.now * (1 + e.sx)) >> 3) & 0x1FFFFFFF, ht = ((e.now * (1 + e.ix)) >> 3) & 0x1FFFFFFF
  var offset = e.aux0 + e.aux1 + (e.beat88(64) >> 8)
  var cutoff = 12500 + (e.cx3 & 31) * 900
  var i = 0, noise = e.support
  while i < e.len
    var volume = noise(e.aux0 + i * (8 + e.cx1) * 64, t, nil, true)
    var bri = (volume - cutoff) * 255 / (52000 - cutoff)
    bri = bri < 0 ? 0 : (bri > 255 ? 255 : bri)
    var hue = ((noise(e.aux1 + i * e.cx2 * 8, ht, nil, true) >> 7) + offset) & 255
    if e.o3 hue = e.sin8(192 + hue / 2) end
    var color = e.pal ? e.cfi(hue, 0, bri) : pixmat.color(nil, hue, bri)
    var light = (color >> 16) + ((color >> 8) & 255) + (color & 255)
    f.set(i, 0, light <= 2 ? 0 : color)
    i += 1
  end
end, {"sx": 24, "ix": 32, "c1": 48, "c2": 64, "c3": 12, "pal": 0, "support": "noise"}]
