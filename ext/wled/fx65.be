# WLED "Palette" (ID 65), ported from mode_palette() in wled00/FX.cpp of WLED,
# EUPL-1.2, see README.md. Cache the rotated rectangle unless rotation is animated.
return [def (e, f)
  import math
  var key = e.ix | (e.cx1 << 8) | (e.o3 ? 65536 : 0)
  if e.o2 || e.data == nil || e.aux0 != key
    var theta = e.o2 ? ((e.now * ((e.cx1 >> 4) + 1)) & 0xFFFF) * 6.2831853 / 65535 : (e.cx1 + 128) * 3.1415927 / 256
    var s = math.sin(theta), c = math.cos(theta)
    var w = f.width(), h = f.height()
    var mx = w > 1 ? w - 1 : 1
    var my = h > 1 ? h - 1 : 1
    var xin = e.o3 ? mx : 1, yin = e.o3 ? my : 1
    var xout = e.o3 ? 1 : mx, yout = e.o3 ? 1 : my
    var scale = math.abs(s) + math.abs(c) * yout / xout
    var cx = xout / 2.0, cy = yout / 2.0
    if e.data == nil e.data = bytes() e.data.resize(e.len) end
    var b = e.data, i = 0
    var y = 0
    while y < h
      var yt = c * (y - cy * yin) / (yin * scale)
      var x = 0
      while x < w
        var sx = s * (x - cx * xin) / (xin * scale) + yt + cx
        if sx < 0 sx = 0 end
        if sx > xout sx = xout end
        var ci = int(sx * 255 / xout)
        ci = e.ix <= 128 ? ci * e.ix / 128 : ((e.ix - 112) * ci) / 16
        b[i] = ci & 255
        i += 1
        x += 1
      end
      y += 1
    end
    e.aux0 = e.o2 ? -1 : key
  end
  var off = e.o1 ? ((e.now * ((e.sx >> 3) + 1)) & 0xFFFF) >> 8 : e.sx
  f.palette(e.rot(e.wheelpal(), -off), e.data)
end, {"xy": true, "ix": 112, "c1": 0, "o1": true, "o3": true}]
