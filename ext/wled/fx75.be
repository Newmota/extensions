# WLED "Lake" (ID 75), ported from mode_lake() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var speed = e.sx / 10
  var a = e.beatsin8(speed + 2, -64, 64), b = e.beatsin8(speed + 1, -64, 64)
  var c = e.beatsin8(speed + 2, 0, 80)
  var i = 0
  while i < e.len
    var index = e.sin8(i * 15 + a + 64) / 2 + e.cubic8(i * 23 + b) / 2
    f.set(i, 0, e.cfi(index, 0, index > c ? index - c : 0))
    i += 1
  end
end, {}]
