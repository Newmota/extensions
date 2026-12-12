# Fixed-point Perlin noise by dedehai in WLED util.cpp, EUPL-1.2, see README.md.
# Mask logical shifts explicitly on both 32- and 64-bit Berry builds.
def smooth(t)
  return ((((t*t >> 16) & 65535) * (196608 - 2*t)) >> 18) & 16383
end
def gradient(hash, x, y, z)
  hash = (hash ^ ((hash >> 15) & 0x1FFFF)) * 0x92C3412B
  hash ^= hash >> 13
  var gx = ((hash & 3) - 2) * x
  if z == nil return (gx + (((hash >> 1) & 3) - 2) * y) >> 2 end
  return ((gx + (((hash >> 2) & 3) - 2) * y + (((hash >> 3) & 3) - 2) * z) * 85) >> 9
end
def lerp(a, b, t) return a + (((b - a) * t) >> 14) end
# 8-bit x(/y/z) -> byte. With wide=true, 16-bit coordinates -> 16-bit noise.
def gradient1(x, offset)
  var h = x * 0x27D4EB2D
  h = (h ^ ((h >> 15) & 0x1FFFF)) * 0x92C3412B
  h ^= h >> 13
  h ^= h >> 7
  return (((h & 3) - 2) * offset) >> 1
end
return def (x, y, z, wide)
  var mask = wide ? 65535 : 255
  if !wide
    x <<= 8
    if y != nil y <<= 8 end
    if z != nil z <<= 8 end
  end
  if y == nil
    var a = (x >> 16) & mask
    var t = x & 65535
    var value = lerp(gradient1(a, t), gradient1((a + 1) & mask, t - 65536), smooth(t))
    return wide ? ((value * 1159) >> 10) + 32803 : (((value * 1353) >> 10) + 32769) >> 8
  end
  var a = (x >> 16) & mask, b = (y >> 16) & mask
  var x0 = a * 0x27D4EB2D, y0 = b * 0xB5297A4D
  var x1 = ((a + 1) & mask) * 0x27D4EB2D, y1 = ((b + 1) & mask) * 0xB5297A4D
  x &= 65535 y &= 65535
  var u = x - 65536, v = y - 65536, tx = smooth(x), ty = smooth(y)
  var z0 = 0, z1 = 0
  if z != nil
    var c = (z >> 16) & mask
    z0 = c * 0x1B56C4E9
    z1 = ((c + 1) & mask) * 0x1B56C4E9
    z &= 65535
  end
  var h00 = x0 ^ y0, h01 = x0 ^ y1, h10 = x1 ^ y0, h11 = x1 ^ y1
  var l = lerp(gradient(h00 ^ z0, x, y, z), gradient(h10 ^ z0, u, y, z), tx)
  var r = lerp(gradient(h01 ^ z0, x, v, z), gradient(h11 ^ z0, u, v, z), tx)
  var n = lerp(l, r, ty)
  if z == nil return wide ? ((n * 1537) >> 10) + 32725 : (((n * 1620) >> 10) + 32771) >> 8 end
  var w = z - 65536
  l = lerp(gradient(h00 ^ z1, x, y, w), gradient(h10 ^ z1, u, y, w), tx)
  r = lerp(gradient(h01 ^ z1, x, v, w), gradient(h11 ^ z1, u, v, w), tx)
  n = lerp(n, lerp(l, r, ty), smooth(z))
  return wide ? ((n * 1731) >> 10) + 33147 : (((n * 2015) >> 10) + 33168) >> 8
end
