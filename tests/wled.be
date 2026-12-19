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
  static def gc() end
  static var valid = true
  static def rtc(k) return k == "valid" ? Host.valid : 11045 end
  static def time_dump(epoch)
    return {"year": 2026, "month": 12, "day": 12, "weekday": 6, "hour": 3, "min": 4, "sec": 5}
  end
  static def millis() return Host.now end
  static def get(i, k) return k == "power" ? true : 255 end
end
class Strip
  var b, reverse, shown, bpp
  def init(pin, n, order, rev)
    # On the Light's pin (GPIO.WS2812 below) led_strip borrows the Light's strip as it is.
    if pin == 4 n = Host.pixels["Pixels"] order = "GRB" rev = Host.pixels["PixelsReverse"] != 0 end
    self.bpp = size(order)
    self.b = bytes()
    self.b.resize(n * self.bpp)
    self.reverse = rev
    self.shown = 0
  end
  def buffer() return self.b end
  def busy() return false end
  def show() self.shown += 1 end
  def pixel_count() return size(self.b) / self.bpp end
  def pixel_size() return self.bpp end
end
class GPIO
  static var WS2812 = 4
  static def pin(p) return p end
end
class Persistent
  static var wled, wled_settings
  static def find(k, d) return Persistent.(k) == nil ? d : Persistent.(k) end
end
global.newmota = Host
global.light = Host
global.led_strip = Strip
introspect.setmodule("gpio", GPIO)
introspect.setmodule("persist", Persistent)
compile("ext/wled/wled.be", "file")()
var Engine = global.Wled
Engine.PKG = "ext/wled/"

def engine(settings)
  Persistent.wled_settings = settings
  return Engine()
end
def tick(e)
  Host.now += 40
  e.loop()
end
def checked_tick(e)
  var selected = e.fx, calls = e.call
  tick(e)
  assert(e.fx == selected && e.call == calls+1, format("effect %i at frame %i", selected, calls))
end
def check(e, expected)
  var w = e.frame.width()
  for i: 0 .. e.len - 1 e.frame.set(i % w, i / w, i + 1) end
  e.render(255)
  assert(size(expected) == e.count)
  for i: 0 .. e.count - 1 assert(e.out.get(i, 0) == expected[i], format("pixel %i", i)) end
end

# A full matrix with no transform or 1D mapping blits into a serpentine pixmat over the strip
# buffer without a table. Each LED gets the frame pixel of its row-order position, odd rows
# reversed with alternate, scaled as set(..., b) scales it in the table loop.
def serpentine(e, b, fill)
  var w = e.width, ref = pixmat(1, 1, e.bpp), seed = 7
  assert(e.offsets == nil && e.view.width() == w && e.view.height() == e.height)
  if fill
    for y: 0 .. e.height - 1
      for x: 0 .. w - 1
        seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF
        e.view.set(x, y, seed)
      end
    end
  end
  e.render(b)
  for i: 0 .. e.count - 1
    var y = i / w, x = i % w
    if e.alternate && (y & 1) x = w - 1 - x end
    ref.set(0, 0, e.view.get(x, y), b)
    assert(e.out.get(i, 0) == ref.get(0, 0), format("LED %i", i))
  end
end

var e = engine({})
var EFFECTS = []
e.effects(def (id, name) EFFECTS.push(id) EFFECTS.push(name) end)
assert(e.strip.reverse)
assert(e.offsets == nil)
check(e, [1,2,3,4,8,7,6,5,9,10,11,12])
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
assert(size(catalog) == 217 && size(catalog) * 2 == size(EFFECTS))
for id: 0 .. 221
  var omitted = id == 53 || id == 77 || (id >= 169 && id <= 171)
  assert(catalog.contains(str(id)) == !omitted)
end
assert(page > 2)
for i: 0 .. size(catalog) - 1
  assert(catalog[str(EFFECTS[i * 2])] == EFFECTS[i * 2 + 1])
