# WLED Ripple Peak, FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  import math
  var a = e.support(e), n = e.len
  if !e.call e.data = bytes() e.data.resize(16*4) end
  var d = e.data, peak = a[18] && a[math.min(15, e.cx1)] >= e.cx2/2
  e.fade_out(f, e.sx) e.fade_out(f, e.sx)
  for i: 0 .. e.ix/16 - 1
    var at = i*4, age = d[at]
    if peak
      d.set(at+2, e.r16(n), 2) d[at+1] = a[19] + e.r8()/4
      age = 1
    end
    if age > 0 && age <= 16
      var x = d.get(at+2, 2), c = e.cfi(d[at+1], 0, 255)
      c = e.blend(e.col[1], c, math.min(255, 510/age))
      f.set((x+age-1)%n, 0, c)
      f.set(((x-age+1)%n+n)%n, 0, c)
      d[at] = age + 1
    end
  end
end, {"support": "sound", "c2": 0, "m12": 0}]
