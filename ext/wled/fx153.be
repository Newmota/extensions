# WLED "Matrix" (ID 153), mode_2Dmatrix() by Jeremy Williams, Andrew Tuline,
# merkisoft, ewowi and softhack007 in wled00/FX.cpp, EUPL-1.2, see README.md.
return [def (e, f)
  var w = f.width(), h = f.height()
  var speed = (256 - e.sx) >> ((h < 150 ? h : 150) / 50)
  if e.now - e.step < speed return end
  e.step = e.now
  if e.data == nil e.data = bytes() e.data.resize((e.len + 7) >> 3) end
  # The output path has no gamma correction, so use the original display colours.
  var head = e.o1 ? e.col[0] : 0xAFFFAF
  var trail = e.o1 ? e.col[1] : 0x1B8227
  f.fade(31 + e.cx1 * 220 / 255)
  var heads = e.data, empty = true, i = e.len - 1
  # Descend through the bitset so each head moves exactly once.
  while i >= 0
    var bit = 1 << (i & 7)
    if heads[i >> 3] & bit
      heads[i >> 3] &= ~bit
      var x = i % w, y = i / w
      f.set(x, y, trail)
      if y + 1 < h
        f.set(x, y + 1, head)
        var j = i + w
        heads[j >> 3] |= 1 << (j & 7)
        empty = false
      end
    end
    i -= 1
  end
  if e.r8() <= e.ix || empty
    var x = e.r16(w)
    f.set(x, 0, head)
    heads[x >> 3] |= 1 << (x & 7)
  end
end, {"only2d": true}]