end
assert(e.find_fx("pAcIfIcA")[0] == 101)
e.geometry(3, false)
e.reset()
assert(e.offsets == nil)
check(e, [1,2,3,4,5,6,7,8,9,10,11,12])
e.apply({"seg": [{"rev": true, "rY": true}]})
check(e, [12,11,10,9,8,7,6,5,4,3,2,1])
e.apply({"rev": false, "rY": false, "tp": true})
check(e, [1,4,7,10,2,5,8,11,3,6,9,12])
e.apply({"tp": false, "mi": true, "mY": true})
check(e, [1,2,2,1,3,4,4,3,1,2,2,1])
e.apply({"mi": false, "mY": false, "seg": {"m12": 1}})
check(e, [3,3,3,3,2,2,2,2,1,1,1,1])
e.apply({"m12": 2})
check(e, [1,2,3,4,2,2,3,4,3,3,4,5])
e.apply({"m12": 3})
check(e, [1,2,3,4,2,2,3,4,3,3,3,4])
e.apply({"m12": 4})
assert(e.len == 16)
tick(e)
assert(engine({}).state()["m12"] == 4)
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
# Pixels is read at load and again when the count changes, which the strip buffer follows; a
# layout change alone waits for the extension to reload.
Host.pixels["PixelsHeight"] = 4
tick(e)
e.cmd_wled("info", nil)
assert(Host.reply["leds"]["matrix"]["h"] == 3)
Host.pixels["Pixels"] = 11
Host.pixels["PixelsHeight"] = 3
var shown = e.strip.shown
e.sbuf.resize(33)
tick(e)
assert(e.strip.shown == shown + 1 && e.count == 11 && e.offsets != nil)
check(e, [1,2,3,4,8,7,6,5,9,10,11])

Persistent.wled = nil
var rgbw = engine({"pin": 5, "pixels": 6, "height": 2, "order": "WGRB", "alternate": true})
assert(rgbw.offsets == nil)
check(rgbw, [1,2,3,6,5,4])
rgbw.frame.fill(0xFF0000)
rgbw.render(128)
assert(rgbw.out.get(0, 0) == 0x800000)
# An odd short last row is reversed as in the serpentine pixmat: it starts at the right edge.
var short = engine({"pin": 5, "pixels": 7, "height": 2, "alternate": true})
assert(short.offsets != nil)
check(short, [1,2,3,4,8,7,6])
short.geometry(2, false)
short.reset()
check(short, [1,2,3,4,5,6,7])
# The blit matches the row order for RGB and RGBW, both alternate settings and dimmed output,
# with a 1D frame in row order and with a 2D frame. Fire 2012 and Soap read their frame bytes
# row by row; the frame stays separate from the serpentine strip.
for order: ["GRB", "WGRB"]
  for alt: [false, true]
    for shape: [[12,3], [64,8], [6,2]]
      var full = engine({"pin": 5, "pixels": shape[0], "height": shape[1], "order": order, "alternate": alt})
      for b: [255, 128, 1, 0] serpentine(full, b, true) end
      full.set_fx(153, true)
      assert(full.view == full.frame)
      for b: [255, 77] serpentine(full, b, true) end
      for id: [66, 125]
        full.set_fx(id, true)
        full.ix = 255
        for k: 0 .. 4 tick(full) end
        assert(full.frame.width() == full.width && full.frame.height() == full.height)
        serpentine(full, 200, false)
        var lit = 0
        for i: 0 .. full.count - 1 if full.out.get(i, 0) lit += 1 end end
        assert(lit > 0)
      end
    end
  end
end
var line = engine({"pin": 5, "pixels": 5})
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
  var test = engine({"pin": 5, "pixels": shape[0], "height": shape[1], "alternate": true})
  for i: 0 .. size(EFFECTS) / 2 - 1
    test.set_fx(EFFECTS[i * 2], true)
    for k: 0 .. 9 checked_tick(test) end
    test.pal = 11
    test.load_pal()
    test.sx = 255 test.ix = 255 test.o1 = true test.o2 = true test.o3 = true
    for k: 0 .. 9 checked_tick(test) end
  end
