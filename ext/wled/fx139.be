# WLED GEQ, Will Tatam and Ewoud Wijma, FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  var w = f.width(), h = f.height(), bands = e.support(e)
  var n = e.cx1 * 15 / 255 + 1, center = math.min(15, e.cx3 * 15 / 31)
  var offset = math.max(0, math.min(16 - n, center - n / 2))
  if !e.call e.data = bytes() e.data.resize(w * 2) end
  var decay = e.now < e.step || e.now - e.step >= 256 - e.ix
  if decay e.step = e.now end
  var delay = (256 - e.sx) / 64
  if e.sx && (delay <= 1 || !(e.call % delay)) f.fade(math.min(255, e.sx + 1)) end
  var x = 0
  while x < w
    var band = x * n / w + offset, bar = bands[band] * h / 255
    var peak = math.max(bar, e.data.get(x*2, 2)), c = 0
    var y = 0
    while y < bar
      c = e.cfi(e.o1 && h > 1 ? y * 255 / (h - 1) : band * 17, 0, 255)
      f.set(x, h - 1 - y, c)
      y += 1
    end
    if e.ix < 255 && peak && peak < h f.set(x, h - peak, e.col[2] ? e.col[2] : c) end
    e.data.set(x*2, decay && peak ? peak - 1 : peak, 2)
    x += 1
  end
end, {"only2d": true, "c1": 255, "c2": 64, "c3": 0, "pal": 11, "support": "sound"}]
