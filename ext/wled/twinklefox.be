# WLED twinklefox_base() by Mark Kriegsman, EUPL-1.2, see README.md.
def mean(c)
  return ((c >> 16) + ((c >> 8) & 255) + (c & 255)) / 3
end
# WLED applies gamma8inv() to the background scale and the twinkle brightness only to cancel
# its output gamma, so both are used as they are.
return def (e, f, cat)
  var seed = 11337, density = (e.ix >> 5) + 1
  var speed = e.sx > 100 ? 3 + ((255 - e.sx) >> 3) : 22 + ((100 - e.sx) >> 1)
  var bg = e.col[1], light = mean(bg)
  bg = e.blend(0, bg, light > 64 ? 16 : (light > 16 ? 64 : 86))
  light = mean(bg)
  var i = 0
  while i < e.len
    seed = (seed * 2053 + 1384) & 65535
    var offset = seed
    seed = (seed * 2053 + 1384) & 65535
    var multiple = ((((seed >> 4) + seed) & 15) + 8)
    var tick = ((((e.now * multiple) >> 3) & 0x1FFFFFFF) + offset) / speed, salt = seed >> 8
    var fast = tick & 255, slow = (tick >> 8) + salt
    slow = ((slow + e.sin8(slow)) * 2053 + 1384) & 65535
    slow = (slow + (slow >> 8)) & 255
    var c = 0
    if ((slow & 14) >> 1) < density
      var bri
      if cat bri = e.o2 ? fast : 255 - fast
      else bri = fast < 86 ? fast * 3 : 255 - (fast - 86) * 3 / 2
      end
      if bri > 0
        c = e.cfi((slow - salt) & 240, 255, bri)
        if !e.o1 && fast >= 128
          var cool = (fast - 128) >> 4, g = (c >> 8) & 255, b = c & 255
          c = (c & 0xFF0000) | ((g > cool ? g - cool : 0) << 8) | (b > cool * 2 ? b - cool * 2 : 0)
        end
      end
    end
    var difference = mean(c) - light
    if bg && difference < 32 c = difference > 0 ? e.blend(bg, c, difference * 8) : bg end
    f.set(i, 0, c)
    i += 1
  end
end