end
# Each physical LED must read a complete pixel, even on a partial final column.
for shape: [[11,3], [12,3], [5,4], [4,2], [9,3], [32,5], [512,511], [512,16], [512,2]]
  var test = engine({"pin": 5, "pixels": shape[0], "height": shape[1], "alternate": true})
  for opts: 0 .. 31
    for mode: 0 .. 4
      test.apply({"rev": opts & 1, "rY": opts & 2, "tp": opts & 4,
                  "mi": opts & 8, "mY": opts & 16, "m12": mode})
      tick(test)
      if test.offsets == nil
        assert(opts == 0 && mode == 0 && test.count == test.width * test.height)
      else
        for i: 0 .. test.count - 1
          assert(test.offsets.get(i * 2, 2) < test.len)
        end
      end
      for i: 0 .. test.count - 1 assert(test.out.get(i, 0) != 0) end
    end
  end
end
# The pinned WLED util.cpp supplies these 2D and 3D perlin8 and 3D perlin16 results.
var noise = compile("ext/wled/noise.be", "file", true)()
assert(noise(-1229215147, -333350992) == 173)
assert(noise(-1229215147, -333350992, 1073882959) == 120)
assert(noise(-1229215147, -333350992, 1073882959, true) == 41198)
assert(noise(787180642, 19169369, 1595796964, true) == 36115)
# 1D, wide 2D and the lattice edge: as at the pinned commit, only perlin8 wraps the next
# lattice coordinate; perlin16 steps from 0xFFFF to 0x10000.
assert(noise(40000) == 203)
assert(noise(-1229215147) == 169)
assert(noise(787180642, nil, nil, true) == 31414)
assert(noise(-12345, nil, nil, true) == 32803)
assert(noise(787180642, 19169369, nil, true) == 27866)
assert(noise(0, -32768, nil, true) == 14281)
assert(noise(65535, 65535, 65535) == 131)
assert(noise(-1, -1, -1, true) == 33143)

# Exercise clock defaults, a fixed local time, token expansion and the small fallback font.
Persistent.wled = nil
var panel = engine({"pin": 5, "pixels": 225, "height": 15})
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
var strip_fx = engine({"pin":5, "pixels":30})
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
  var thin = engine({"pin":5, "pixels":16, "height":2, "order":"RGBW"})
  for i: 0 .. size(EFFECTS) / 2 - 1
    thin.apply({"fx":EFFECTS[i * 2], "fxdef":true, "tp":tp, "mi":true, "mY":true})
    for k: [0,255]
      thin.sx = k thin.ix = k thin.cx1 = k thin.cx2 = k thin.cx3 = k
      thin.o1 = bool(k) thin.o2 = bool(k) thin.o3 = bool(k)
      checked_tick(thin)
      checked_tick(thin)
    end
  end
end

# An existing spectrum session takes precedence. A stopped or empty one falls back to BeatSin.
class Spectrum
  static var running = true
  static var db = [-80, -50, -20]
  static var frames = 0, hz = 1280
  static def status() return {"running": Spectrum.running, "frames": Spectrum.frames, "peak_hz": Spectrum.hz} end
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
Spectrum.frames += 1
bands = panel.support(panel)
assert(bands[0] == panel.beatsin8(120, 0, 255))

# Sound state is local to an effect, with smoothed volume, frequency and a single onset
# for each new spectrum frame. Switching effects or resetting geometry discards state.
Spectrum.running = true
Spectrum.db = [-80,-80,-80]
Spectrum.frames += 1
panel.set_fx(128,true)
checked_tick(panel)
assert(panel.support(panel)[16] == 0)
Spectrum.db = [-20,-80,-80]
Spectrum.frames += 1
checked_tick(panel)
bands = panel.support(panel)
assert(bands[16] == 255 && bands[17] > 0 && bands.get(20,2) == 1280)
# The consumed onset must not repeat even if the device supplies the same frame for seconds.
for i: 0 .. 10
  checked_tick(panel)
  assert(panel.support(panel)[18] == 0)
end
panel.set_fx(148,true)
checked_tick(panel)
assert(panel.data != nil)
panel.set_fx(0,true)
assert(panel.data == nil && panel.support == nil)

