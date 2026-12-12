# WLED Noise2D, Andrew Tuline, FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  var scale = e.ix + 2, t = e.now / (16 - e.sx / 16)
  if !e.call e.data = bytes() e.data.resize(e.len) end
  var b = e.data, noise = e.support, i = 0
  var w = f.width(), h = f.height(), y = 0
  while y < h
    var x = 0
    while x < w
      b[i] = noise(x * scale, y * scale, t)
      i += 1
      x += 1
    end
    y += 1
  end
  f.palette(e.palb, b)
end, {"only2d": true, "support": "noise"}]
