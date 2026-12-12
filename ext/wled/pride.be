# WLED mode_colorwaves_pride_base() in wled00/FX.cpp, EUPL-1.2.
return def (e, f, is_pride)
  var duration = 10 + e.sx, theta = e.step, hue = e.aux0
  var sat = is_pride ? e.beatsin88(87, 220, 250) : 255
  var depth = e.beatsin88(341, 96, 224)
  var delta = e.beatsin88(203, 25 * 256, 40 * 256)
  var hue_step = is_pride ? e.beatsin88(113, 1, 3000) : e.beatsin88(113, 60, 300) * e.ix * 10 / 255
  e.step = (theta + duration * e.beatsin88(147, 23, 60)) & 65535
  theta = e.step
  e.aux0 = (hue + duration * e.beatsin88(400, 5, 9)) & 65535
  var i = 0
  while i < e.len
    hue = (hue + hue_step) & 65535
    var index = hue >> 8
    if !is_pride && (hue & 32768) index = 255 - index end
    theta += delta
    var wave = (e.sin16(theta) + 32768) / 65536.0
    var bri = 255 - depth + int(wave * wave * depth)
    var c
    if is_pride
      c = e.blend(pixmat.color(nil, index), 0xFFFFFF, 255 - sat)
      # WLED's gamma32inv() here only cancels its output gamma, so it is left out.
      c = (((c >> 16) * bri / 255) << 16) | ((((c >> 8) & 255) * bri / 255) << 8) | ((c & 255) * bri / 255)
    else
      c = e.cfi(index, 0, bri)
    end
    f.set(i, 0, e.blend(f.get(i, 0), c, is_pride ? 64 : 128))
    i += 1
  end
end
