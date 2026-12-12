# WLED "Rolling Balls" (ID 48), ported from mode_rolling_balls() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var bg = e.col[2] ? 0 : e.col[1]
  if e.call == 0
    f.fill(bg)
    e.data = []
    for i: 0 .. 15
      var speed = (1000 + e.r16(9000)) / 500.0
      e.data.push([e.r16(10000) / 10000.0, (e.r8() & 1) ? speed : -speed, (1000 + e.r16(9000)) / 10000.0])
    end
    e.step = e.now
  end
  if e.o3 e.fade_out(f, 250)
  elif !e.o2 f.fill(bg)
  end
  var count = e.ix / 16 + 1
  var elapsed = (e.now - e.step) / (20000.0 * (1 + (8 * (256 - e.sx) >> 8)))
  e.step = e.now
  var i = 0
  while i < count
    var ball = e.data[i], previous = ball[0]
    var position = previous + ball[1] * elapsed
    if position < -0.5 || position > 1.5 position = e.r16(10000) / 10000.0 end
    if (position <= 0.0 && ball[1] < 0.0) || (position >= 1.0 && ball[1] > 0.0)
      ball[1] = -ball[1]
    end
    if e.o1
      var j = i + 1
      while j < count
        var other = e.data[j], difference = other[1] - ball[1]
        if difference != 0.0
          var collision = (previous - other[0]) / difference
          if collision > 0.00001 && collision < elapsed
            var v1 = ball[1], v2 = other[1], mass = ball[2] + other[2]
            var point = previous + v1 * collision
            ball[1] = ((ball[2] - other[2]) * v1 + 2.0 * other[2] * v2) / mass
            other[1] = ((other[2] - ball[2]) * v2 + 2.0 * ball[2] * v1) / mass
            position = point + ball[1] * (elapsed - collision)
            other[0] = point - other[1] * collision
          end
        end
        j += 1
      end
    end
    ball[0] = position < 0.0 ? 0.0 : (position > 1.0 ? 1.0 : position)
    var color = e.pal ? e.cfi(i * 255 / count, 0, 255) : e.col[e.col[2] ? i % 3 : 0]
    f.set(int(ball[0] * (e.len - 1) + 0.5), 0, color)
    i += 1
  end
end, {"m12": 1}]
