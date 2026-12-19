# WLED Juggles, FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  var v = e.support(e)[17]
  e.fade_out(f, 224)
  for i: 0 .. e.ix / 32
    var x = e.beatsin16(e.sx / 4 + 2*i, 0, e.len - 1)
    f.set(x, 0, e.blend(e.col[1], e.cfi(e.now/4 + 2*i, 0, 255), v))
  end
end, {"support": "sound", "m12": 0}]
