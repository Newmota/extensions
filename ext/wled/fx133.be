# WLED Plasmoid, FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  var v = e.support(e)[17] * e.ix / 64
  f.fade(32)
  e.aux0 = (e.aux0 + e.beatsin8(6, 0, 8) - 4) & 255
  e.aux1 = (e.aux1 + e.beatsin8(7, 0, 8) - 4) & 255
  for i: 0 .. e.len - 1
    var b = e.cubic8(i * (1 + 3*e.sx/32) + e.aux0)/2 + e.sin8(i * (97 + 5*e.sx/32) + e.aux1 + 64)/2
    e.add_xy(f, i, 0, e.blend(e.col[1], e.cfi(b, 0, 255), v < b ? 0 : b))
  end
end, {"support": "sound", "sx": 128, "ix": 128, "m12": 0}]
