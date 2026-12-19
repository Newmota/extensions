# WLED Noisefire, FX.cpp, EUPL-1.2, see README.md.
var fire = bytes("00140000111E000022280000332C00004440000055FF000066FF000077FF000088FF8C0099FF8C00AAFFA500BBFFA500CCFFFF00DDFFA500EEFFFF00FFFFFF00")
return [def (e, f)
  import math
  var a = e.support(e), v = math.min(255, a[17]*2), t = e.now*e.sx/64*e.len/255
  for i: 0 .. e.len-1
    var hue = (255 - i*256/e.len)*pixmat.noise(i*e.sx/64, t)/(256-e.ix)
    f.set(i, 0, pixmat.color(fire, hue & 255, v))
  end
end, {"support": "sound", "m12": 2}]
