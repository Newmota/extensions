# Inverse of WLED's virtual segment geometry and 1D mappings (FX_fcn.cpp,
# EUPL-1.2, see README.md). Compiled only when the layout or effect changes.
return def (e)
  import math
  var m = e.mapping, d = e.fxe[3]
  var matrix = e.width > 1 && e.height > 1
  var tp = matrix && m["tp"]
  var cols = matrix ? (tp ? e.height : e.width) : e.count
  var rows = matrix ? (tp ? e.width : e.height) : 1
  var w = m["mi"] ? (cols + 1) / 2 : cols
  var h = m["mY"] ? (rows + 1) / 2 : rows
  var mode = matrix ? m["m12"] : 0
  # Native XY effects bypass 1D mapping. Fire uses independent columns in Bar mode.
  var xy = d.find("only2d", false) || d.find("xy", false) || (mode == 1 && d.find("bars", false))
  if xy mode = 0 end
  var longest = w > h ? w : h
  var n = w * h
  if mode == 1 n = h
  elif mode == 2 n = int(math.sqrt(w*w + h*h) + 0.5)
  elif mode == 3 n = longest
  elif mode == 4 n = (longest + 15) & ~7
  end
  e.frame = xy ? pixmat(w, h, e.bpp) : pixmat(n, 1, e.bpp)

  # led_strip.show() handles PixelsReverse. The Light's alternation only applies
  # to frames it draws itself. Reverse odd columns here, including a short last one.
  var offsets = bytes()
  offsets.resize(e.count * 2)
  var i = 0
  while i < e.count
    var col = matrix ? i / e.height : i
    var row = matrix ? i % e.height : 0
    if matrix && e.alternate && (col & 1)
      var remaining = e.count - col * e.height
      row = (remaining < e.height ? remaining : e.height) - 1 - row
    end
    var x = tp ? row : col
    var y = tp ? col : row
    if x >= w x = cols - 1 - x end
    if y >= h y = rows - 1 - y end
    if m["rev"] x = w - 1 - x end
    if m["rY"] y = h - 1 - y end
    var j = y * w + x
    if mode == 1 j = h - 1 - y
    elif mode == 2 j = int(math.sqrt(x*x + y*y) + 0.5)
    elif mode == 3 j = x > y ? x : y
    elif mode == 4
      # Inverse polar sampling gives each LED one ray, including at the centre.
      var angle = math.atan2(y * 2 + 1 - h, x * 2 + 1 - w)
      if angle < 0 angle += 6.2831853 end
      j = int(angle * n / 6.2831853) % n
    end
    offsets.set(i * 2, j * e.bpp, 2)
    i += 1
  end
  e.offsets = offsets
end
