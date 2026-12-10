# WLED "Palette" (ID 65), ported from mode_palette() in wled00/FX.cpp of WLED,
# EUPL-1.2; see README.md. Returns [function(engine, frame), defaults].
# Palette: WLED's rotated palette rectangle, one row; the shift is a palette rotation.
return [def (e, f)
  import math
  var n = e.len
  var key = [n, e.ix, e.cx1, e.o3]
  var theta = e.o2 ? ((e.now * ((e.cx1 >> 4) + 1)) & 0xFFFF) * 6.2831853 / 65535 : (e.cx1 + 128) * 3.1415927 / 256
  if e.o2 || e.data == nil || e.data[0] != key[0] || e.data[1] != key[1] || e.data[2] != key[2] || e.data[3] != key[3]
    var s = math.sin(theta)
    var c = math.cos(theta)
    var mx = n > 1 ? n - 1 : 1
    var xin = e.o3 ? mx : 1
    var xout = e.o3 ? 1 : mx
    var cx = xout / 2.0
    var scale = math.abs(s) + math.abs(c)
    var yt = c * (0 - 0.5) / scale
    var b = e.data != nil ? e.data[4] : bytes()
    b.resize(n)
    for x: 0 .. n - 1
      var sx = s * (x - cx * xin) / (xin * scale) + yt + cx
      if sx < 0 sx = 0 end
      if sx > xout sx = xout end
      var ci = int(sx * 255 / xout)
      ci = e.ix <= 128 ? ci * e.ix / 128 : ((e.ix - 112) * ci) / 16
      b[x] = ci & 255
    end
    e.data = [key[0], key[1], key[2], key[3], b]
  end
  var off = e.o1 ? ((e.now * ((e.sx >> 3) + 1)) & 0xFFFF) >> 8 : e.sx
  f.palette(e.rot(e.wheelpal(), -off), e.data[4])
end, {"ix": 112, "c1": 0, "o1": true, "o3": true}]