# Directly exercise the particle integrator: weak gravity accumulates despite drag,
# signed velocities move both ways, collision separates particles and wrap stays visible.
var pool_test = engine({"pin":5,"pixels":8})
var Pool = compile("ext/wled/particles.be","file",true)()
var pool = Pool(pool_test,4,false)
var particle = pool.spawn(128,0,0,0,100,100,0)
pool.advance(1,0,255,1,1,255)
assert(pool.b.geti(particle+8,2) == 1)
pool.advance(1,0,255,1,1,255)
assert(pool.b.geti(particle+8,2) == 2)
pool.advance(-3,0,255,1,1,255)
assert(pool.b.geti(particle+8,2) == -1)
var second = pool.spawn(pool.b.geti(particle,4),0,1,0,100,100,0)
pool.collide(48,255)
assert(pool.b.geti(second,4) != pool.b.geti(particle,4))
pool.b.set(particle,pool.xmax,4)
pool.b.set(particle+8,32,2)
pool.advance(0,0,256,2,1,255)
pool.render(pool_test,pool_test.frame,255,0,false,false)
assert(pool_test.frame.get(0,0) != 0 && pool_test.frame.get(7,0) != 0)

# Audio scrolling inserts before shifting (except Matripix), in both byte formats.
Persistent.wled = nil
for order: ["GRB","WGRB"]
  for n: [1,5,6]
    var shifted = engine({"pin":5,"pixels":n,"order":order})
    for id: [129,131,137,138,140,159]
      shifted.set_fx(id,true)
      for i: 0 .. n-1 shifted.frame.set(i,0,i+1) end
      var a = bytes()
      a.resize(22)
      a[4] = 255 a[15] = 255 a[16] = 255 a[17] = 255
      a.set(20,440,2)
      shifted.now = Host.now
      shifted.support[1](shifted,shifted.frame,a)
      var mid = n/2, c = shifted.frame.get(id == 138 ? 0 : (id == 131 || id == 140 ? n-1 : mid),0)
      for i: 0 .. n-1
        var expected
        if id == 131 expected = i == n-1 ? c : i+2
        elif id == 140 expected = i >= n-2 ? c : i+2
        elif id == 138 expected = i <= 1 ? c : i
        else expected = i >= mid-1 && i <= mid+1 ? c : (i < mid ? i+2 : i) end
        assert(shifted.frame.get(i,0) == expected,format("audio shift %i width %i pixel %i",id,n,i))
      end
    end
  end
end

var ps = engine({"pin":5,"pixels":32})

# A full Hourglass cycle must progress without relying on pool exhaustion.
ps.set_fx(207,true)
var flips = 0, dir = ps.aux0, released = 0
for k: 0 .. 799
  checked_tick(ps)
  if ps.aux0 != dir
    assert(released == 1+ps.ix*ps.data.n/256)
    flips += 1 dir = ps.aux0 released = 0
    if flips == 2 break end
  elif ps.aux1 != released
    released = ps.aux1
    assert(ps.step-ps.now == (dir ? 100 : 500))
  end
end
assert(flips == 2 && ps.call > 120)
ps.set_fx(207,true)
ps.o2 = false
for k: 0 .. 9 checked_tick(ps) end
assert(ps.aux1 == 0)
ps.o2 = true ps.ix = 1
checked_tick(ps)
assert(ps.aux1 == 1)
ps.ix = 200
# The engine resets its effect clock periodically. A deadline from the previous
# clock epoch must not stall releases.
ps.step = 0x3FFFFFFF
checked_tick(ps)
assert(ps.aux1 == 2)

# Drips must produce fragments even when a frame crosses the bottom by more than
# a pixel. With Splash zero, only the original drop survives to fade.
for splash: [220,0]
  ps.set_fx(202,true)
  ps.cx1 = splash
  var fragments = false
  for k: 0 .. 39
    checked_tick(ps)
    var b = ps.data.b
    for i: 0 .. ps.data.n-1
      var at = i*16
      if b[at+12] && b[at+13] != 200
        if splash fragments = true
        else assert(b[at+13] == 30) end
      end
    end
  end
  assert(fragments == bool(splash))
end

# Starburst's fragment hues survive rendering, including Colorful's random hues.
ps.set_fx(211,true)
ps.o2 = true
checked_tick(ps)
var reference = pixmat(ps.len,1,ps.bpp)
ps.data.render(ps,reference,75,ps.cx2,false,false)
for i: 0 .. ps.len-1 assert(ps.frame.get(i,0) == reference.get(i,0)) end

