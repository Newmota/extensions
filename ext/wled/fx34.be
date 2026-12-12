# WLED "Colorful" (ID 34), ported from mode_colorful() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
var warm = [0xFF8040, 0xE5D241, 0x77FF77, 0x77F0F0]
var basic = [0xFF0000, 0xEEBB00, 0x00EE00, 0x0077CC]
return [def (e, f)
  var colors
  if e.pal
    if e.data == nil e.data = [] end
    colors = e.data
    var special = e.pal == 52
    colors.resize(special ? 5 : 4)
    var i = 0
    while i < size(colors)
      colors[i] = e.cfi(i * (special ? 61 : 80), 255, 255)
      i += 1
    end
  elif e.ix > 160
    colors = e.col
  elif e.ix < 80
    colors = warm
  else
    colors = basic
  end
  var count = size(colors), it = e.now / (50 + 8 * (255 - e.sx))
  if it != e.step
    e.aux0 = (e.aux0 + int(e.sx > 0)) % count
    e.step = it
  end
  var i = 0
  while i < e.len f.set(i, 0, colors[(e.aux0 + i) % count]) i += 1 end
end, {}]
