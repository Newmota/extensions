# WLED "Fireworks Starburst" (ID 89), ported from mode_starburst() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var n = e.len
  if n <= 1 f.fill(e.col[0]) return end
  if e.data == nil
    e.data = []
    var count = 1 + (n >> 3)
    if count > 42 count = 42 end
    for i: 1 .. count e.data.push([0, 0, 0, 0, 0.0, 0.0, 0]) end
  end
  if !e.o2 f.fill(e.col[1]) end
  var s = 0, stars = size(e.data)
  while s < stars
    var star = e.data[s]
    s += 1
    # Birth, last update, color, center, radial travel, speed, fragment count.
    var age = e.now - star[0]
    if age > 1750 || age < 0 star[6] = 0 end
    if !star[6] && e.r16(144 - (e.sx >> 1)) == 0
      star[0] = e.now star[1] = e.now star[2] = e.wheel(e.r8())
      star[3] = e.r16(n - 1) star[4] = 0.0
      star[5] = 375.0 * e.r8() * e.r8() / 65025
      star[6] = 3 + e.r16(3 + (e.ix >> 5))
      if star[6] > 10 star[6] = 10 end
      age = 0
    end
    if star[6]
      var delta = (e.now - star[1]) / 1000.0
      star[4] += star[5] * delta
      star[5] *= delta < 0.33333 ? 1.0 - 3.0 * delta : 0.0
      star[1] = e.now
      var fade = age > 250 ? (age - 250) / 1500.0 : 0.0
      var color = age < 250 ? e.blend(0xFFFFFF, star[2], age * 254 / 250) :
                              e.blend(star[2], e.col[1], int(fade * 254))
      var width = (1.0 - fade) * 2.0, center = star[3]
      var i = 0
      while i < star[6]
        var d = star[4] * (i >> 1) / 3.0
        var sign = -1
        while sign <= 1
          var p = center + d * sign
          var a = int(p - width), b = int(p + width)
          if a == b b += 1 end
          if a < 0 a = 0 end
          if b > n b = n end
          if b > a f.fill(color, a, 0, b - a, 1) end
          sign += 2
        end
        i += 1
      end
    end
  end
end, {"pal": 11, "m12": 0}]
