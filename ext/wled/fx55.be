# WLED "Tri Wipe" (ID 55), ported from mode_tricolor_wipe() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var n = e.len, cycle = 1000 + (255 - e.sx) * 200
  var p = ((int((e.now % cycle) * 65535.0 / cycle)) * n * 3) >> 16
  if p < n
    f.fill(e.col[0])
    f.fill(e.col[1], 0, 0, p + 1, 1)
  else
    e.fillmap(f, 2)
    if p < n * 2
      var i = p - n + 1
      if i < n f.fill(e.col[1], i, 0, n - i, 1) end
    else
      f.fill(e.col[0], 0, 0, p - n * 2 + 1, 1)
    end
  end
end, {}]
