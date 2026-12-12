# WLED mode_flash_sparkle() and mode_hyper_sparkle() in wled00/FX.cpp, EUPL-1.2.
return def (e, f, more)
  if !e.o2 e.fillmap(f, 0) end
  if e.now - e.step <= e.aux0 return end
  if e.r16((255 - e.ix) >> 4) == 0
    var count = more && e.len > 3 ? e.len / 3 : 1
    var i = 1
    while i <= count f.set(e.r16(e.len), 0, e.col[1]) i += 1 end
  end
  e.step = e.now
  e.aux0 = 255 - e.sx
end