# Sonic Boom uses its selected bin, even on a global onset. Position 63 is the
# center; beat-stepped positions move only on a new rising threshold crossing.
ps.set_fx(215,true)
ps.data = ps.support(ps,48,false)
var beat = bytes()
beat.resize(22)
ps.data.sound = def (e) return beat end
beat[18] = 1 beat[15] = 255
checked_tick(ps)
assert(ps.aux1 == 0 && ps.data.cursor == 0)
beat[0] = 255
checked_tick(ps)
assert(ps.aux1 == 1 && ps.aux0 == ps.data.xmax*63/127)
ps.cx2 = 200
beat[0] = 0
checked_tick(ps)
var position = ps.aux0
beat[0] = 255
checked_tick(ps)
assert(ps.aux0 != position)
position = ps.aux0
checked_tick(ps)
assert(ps.aux0 == position)
beat[0] = 0
checked_tick(ps)
ps.cx2 = 255
beat[0] = 255
checked_tick(ps)
assert(ps.aux0 >= 0 && ps.aux0 < ps.data.xmax)

ps.set_fx(216,true)
checked_tick(ps)
assert(ps.data.sound == nil)
ps.o3 = true
checked_tick(ps)
assert(ps.data.sound != nil)
ps.o3 = false
checked_tick(ps)

# Long runs exercise repeated emissions, aging, collisions and wrapping. The 2D and 1D
# effects release their pool on geometry changes and every switch. Verify that every pool
# stays inside its byte budget and produces visible output over time.
Spectrum.running = false
for order: ["GRB","WGRB"]
  var part = engine({"pin":5,"pixels":64,"height":8,"order":order})
  for id: 187 .. 217
    part.set_fx(id,true)
    if id >= 202 && id != 217
      part.apply({"m12":0})
    end
    var visible = false, first
    for k: 0 .. 119
      checked_tick(part)
      if !k first = part.data end
      assert(part.data == first && size(part.data.b) <= 48*16)
      if !visible
        for i: 0 .. part.len-1
          if part.frame.get(i%part.frame.width(),i/part.frame.width()) visible = true break end
        end
      end
    end
    assert(visible,format("particle %i remained dark",id))
    part.reset()
    assert(part.data == nil)
    checked_tick(part)
    assert(part.data != first)
    part.set_fx(0,true)
    assert(part.data == nil && part.support == nil)
  end
end

# A command chain may change Pixels and select an effect before the next frame: the effect
# starts on the new geometry, which the strip buffer already follows.
Persistent.wled = nil
Host.pixels = {"Pixels": 256, "PixelsHeight": 16, "PixelsAlternate": 1, "PixelsReverse": 0}
var chain = engine({})
assert(chain.width == 16 && chain.height == 16 && chain.offsets == nil)
Host.pixels["Pixels"] = 128 Host.pixels["PixelsHeight"] = 8
chain.sbuf.resize(128 * 3)
chain.cmd_fx("0")
assert(chain.count == 128 && chain.width == 16 && chain.height == 8 && chain.offsets == nil)
shown = chain.strip.shown
tick(chain)
assert(chain.strip.shown == shown + 1 && chain.out.get(127, 0) == chain.col[0])

# A selection that fails raises its error and leaves Solid without a frame. The loop stays
# callable and the next selection works. Package replaces members by files that are no Berry
# code or do not exist. It stands for PKG, which the engine joins piece by piece.
import string
class Package
  static var swap = {}
  var name
  def init(name) self.name = name end
  def +(s)
    var joined = self.name + s
    if string.find(joined, ".") < 0 return Package(joined) end
    return "ext/wled/" + Package.swap.find(joined, joined)
  end
end
def fails(f)
  try
    f()
  except .. as err, msg
    return err
  end
  return nil
end
def stopped(e)
  assert(e.view == nil && e.frame == nil && e.dst == nil && e.offsets == nil)
  assert(e.support == nil && e.data == nil)
  e.cmd_fx("")
  assert(Host.reply["Fx"] == 0 && Host.reply["Name"] == "Solid" && e.state()["fx"] == 0)
  var n = e.strip.shown, ref = pixmat(1, 1, e.bpp)
  ref.set(0, 0, e.col[0], e.light_pin ? 255 : e.bri)
  tick(e)
  assert(e.strip.shown == n + 1)
  for i: 0 .. e.count - 1 assert(e.out.get(i, 0) == ref.get(0, 0)) end
