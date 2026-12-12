# WLED wu_pixel, subpixel additive drawing from FX_2Dfcn.cpp, EUPL-1.2, see README.md.
return def (e, f, x, y, c)
  var dx = x & 255, dy = y & 255
  var i = 0
  while i <= 3
    var a = i & 1 ? dx : 255 - dx, b = i & 2 ? dy : 255 - dy
    var weight = (a*b + a + b) >> 8
    if weight
      e.add_xy(f, (x >> 8) + (i & 1), (y >> 8) + (i >> 1), e.blend(0, c, weight))
    end
    i += 1
  end
end
