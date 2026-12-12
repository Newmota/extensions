# WLED mode_dynamic() in wled00/FX.cpp, EUPL-1.2, see README.md.
return def (e, f, smooth)
  var n = e.len
  if e.call == 0
    e.data = bytes()
    e.data.resize(n)
    for i: 0 .. n - 1 e.data[i] = e.r8() end
  end
  var it = e.now / (50 + (255 - e.sx) * 15)
  if it != e.step && e.sx != 0
    var i = 0
    while i < n if e.r8() <= e.ix e.data[i] = e.r8() end i += 1 end
    e.step = it
  end
  if !smooth
    f.palette(e.wheelpal(), e.data)
  else
    var i = 0
    while i < n f.set(i, 0, e.blend(f.get(i, 0), e.wheel(e.data[i]), 16)) i += 1 end
  end
end