end
def recovers(e)
  Package.swap = {}
  e.cmd_fx("42")
  assert(Host.reply["Fx"] == 42 && Host.reply["Name"] == "Fireworks")
  assert(Persistent.wled["fx"] == 42)
  var n = e.strip.shown
  tick(e)
  assert(e.view != nil && e.call == 1 && e.strip.shown == n + 1)
end
Engine.PKG = Package("")
for order: ["GRB", "WGRB"]
  Persistent.wled = nil
  var broken = engine({"pin": 5, "pixels": 32, "height": 4, "order": order, "alternate": true})
  recovers(broken)
  # The effect itself, by Fx and by JSON. The saved state keeps the last effect that loaded.
  Package.swap = {"fx124.be": "README.md"}
  assert(fails(/ -> broken.cmd_fx("124")) == "syntax_error")
  assert(Persistent.wled["fx"] == 42)
  stopped(broken)
  assert(fails(/ -> broken.cmd_fx("Distortion Waves")) == "syntax_error")
  stopped(broken)
  recovers(broken)
  Package.swap = {"fx124.be": "README.md"}
  assert(fails(/ -> broken.cmd_wled("{", {"seg": {"fx": 124, "fxdef": true}})) == "syntax_error")
  assert(Persistent.wled["fx"] == 42)
  stopped(broken)
  recovers(broken)
  # Its helper, the palettes and the catalog.
  Package.swap = {"noise.be": "README.md"}
  assert(fails(/ -> broken.cmd_fx("125")) == "syntax_error")
  stopped(broken)
  recovers(broken)
  Package.swap = {"palettes.bin": "missing.bin"}
  assert(fails(/ -> broken.cmd_fx("124")) != nil)
  stopped(broken)
  recovers(broken)
  Package.swap = {"effects.txt": "missing.txt"}
  assert(fails(/ -> broken.cmd_wled("{", {"fx": 124})) != nil)
  stopped(broken)
  recovers(broken)
  # The layout, for a mapping change alone and with an effect. Without the transform the
  # built-in Solid gets a frame again.
  Package.swap = {"layout.be": "README.md"}
  assert(fails(/ -> broken.cmd_wled("{", {"tp": true})) == "syntax_error")
  stopped(broken)
  assert(fails(/ -> broken.cmd_fx("124")) == "syntax_error")
  stopped(broken)
  broken.cmd_wled("{", {"tp": false})
  tick(broken)
  assert(broken.view != nil && broken.fx == 0 && broken.out.get(31, 0) != 0)
  recovers(broken)
  # An effect that raises while it runs, as when its setup finds no memory, stops for a second.
  broken.fxe[2] = def (e, f) raise "memory_error", "injected" end
  tick(broken)
  Host.now += 1000
  stopped(broken)
  recovers(broken)
end
# A saved effect that does not load must not keep the extension from starting.
Persistent.wled = {"fx": 124, "pal": 1}
Package.swap = {"fx124.be": "README.md"}
var restarted = engine({"pin": 5, "pixels": 32, "height": 4})
stopped(restarted)
Package.swap = {}
restarted.apply({"tp": true})
tick(restarted)
assert(restarted.view != nil && restarted.fx == 0)
recovers(restarted)
# The layout fails in the loop when Pixels changes the count.
Persistent.wled = nil
Host.pixels = {"Pixels": 128, "PixelsHeight": 8, "PixelsAlternate": 1, "PixelsReverse": 0}
var resized = engine({})
recovers(resized)
Host.pixels["Pixels"] = 127
resized.sbuf.resize(127 * 3)
Package.swap = {"layout.be": "README.md"}
tick(resized)
assert(resized.count == 127)
Host.now += 1000
stopped(resized)
recovers(resized)
assert(resized.offsets != nil)
Engine.PKG = "ext/wled/"

print("WLED geometry, output and", size(EFFECTS) / 2, "effects passed")
