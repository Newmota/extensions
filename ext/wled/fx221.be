# WLED Morse Code, FX.cpp, EUPL-1.2, see README.md.
var tree = "  ETIANMSURWDKGO" + "HVF L PJBXCYZQ  " + "54 3   2& +    1" + "6=/   ( 7   8 90" +
           "            ?   " + "     .    @   ' " + " -         ! )  " + "   ,    :"
def lit(bits, index)
  return bits[index >> 3] & (1 << (index & 7))
end
def append_character(bits, count, code)
  var bit = 64
  while !(code & bit) bit >>= 1 end
  bit >>= 1
  while bit
    var length = (code & bit) ? 3 : 1
    for i: count .. count + length - 1 bits[i >> 3] |= 1 << (i & 7) end
    count += length + 1
    bit >>= 1
  end
  return count + 2
end
return [def (e, f)
  import string
  var name = e.name == "" ? "I Love WLED!" : e.name
  if e.data == nil || e.data[0] != name || e.data[1] != e.o2 || e.data[2] != e.o3
    var bits = bytes()
    bits.resize(128)
    var count = 0, words = 1
    for i: 0 .. size(name) - 1
      if count > 999 break end
      var ch = string.toupper(name[i])
      if ch == " "
        words += 1
        count += 4
      else
        if !e.o2 && string.find("0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ", ch) < 0 continue end
        var code = string.find(tree, ch)
        if code > 1 count = append_character(bits, count, code) end
      end
    end
    if e.o3 && count <= 999 count = append_character(bits, count, 42) end
    count = count > 1012 ? 1023 : count + 11
    e.data = [name, e.o2, e.o3, bits, count, words]
    e.aux0 = 0
  end

  var tick = e.now / (50 + (255 - e.sx) * 3)
  if e.step != tick e.step = tick e.aux0 += 1 end
  var bits = e.data[3], length = e.data[4], scroll = e.aux0 % length
  var hue_step = e.cx3 & 31
  f.clear()
  if e.o1
    if lit(bits, scroll)
      var pixel = 0
      while pixel < e.len f.set(pixel, 0, e.wheel(pixel * hue_step)) pixel += 1 end
    end
    return
  end
  var word = 0, gap = 0, spacing = 255 / e.data[5]
  var i = 0
  while i < length
    if !lit(bits, i)
      gap += 1
      if gap == 7 word += 1 end
      i += 1
      continue
    end
    gap = 0
    var pixel = (i + length - scroll) % length
    while pixel < e.len
      var hue = hue_step ? pixel * hue_step : word * spacing
      if e.pal hue += hue_step ? e.aux0 : e.aux0 / 4 end
      f.set(pixel, 0, e.wheel(hue))
      pixel += length
    end
    i += 1
  end
end, {"sx": 192, "c3": 0, "o2": true}]
