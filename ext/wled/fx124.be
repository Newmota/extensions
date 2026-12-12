# WLED Distortion Waves, mode_2Ddistortionwaves() in FX.cpp, EUPL-1.2, see README.md.
def hue(r, g, b)
  import math
  var peak = math.max(r, math.max(g, b))
  var range = peak - math.min(r, math.min(g, b))
  if !range return 0 end
  if peak == r return (43 * (g - b) / range) & 255 end
  if peak == g return 85 + 43 * (b - r) / range end
  return 171 + 43 * (r - g) / range
end
return [def (e, f)
  var w = f.width(), h = f.height(), speed = e.sx / 32
  var scale = e.ix / 32 + (e.o2 ? 192 / (w + h) : 0)
  var a = e.now / 32, a2 = a / 2, a3 = a / 3, s = e.s8
  var cx = e.beatsin16(10 - speed, 0, w * scale), cy = e.beatsin16(12 - speed, 0, h * scale)
  var gx = e.beatsin16(13 - speed, 0, w * scale), gy = e.beatsin16(15 - speed, 0, h * scale)
  var bx = e.beatsin16(17 - speed, 0, w * scale), by = e.beatsin16(14 - speed, 0, h * scale)
  var x = 0
  while x < w
    var u = (x + 1) * scale
    var dr = (u - cx) * (u - cx), dg = (u - gx) * (u - gx), db = (u - bx) * (u - bx)
    var xr = s[(8*x + a + 64) & 255], xg = s[(8*x - a2 + 64) & 255], xb = s[(8*x + a3 + 64) & 255]
    var y = 0
    while y < h
      var v = (y + 1) * scale, r, g, b
      if e.o3
        var t = (x + y) * 8 + 64
        r = s[(t + a2) & 255] g = s[(t + a3 + 32) & 255] b = s[(t + a + 64) & 255]
      else
        r = s[(xr + s[(8*y - a2 + 64) & 255] + a3 + 64) & 255]
        g = s[(xg + s[(8*y + a3 + 64) & 255] + a + 96) & 255]
        b = s[(xb + s[(8*y - a + 64) & 255] + a2 + 128) & 255]
      end
      r = s[(64 + r/2 + 2*(a - ((dr + (v-cy)*(v-cy)) >> 7))) & 255]
      g = s[(64 + g/2 + 2*(a2 - ((dg + (v-gy)*(v-gy)) >> 7))) & 255]
      b = s[(64 + b/2 + 2*(a3 - ((db + (v-by)*(v-by)) >> 7))) & 255]
      if !e.pal f.set(x, y, (r << 16) | (g << 8) | b)
      else
        var l = (r + g + b) / 3
        f.set(x, y, e.o1 ? pixmat.color(e.palb, l) : pixmat.color(e.palb, hue(r, g, b), l))
      end
      y += 1
    end
    x += 1
  end
  if !e.o1 && e.pal f.blur(200) end
end, {"only2d": true, "pal": 0}]
