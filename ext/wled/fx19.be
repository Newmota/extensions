# WLED "Dissolve Rnd" (ID 19), ported from mode_dissolve_random() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var n = e.len, bg = e.col[1]
  if e.call == 0 f.fill(bg) e.aux0 = true end
  var c = e.wheel(e.r8())
  var j = 0
  while j <= n / 15
    if e.r8() <= e.ix
      var attempt = 0
      while attempt <= 9
        var p = e.r16(n)
        if (f.get(p, 0) == bg) == e.aux0
          f.set(p, 0, e.aux0 ? c : bg)
          break
        end
        attempt += 1
      end
    end
    j += 1
  end
  e.step += 1
  if e.step > 271 - e.sx
    e.aux0 = !e.aux0 e.step = 0
  end
end, {}]
