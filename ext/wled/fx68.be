# WLED "Bpm" (ID 68), ported from mode_bpm() in wled00/FX.cpp of WLED,
# EUPL-1.2; see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var stp = (e.now / 20) & 255
  var beat = e.beatsin8(e.sx, 64, 255)
  if e.pal == 0
    # Colour 1 at brightness (beat - stp + 10 i): a ramp from black, stepped by 10.
    if e.data == nil || e.data[0] != e.col[0]
      var b = bytes("00000000") b.add(255, 1) b.add(e.col[0], -3)
      e.data = [e.col[0], b]
    end
    f.palette(e.data[1], (beat - stp) & 255, 10)
  else
    var i = 0
    while i < e.len
      f.set(i, 0, pixmat.color(e.palb, (stp + i * 2) & 255), (beat - stp + i * 10) & 255)
      i += 1
    end
  end
end, {"sx": 64}]
