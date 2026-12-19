# WLED Pixels, FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  var a = e.support(e), v = a[17]
  if !e.call e.data = bytes() e.data.resize(32) end
  e.data[e.now % 32] = v
  e.fade_out(f, 64 + (e.sx >> 1))
  for i: 0 .. e.ix / 8 - 1
    f.set(e.r16(e.len), 0, e.blend(e.col[1], e.cfi(e.data[i % 32] + i*4, 0, 255), v))
  end
end, {"support": "sound", "m12": 0}]
