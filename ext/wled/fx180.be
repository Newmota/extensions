# WLED "Hiphotic" (ID 180), mode_2DHiphotic() by ldirko and Andrew Tuline
# in wled00/FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  if e.pal == 0 f.fill(e.col[0]) return end
  var w = f.width(), h = f.height()
  var a = e.now / ((e.cx3 >> 1) + 1)
  if e.data == nil e.data = bytes() e.data.resize(e.len) end
  var b = e.data, s = e.s8
  var x = 0
  while x < w
    var dx = s[(64 + x * e.sx / 16 + a / 3) & 255] + a
    var pos = x
    var y = 0
    while y < h
      b[pos] = s[(dx + s[(y * e.ix / 16 + a / 4) & 255]) & 255]
      pos += w
      y += 1
    end
    x += 1
  end
  f.palette(e.palb, b)
end, {"only2d": true}]
