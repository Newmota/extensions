# Run from the repository root in a host Berry VM with Newmota's native pixmat.
# Stand-ins cover firmware-only services. No hardware is opened.
import global
import introspect
import json

class Host
  static var pixels = {"Pixels": 12, "PixelsHeight": 3, "PixelsAlternate": 1, "PixelsReverse": 1}
  static var now = 100
  static var reply
  static def cmd(c)
    if c == "Pixels" return Host.pixels end
    if c == "PixelType" return {"PixelType": 0} end
    assert(c == "Scheme")
    return {"Scheme": 14}
  end
  static def resp_cmnd(s) assert(size(s) <= 1024) Host.reply = json.load(s) end
  static def add_fast_loop(f) end
  static def add_cmd(c, f) end
  static var valid = true
  static def rtc(k) return k == "valid" ? Host.valid : 11045 end
  static def time_dump(epoch)
    return {"year": 2026, "month": 12, "day": 12, "weekday": 6, "hour": 3, "min": 4, "sec": 5}
  end
  static def millis() return Host.now end
  static def get(i, k) return k == "power" ? true : 255 end
end
class Strip
  var b, reverse, shown
  def init(pin, n, order, rev)
    self.b = bytes()
    self.b.resize(n * size(order))
    self.reverse = rev
    self.shown = 0
  end
  def buffer() return self.b end
  def busy() return false end
  def show() self.shown += 1 end
end
class GPIO
  static var WS2812 = 4
  static def pin(p) return p end
end
class Persistent
  static var wled
  static def find(k, d) return Persistent.wled == nil ? d : Persistent.wled end
end
global.newmota = Host
global.light = Host
global.led_strip = Strip
introspect.setmodule("gpio", GPIO)
introspect.setmodule("persist", Persistent)
compile("ext/wled/wled.be", "file")()
var Engine = global.Wled
Engine.PKG = "ext/wled/"

def tick(e)
  Host.now += 40
  e.loop()
end
def check(e, expected)
  var w = e.frame.width()
  for i: 0 .. e.len - 1 e.frame.set(i % w, i / w, i + 1) end
  e.render(255)
  assert(size(expected) == e.count)
  for i: 0 .. e.count - 1 assert(e.out.get(i, 0) == expected[i], format("pixel %i", i)) end
end

var e = Engine({})
var EFFECTS = []
e.effects(def (id, name) EFFECTS.push(id) EFFECTS.push(name) end)
assert(e.strip.reverse)
check(e, [1,5,9,10,6,2,3,7,11,12,8,4])
e.cmd_wled("info", nil)
var leds = Host.reply["leds"]
assert(leds["count"] == 12 && leds["matrix"]["w"] == 4 && leds["matrix"]["h"] == 3)
e.cmd_wled("effects", nil)
var catalog = Host.reply["Effects"]
var page = 1
while Host.reply.contains("Next")
  page += 1
  assert(Host.reply["Next"] == "effects " + str(page))
  e.cmd_wled(Host.reply["Next"], nil)
  for id: Host.reply["Effects"].keys()
    assert(!catalog.contains(id))
    catalog[id] = Host.reply["Effects"][id]
  end
end
assert(size(catalog) * 2 == size(EFFECTS))
assert(page > 2)
for i: 0 .. size(catalog) - 1
  assert(catalog[str(EFFECTS[i * 2])] == EFFECTS[i * 2 + 1])
end
assert(e.find_fx("pAcIfIcA")[0] == 101)
e.geometry(3, false)
e.reset()
check(e, [1,5,9,2,6,10,3,7,11,4,8,12])
e.apply({"seg": [{"rev": true, "rY": true}]})
check(e, [12,8,4,11,7,3,10,6,2,9,5,1])
e.apply({"rev": false, "rY": false, "tp": true})
check(e, [1,2,3,4,5,6,7,8,9,10,11,12])
e.apply({"tp": false, "mi": true, "mY": true})
check(e, [1,3,1,2,4,2,2,4,2,1,3,1])
e.apply({"mi": false, "mY": false, "seg": {"m12": 1}})
check(e, [3,2,1,3,2,1,3,2,1,3,2,1])
e.apply({"m12": 2})
check(e, [1,2,3,2,2,3,3,3,4,4,4,5])
e.apply({"m12": 3})
check(e, [1,2,3,2,2,3,3,3,3,4,4,4])
e.apply({"m12": 4})
assert(e.len == 16)
tick(e)
assert(Engine({}).state()["m12"] == 4)
e.apply({"fx": 66, "fxdef": true, "m12": 3})
assert(e.len == 4)
e.set_fx(66, true)
assert(e.frame.width() == 4 && e.frame.height() == 3 && e.state()["m12"] == 1)
e.ix = 255
for blur: [0, 3, 32, 63, 64, 128, 255]
  e.cx2 = blur
  tick(e)
