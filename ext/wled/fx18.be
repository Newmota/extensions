# WLED "Dissolve" (ID 18), ported from mode_dissolve() in wled00/FX.cpp of WLED,
# EUPL-1.2; see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var n = e.len
  var c1 = e.col[1]
  if e.call == 0 f.fill(c1) e.aux0 = 1 end
  var j = 0
  while j <= n / 15
    if e.r8() <= e.ix
      var t = 0
      while t <= 9
        var i = e.r16(n)
        if e.aux0
          if f.get(i, 0) == c1
            var c = e.o1 ? e.wheel(e.r8()) : e.cfp(i, 0)
            f.set(i, 0, c)
            break
          end
        elif f.get(i, 0) != c1
          f.set(i, 0, c1)
          break
        end
        t += 1
      end
    end
    j += 1
  end
  if e.step > (255 - e.sx) + 15
    e.aux0 = !e.aux0 e.step = 0
  else
    e.step += 1
  end
end, {}]
