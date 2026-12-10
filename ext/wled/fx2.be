# WLED "Breathe" (ID 2), ported from mode_breath() in wled00/FX.cpp of WLED,
# EUPL-1.2; see README.md. Returns [function(engine, frame), defaults].
# Breathe and Fade: colour 2 blended with the palette (colour 1) by lum.
return [def (e, f)
  var c = (e.now * ((e.sx >> 3) + 10)) & 0xFFFF
  c = (c >> 2) + (c >> 4)
  var v = 0
  if c < 16384
    if c > 8192 c = 8192 - (c - 8192) end
    v = e.sin16(c) / 103
  end
  e.fillmap(f, 0)
  f.fade(255 - ((30 + v) & 255), e.col[1])
end, {}]
