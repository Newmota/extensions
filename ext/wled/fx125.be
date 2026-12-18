# WLED Soap, Stepko, Blaz Kristan and dedehai, FX.cpp, EUPL-1.2, see README.md.
# Shift a scanline by its edge noise, replacing out-of-bounds samples from the palette.
def shift(e, f, rows, noise, tmp)
  import math
  var w = f.width(), count = rows ? f.height() : w, n = rows ? w : f.height()
  var stride = rows ? 1 : w, pixels = f._buf, bpp = e.bpp
  var amp = math.max(1, (n - 8) >> 3) * (1 + (e.cx1 >> 5))
  var i = 0
  while i < count
    var base = rows ? i*w : i
    var amount = (noise[base] - 128) * amp, dir = amount < 0 ? -1 : 1
    var delta = int(math.abs(amount)) >> 8, t = int(math.abs(amount)) & 255
    t = (t*t*(768 - 2*t)) >> 16
    var j = 0
    while j < n
      var a = j + dir*delta, b = a + dir
      var ia = base + (int(math.abs(a)) % n) * stride, ib = base + (int(math.abs(b)) % n) * stride
      var ca = a >= 0 && a < n ? pixels.get(ia*bpp, -bpp) : pixmat.color(e.palb, (~noise[ia]*3) & 255)
      var cb = b >= 0 && b < n ? pixels.get(ib*bpp, -bpp) : pixmat.color(e.palb, (~noise[ib]*3) & 255)
      tmp.set(j*bpp, e.blend(ca, cb, t), -bpp)
      j += 1
    end
    j = 0
    while j < n pixels.set((base + j*stride)*bpp, tmp.get(j*bpp, -bpp), -bpp) j += 1 end
    i += 1
  end
end
return [def (e, f)
  import math
  var w = f.width(), h = f.height(), move = math.min(w, h) * (e.sx + 2) / 2
  if !e.call
    var b = bytes(), tmp = bytes()
    b.resize(e.len) tmp.resize(math.max(w, h)*e.bpp)
    e.data = [b, tmp, math.rand(), math.rand(), math.rand()]
  else
    var i = 2
    while i <= 4 e.data[i] += move i += 1 end
  end
  var d = e.data, noise = d[0], k = math.min(250, e.ix), perlin = e.support
  var sx = 160000 / w, sy = 160000 / h, i = 0
  var y = 0
  while y < h
    var v = d[3] + (y - h/2) * sy
    var x = 0
    while x < w
      var m = perlin(d[2] + (x - w/2)*sx, v, d[4], true) >> 8
      noise[i] = ((noise[i]*(k+1)) >> 8) + ((m*(256-k)) >> 8)
      if !e.call f.set(x, y, pixmat.color(e.palb, (~noise[i]*3) & 255)) end
      i += 1
      x += 1
    end
    y += 1
  end
  shift(e, f, true, noise, d[1])
  shift(e, f, false, noise, d[1])
end, {"only2d": true, "pal": 11, "support": "noise"}]
