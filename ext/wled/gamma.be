# WLED's gamma 2.2 curve with its linear toe, GammaCurve in wled00/colors.cpp, EUPL-1.2,
# see README.md. Returns the 256-byte table of WLED's gamma8(). Effects build it once, not
# per pixel.
import math
var g = 2.2, black = 0.0009
var t = math.pow(black, 1 / g)
var b = t / (g - t * (g - 1)), c = b * (g - 1), c1 = 1 + c
var table = bytes()
table.resize(256)
for i: 0 .. 255
  var x = i / 255.0
  table[i] = int((x <= b ? x * black / b : math.pow((x + c) / c1, g)) * 255 + 0.5)
end
return table
