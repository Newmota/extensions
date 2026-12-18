# WLED Plasma Ball, Stepko, Andrew Tuline and softhack007, FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  var w = f.width(), h = f.height(), n = math.min(w, h), interval = n > 28 ? math.max(5, 855/n) : 30
  if !e.call e.data = bytes() e.data.resize(h) end
  if e.cx1 >> 2 f.fade((e.cx1 >> 2) + 1) end
  # WLED's uint32 now * 8 / d wraps at 2^32; perlin8 uses t mod 2^16, so reduce now mod d << 16.
  var d = 256 - e.sx, t = (e.now & 0x1FFFFFFF) % (d << 16) * 8 / d
  var b = e.data, hue = e.beat88(5 << 8) >> 8, noise = e.support
  var y = 0
  while y < h b[y] = noise(t, y*interval, t) y += 1 end
  var x = 0
  while x < w
    var v = noise(x*interval, t, t), shift = v * (h - 1) / 255
    var c = pixmat.color(e.palb, hue, v)
    y = 0
    while y < h
      var dx = x + b[y] * (w - 1) / 255 - w, dy = y + shift - h
      if math.abs(dx - dy) < 2 || math.abs(dx + dy + 1) < 2 || dx == 0 || dx == -1 || dy == 0 || dy == -1
        e.add_xy(f, x, y, c)
      end
      y += 1
    end
    x += 1
  end
  f.blur(e.cx2 >> 5)
end, {"only2d": true, "support": "noise"}]
