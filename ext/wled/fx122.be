# WLED Scrolling Text, mode_2Dscrollingtext() in FX.cpp, EUPL-1.2, see README.md.
# Use the firmware's Spleen fonts where available. A tiny 3x5 alphabet keeps
# the clock and basic Latin messages usable on strip-only builds.
import global
import string
var small = [
  "75557","26227","71747","71717","55711","74717","74757","71111","75757","75717",
  "25755","65656","34443","65556","74647","74644","34553","55755","72227","11152",
  "55655","44447","57755","57775","25552","65644","25573","65655","34216","72222",
  "55557","55552","55775","55255","55222","71247","00000","02020","00002","00024",
  "00022","00700","02720","11244","22202","61202","00200","00007","25200"
]
var months = ["January","February","March","April","May","June","July","August","September","October","November","December"]
var days = ["Sunday","Monday","Tuesday","Wednesday","Thursday","Friday","Saturday"]
def message(name, epoch)
  if epoch == nil return size(name) ? name : "WLED" end
  if size(name) && string.find(name, "#") < 0 return name end
  var t = newmota.time_dump(epoch)
  var month = months[t["month"] - 1], day = days[t["weekday"]]
  var y = t["year"], mo = t["month"], d = t["day"], h = t["hour"], m = t["min"], s = t["sec"]
  if !size(name) return format("%s %i, %i %i:%02i:%02i", month[0..2], d, y, h, m, s) end
  # Expand long tokens before their short prefixes. Match tokens case-insensitively.
  var tokens = {"#MONL": month, "#MON": month[0..2], "#DAY": day[0..2], "#DDDD": day,
                "#YYYY": str(y), "#YY": format("%02i", y % 100)}
  var zero = 0
  while zero <= 1
    var suffix = zero ? "0" : "", pat = zero ? "%02i" : "%i"
    var hh = format(pat, h), dd = format(pat, d), mm = format(pat, mo)
    tokens["#HH" + suffix] = hh tokens["#DD" + suffix] = dd tokens["#MO" + suffix] = mm
    tokens["#MM" + suffix] = format(pat, m) tokens["#SS" + suffix] = format(pat, s)
    tokens["#DATE" + suffix] = dd + "." + mm + "." + str(y)
    tokens["#DDMM" + suffix] = dd + "." + mm
    tokens["#MMDD" + suffix] = mm + "/" + dd
    tokens["#HHMM" + suffix] = hh + format(":%02i", m)
    tokens["#TIME" + suffix] = format(zero ? "%02i:%02i:%02i" : "%2i:%02i:%02i", h, m, s)
    zero += 1
  end
  var out = "", i = 0
  while i < size(name)
    if name[i] == "#"
      var n = 6
      while n >= 3
        var token = string.toupper(name[i..i+n-1])
        if tokens.contains(token) out += tokens[token] i += size(token) break end
        n -= 1
      end
      if n >= 3 continue end
    end
    out += name[i] i += 1
  end
  return out
end
def select_font(e, height)
  if !global.contains("font") return nil end
  var fonts = ["5x8", "6x12", "8x16", "12x24", "16x32"]
  var i = e.cx2 * 4 / 255
  while i >= 0
    try
      var face = global.font(fonts[i])
      if face.height() <= height || i == 0 return face end
    except "value_error"
    end
    i -= 1
  end
  return nil
end
def glyph(face, mask, ch)
  mask.clear()
  if face != nil face.text(mask, ch, 0, 0, 1) return end
  # Lower case letters follow the table and share the capitals' glyphs.
  var k = string.find("0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ :.,;-+/!?'_%abcdefghijklmnopqrstuvwxyz", ch)
  if k >= 49 k -= 39 end
  var rows = small[k < 0 ? 45 : k]
  var y = 0
  while y <= 4
    var bits = int(rows[y])
    var x = 0
    while x <= 2 if bits & (4 >> x) mask.set(x, y, 1) end x += 1 end
    y += 1
  end
end
newmota.gc()  # compiling this, the largest effect, leaves more garbage than any other
return [def (e, f)
  var w = f.width(), h = f.height(), now = e.support()
  if !e.call || e.data[0] != e.cx2
    var face = select_font(e, h)
    var mask = face == nil ? pixmat(3, 5, 0) : pixmat(face.width(), face.height(), 0)
    e.data = [e.cx2, face, mask, nil, nil, [], nil]
  end
  var d = e.data, mask = d[2]
  if now != d[3] || e.name != d[4]
    d[3] = now d[4] = e.name
    # The clock ticks every second; the characters change only with the text.
    var text = message(e.name, now), chars = d[5], i = 0
    if text != d[6]
      d[6] = text
      chars.clear()
      while i < size(text)
        var start = i
        i += 1
        while i < size(text) && (string.byte(text[i]) & 192) == 128 i += 1 end
        chars.push(text[start..i-1])
      end
    end
  end
  var rot = (e.cx3 & 31) * 4 / 31 - 2, swap = rot == 1 || rot == -1
  var gw = swap ? mask.height() : mask.width(), gh = swap ? mask.width() : mask.height()
  var width = (gw + 1) * size(d[5]) - 1, total = width + w
  if e.now < e.step || e.now - e.step >= 250 - e.sx * 200 / 255
    e.step = e.now
    e.aux0 = (e.aux0 + (e.o3 ? total - 1 : 1)) % total
    e.aux1 = (e.aux1 + 1) & 255
  end
  var x = width > w ? w - e.aux0 : (w - width) / 2
  var offset = e.ix * (h / 2 * 2) / 255 - h / 2
  if width <= w && (e.ix == 0 || e.ix == 255)
    var period = 5000 - e.sx * 4000 / 255
    offset = 2 * (e.now % period + 1) * h / period - h
    if !e.ix offset = -offset end
  end
  var y = offset + (h - gh) / 2
  e.fade_out(f, 255 - (e.cx1 >> 4))
  var c = e.cfi(e.aux1, 0, 255)
  var k = 0, count = size(d[5])
  while k < count
    var ch = d[5][k]
    k += 1
    if x >= w break end
    if x + gw > 0
      glyph(d[1], mask, ch)
      if !rot && !e.o1
        f.blit(mask, x, y, 255, c)
      else
        var v = 0
        while v < gh
          if e.o1
            var t = v * 255 / (gh - 1)
            c = e.pal ? pixmat.color(e.palb, t) : e.blend(e.col[0], e.col[2], t)
          end
          var u = 0
          while u < gw
            var a = u, b = v
            if rot == 1 a = gh - v - 1 b = u
            elif rot == -1 a = v b = gw - u - 1
            elif rot a = gw - u - 1 b = gh - v - 1 end
            if mask.get(a, b) f.set(x + u, y + v, c) end
            u += 1
          end
          v += 1
        end
      end
    end
    x += gw + 1
  end
end, {"only2d": true, "c1": 0, "support": "clock",
      "rev": false, "mi": false, "rY": false, "mY": false}]