end
e.set_fx(153, true)
e.apply({"sx": 255, "ix": 255, "o1": true, "col": ["FF0000", "00FF00"]})
tick(e)
var x = 0
while e.frame.get(x, 0) != 0xFF0000 && x < e.width x += 1 end
assert(x < e.width)
tick(e)
assert(e.frame.get(x, 1) == 0xFF0000 && e.frame.get(x, 0) == 0x00FF00)
# Pixels is read once at load; a later change is left alone until the extension reloads.
Host.pixels["PixelsHeight"] = 4
e.cmd_wled("info", nil)
assert(Host.reply["leds"]["matrix"]["h"] == 3)
Host.pixels["Pixels"] = 11
var shown = e.strip.shown
e.sbuf.resize(33)
tick(e)
assert(e.strip.shown == shown && e.count == 12)
Host.pixels["PixelsHeight"] = 3
e = Engine({})
assert(e.count == 11)
check(e, [1,5,9,10,6,2,3,7,11,8,4])

Persistent.wled = nil
var rgbw = Engine({"pin": 5, "pixels": 6, "height": 2, "order": "WGRB", "alternate": true})
check(rgbw, [1,4,5,2,3,6])
rgbw.frame.fill(0xFF0000)
rgbw.render(128)
assert(rgbw.out.get(0, 0) == 0x800000)
var line = Engine({"pin": 5, "pixels": 5})
assert(line.offsets == nil && line.len == 5)
line.set_fx(153, true)
line.bri = 255
tick(line)
assert(line.out.get(4, 0) == line.col[0])
line.apply({"mi": true, "rev": true})
check(line, [3,2,1,2,3])

# Every shipped effect must load and run on small, typical and maximum layouts.
Persistent.wled = nil
for shape: [[1,1], [2,1], [30,1], [4,2], [64,8], [256,8], [512,16], [512,513]]
  var test = Engine({"pin": 5, "pixels": shape[0], "height": shape[1], "alternate": true})
  for i: 0 .. size(EFFECTS) / 2 - 1
    test.set_fx(EFFECTS[i * 2], true)
    for k: 0 .. 9 tick(test) end
    test.pal = 11
    test.load_pal()
    test.sx = 255 test.ix = 255 test.o1 = true test.o2 = true test.o3 = true
    for k: 0 .. 9 tick(test) end
  end
end
# Each physical LED must read a complete pixel, even on a partial final column.
for shape: [[11,3], [12,3], [5,4], [4,2], [9,3], [32,5], [512,511], [512,16], [512,2]]
  var test = Engine({"pin": 5, "pixels": shape[0], "height": shape[1], "alternate": true})
  for opts: 0 .. 31
    for mode: 0 .. 4
      test.apply({"rev": opts & 1, "rY": opts & 2, "tp": opts & 4,
                  "mi": opts & 8, "mY": opts & 16, "m12": mode})
      tick(test)
      for i: 0 .. test.count - 1
        var off = test.offsets.get(i * 2, 2)
        assert(off >= 0 && off < test.len * test.bpp && off % test.bpp == 0)
        assert(test.out.get(i, 0) != 0)
      end
    end
  end
end
# The pinned WLED util.cpp supplies these 2D and 3D perlin8 and 3D perlin16 results.
var noise = compile("ext/wled/noise.be", "file", true)()
assert(noise(-1229215147, -333350992) == 173)
assert(noise(-1229215147, -333350992, 1073882959) == 120)
assert(noise(-1229215147, -333350992, 1073882959, true) == 41198)
assert(noise(787180642, 19169369, 1595796964, true) == 36115)

