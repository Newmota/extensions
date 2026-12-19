# Historical WLED Binmap (reserved ID at the pinned revision), earlier Berry port.
return [def (e, f)
  var a = e.support(e)
  for i: 0 .. e.len-1
    var band = i * 16/e.len
    f.set(i, 0, pixmat.color(e.pal == 0 ? nil : e.palb, band*17, a[band]))
  end
end, {"support": "sound"}]
