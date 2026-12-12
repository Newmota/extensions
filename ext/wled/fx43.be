# WLED Rain, mode_rain() in FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  e.step += 23
  if e.call && e.step > 5 + 50 * (255 - e.sx) / e.len
    e.step = 1
    f.scroll(f.height() > 1 ? 2 : 1)
  end
  e.support[0](e, f)
end, {"xy": true, "pal": 0, "support": "fx42"}]