# Exercise clock defaults, a fixed local time, token expansion and the small fallback font.
Persistent.wled = nil
var panel = Engine({"pin": 5, "pixels": 225, "height": 15})
panel.cmd_fx("220")
assert(Host.reply["Name"] == "Analog Clock 2D" && panel.o1 && panel.o2)
tick(panel)
assert(panel.frame.get(7, 7) == panel.col[0])
assert(panel.frame.get(9, 7) == panel.col[0])
Host.valid = false
tick(panel)
assert(panel.frame.get(0, 0) == panel.col[0])
Host.valid = true
panel.apply({"rev":true, "mi":true, "rY":true, "mY":true})
panel.apply({"seg": {"fx":122, "fxdef":true, "n":"#hhmm0", "rev":true}})
assert(panel.mapping["rev"] && !panel.mapping["mi"] && !panel.mapping["rY"] && !panel.mapping["mY"])
tick(panel)
assert(panel.state()["n"] == "#hhmm0" && panel.data[5].concat() == "03:04")
panel.apply({"n": "A"})
tick(panel)
assert(panel.frame.get(7, 5) == panel.col[0])
panel.apply({"n": "", "o1":true, "c3":8})
tick(panel)
assert(panel.data[5].concat() == "Dec 12, 2026 3:04:05")

# A palette change fades from the displayed RGB color over the configured interval.
var strip_fx = Engine({"pin":5, "pixels":30})
strip_fx.apply({"fx":219, "fxdef":true, "col":["FF0000"]})
tick(strip_fx)
assert(strip_fx.frame.get(0, 0) == 0xFF0000)
strip_fx.apply({"col":["0000FF"]})
tick(strip_fx)
Host.now += 4960
tick(strip_fx)
var middle = strip_fx.frame.get(0, 0)
assert((middle >> 16) > 120 && (middle & 255) > 120)
Host.now += 4990
tick(strip_fx)
assert(strip_fx.frame.get(0, 0) == 0x0000FF)

# SOS starts with three dots followed by the inter-letter gap.
strip_fx.apply({"fx":221, "fxdef":true, "n":"SOS"})
strip_fx.now = 0
strip_fx.fxe[2](strip_fx, strip_fx.frame)
for i: 0 .. 7
  assert(bool(strip_fx.frame.get(i, 0)) == (i == 0 || i == 2 || i == 4))
end

# A horizontal blinker must advance to a vertical blinker. Advance past the initial pause.
panel.set_fx(172, true)
tick(panel)
panel.data.clear() panel.data.resize(225) panel.frame.clear()
for x: 6 .. 8 panel.data[7*15 + x] = 1 panel.frame.set(x, 7, 0xFF00) end
Host.now += 1400
tick(panel)
for i: 0 .. 224
  assert((panel.data[i] & 1) == int(i % 15 == 7 && i / 15 >= 6 && i / 15 <= 8))
end

# Exercise 1xN and Nx1 virtual frames on physical 2D panels with all sliders at their extremes.
for tp: [false, true]
  var thin = Engine({"pin":5, "pixels":16, "height":2, "order":"RGBW"})
  for i: 0 .. size(EFFECTS) / 2 - 1
    thin.apply({"fx":EFFECTS[i * 2], "fxdef":true, "tp":tp, "mi":true, "mY":true})
    for k: [0,255]
      thin.sx = k thin.ix = k thin.cx1 = k thin.cx2 = k thin.cx3 = k
      thin.o1 = bool(k) thin.o2 = bool(k) thin.o3 = bool(k)
      tick(thin)
      tick(thin)
    end
  end
end

# An existing spectrum session takes precedence. A stopped or empty one falls back to BeatSin.
class Spectrum
  static var running = true
  static var db = [-80, -50, -20]
  static def status() return {"running": Spectrum.running} end
  static def bands() return {"db": Spectrum.db} end
end
class Audio
  static var spectrum = Spectrum
end
introspect.setmodule("audio", Audio)
panel.set_fx(139, true)
tick(panel)
var bands = panel.support(panel)
assert(bands[0] == 0 && bands[8] == 127 && bands[15] == 255 && bands[16] == 255)
assert(panel.frame.get(0, 14) == 0 && panel.frame.get(14, 14) != 0)
Spectrum.running = false
bands = panel.support(panel)
assert(bands[0] == panel.beatsin8(120, 0, 255) && bands[16] == bands[8])
Spectrum.running = true
Spectrum.db = []
bands = panel.support(panel)
assert(bands[0] == panel.beatsin8(120, 0, 255))

print("WLED geometry, output and", size(EFFECTS) / 2, "effects passed")
