# WLED Firenoise, Andrew Tuline, FX.cpp, EUPL-1.2, see README.md.
var fire = bytes("000000003000000040FF000060FF000070FF8C0090FF8C00A0FFA500B0FFA500C0FFFF00D0FFA500E0FFFF00FFFFFF00")
return [def (e, f)
  var h = f.height(), pal = e.o1 ? e.palb : fire, t = e.now / 4
  var w = f.width(), noise = e.support, x = 0
  while x < w
    var u = x * e.sx * 8 * h / 255
    var y = 0
    while y < h
      var index = y * noise(u, y * e.ix * 4 + t) / 11
      f.set(x, y, pixmat.color(pal, index > 225 ? 225 : index, y * 255 / h))
      y += 1
    end
    x += 1
  end
end, {"only2d": true, "pal": 66, "support": "noise"}]
