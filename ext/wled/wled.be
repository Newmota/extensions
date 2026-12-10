#@ extension:{"id":"wled","version":1,"api":1,"class":"Wled"}
#@ requires:USE_BERRY_LED_STRIP,USE_BERRY_GPIO,USE_BERRY_PERSIST
# WLED effects on a WS2812 strip: one segment over the whole strip, WLED's speed, intensity,
# palette and colour semantics. Effects are ported from WLED (EUPL-1.2), see README.md.

class Wled
  static var PKG = "/ext/wled.next/"
  # Full-saturation hue wheel as a gradient; RGB is piecewise linear between these six hues.
  # The ported effects: WLED ID and name. Each is the package member fx<ID>.be, compiled when it
  # is selected, so only the running effect takes RAM.
  static var EFFECTS = [
    [0, "Solid"], [1, "Blink"], [2, "Breathe"], [3, "Wipe"], [8, "Colorloop"], [9, "Rainbow"],
    [12, "Fade"], [13, "Theater"], [15, "Running"], [17, "Twinkle"], [18, "Dissolve"],
    [20, "Sparkle"], [40, "Scanner"], [41, "Lighthouse"], [64, "Juggle"], [65, "Palette"],
    [66, "Fire 2012"], [68, "Bpm"], [74, "Colortwinkles"], [76, "Meteor"], [79, "Ripple"],
    [87, "Glitter"], [92, "Sinelon"]
  ]
  static var WHEEL = bytes("00FF00002BFFFF005500FF008000FFFFAA0000FFD5FF00FFFFFF0000")

  var strip, sbuf, out, frame, len, bpp    # strip, its buffer, pixmat on it, effect frame, pixels, 3 or 4
  var pin, light_pin, period, last, t0, dark  # pin, Light mode, frame period (ms), timing, blanked
  var fxe                                  # current effect [id, name, fn, defaults]
  var on, bri, fx, sx, ix, cx1, cx2, cx3, o1, o2, o3, pal, col
  var palb, mapb, rampb, rampk, rotb, auxb # resolved palette, index bytes, scratch
  var now, call, step, aux0, aux1, data    # WLED's per-segment effect state
  var randt, s8                            # random palette change time, sin8 table
  var loop_fn

  def init(settings)
    import gpio
    import persist
    var lp = gpio.pin(gpio.WS2812)
    var pin = settings.find("pin", lp)
    if pin == nil || pin < 0 raise "value_error", "wled: no pin; set pin in /ext/wled.json" end
    self.pin = pin
    self.light_pin = (pin == lp)
    self.period = 1000 / settings.find("fps", 42)
    self.s8 = bytes() self.s8.resize(256)
    import math
    for i: 0 .. 255
      var v = int(math.sin(i * 6.2831853 / 256) * 32767) + 32767 + 128
      self.s8[i] = v > 65535 ? 255 : v >> 8
    end
    self.rotb = bytes() self.mapb = bytes() self.rampb = bytes() self.auxb = bytes()
    var st = persist.find("wled", {})
    self.on = st.find("on", true)
    self.bri = st.find("bri", 128)
    self.sx = st.find("sx", 128)
    self.ix = st.find("ix", 128)
    self.cx1 = st.find("c1", 128)
    self.cx2 = st.find("c2", 128)
    self.cx3 = st.find("c3", 16)
    self.o1 = st.find("o1", false)
    self.o2 = st.find("o2", false)
    self.o3 = st.find("o3", false)
    self.pal = st.find("pal", 0)
    self.col = [0xFFA000, 0, 0]
    var c = st.find("col", [])
    for i: 0 .. size(c) - 1 if i < 3 self.col[i] = self.parse_col(c[i]) end end
    self.open_strip(pin, settings)
    self.set_fx(st.find("fx", 0), false)
    if self.light_pin && self.on self.scheme14() end
    self.last = newmota.millis()
    self.t0 = self.last
    self.loop_fn = / -> self.loop()
    newmota.add_fast_loop(self.loop_fn)
    newmota.add_cmd("Fx", / c, i, p -> self.cmd_fx(p))
    newmota.add_cmd("FxSpeed", / c, i, p -> self.cmd_val("FxSpeed", "sx", p))
    newmota.add_cmd("FxIntensity", / c, i, p -> self.cmd_val("FxIntensity", "ix", p))
    newmota.add_cmd("FxPalette", / c, i, p -> self.cmd_pal(p))
    newmota.add_cmd("FxColor", / c, i, p -> self.cmd_col(i, p))
    newmota.add_cmd("Wled", / c, i, p, j -> self.cmd_wled(p, j))
  end

  def unload()
    for c: ["Fx", "FxSpeed", "FxIntensity", "FxPalette", "FxColor", "Wled"] newmota.remove_cmd(c) end
    newmota.remove_fast_loop(self.loop_fn)
    self.out.clear()
    if self.strip.busy() newmota.delay(20) end
    if !self.strip.busy() self.strip.show() end
  end

  # Own pin: settings give count, order and reverse. The Light's pin: they must match the Light.
  def open_strip(pin, settings)
    var n = settings.find("pixels", 30)
    var order = settings.find("order", "GRB")
    var rev = settings.find("reverse", false)
    if self.light_pin
      var p = newmota.cmd("Pixels")
      n = p["Pixels"]
      rev = p["PixelsReverse"] != 0
      var t = newmota.cmd("PixelType")["PixelType"]
      order = ["GRB", "GRB", "RGB", "RBG", "BRG", "BGR", "GBR"][t & 7]
      if t & 8 order = (t & 16) ? "W" + order : order + "W" end
    end
    self.strip = led_strip(pin, n, order, rev)
    self.sbuf = self.strip.buffer()
    self.len = n
    # RGBW pixels are W R G B, so the effects' 0xRRGGBB colours draw with white 0.
    self.bpp = size(order) == 4 ? 4 : 3
    self.out = pixmat(self.sbuf, n, 1, self.bpp)
    self.frame = pixmat(n, 1, self.bpp)
    self.mapb.clear()
    self.rampk = nil
    self.dark = false
  end

  def scheme14()
    if newmota.cmd("Scheme")["Scheme"] != 14 newmota.cmd("Scheme 14") end
  end

  # ---- frame loop ----

  def loop()
    var ms = newmota.millis()
    if ms - self.last < self.period return end
    self.last = ms
    var s = self.strip
    var lit = self.on && self.bri > 0
    var b = self.bri
    if self.light_pin
      lit = self.on && light.get(0, "power")
      b = light.get(0, "bri")
      if size(self.sbuf) != self.len * self.bpp   # Pixels changed the Light's strip
        self.open_strip(self.pin, {})
        self.reset()
      end
    end
    if !lit
      if !self.dark && !self.light_pin && !s.busy()
        self.out.clear() s.show() self.dark = true
      end
      return
    end
    self.dark = false
    var t = ms - self.t0
    if t < 0 || t > 0x3FFFFFFF self.t0 = ms t = 0 end
    self.now = t
    if self.pal == 1 && ms - self.randt > 5000 self.load_pal() end
    self.fxe[2](self, self.frame)
    self.call += 1
    if !s.busy()
      self.out.blit(self.frame, 0, 0, b)
      s.show()
    end
  end

  # ---- effect selection and palettes ----

  def find_fx(v)
    import string
    for e: self.EFFECTS
      if e[0] == v || (type(v) == 'string' && string.tolower(e[1]) == string.tolower(v)) return e end
    end
    return nil
  end

  # As WLED's setMode(): with defaults the effect's sx, ix, c1-c3, o1-o3 and palette apply.
  def set_fx(v, defaults)
    var e = self.find_fx(v)
    if e == nil e = self.EFFECTS[0] end
    self.fxe = nil                      # lets the previous effect be collected first
    var x = compile(self.PKG + "fx" + str(e[0]) + ".be", "file", true)()
    self.fxe = [e[0], e[1], x[0], x[1]]
    self.fx = e[0]
    var d = x[1]
    if defaults
      self.sx = d.find("sx", 128)  self.ix = d.find("ix", 128)
      self.cx1 = d.find("c1", 128) self.cx2 = d.find("c2", 128) self.cx3 = d.find("c3", 16)
      self.o1 = d.find("o1", false) self.o2 = d.find("o2", false) self.o3 = d.find("o3", false)
      if d.contains("pal") self.pal = d["pal"] end
    end
    self.reset()
    self.load_pal()
  end

  def reset()
    self.call = 0 self.step = 0 self.aux0 = 0 self.aux1 = 0 self.data = nil
    self.frame.clear()
  end

  # Resolves the palette into bytes of WLED's gradient format, as WLED's loadPalette().
  def load_pal()
    var p = self.pal
    if p == 0 p = self.fxe[3].find("pal", 6) end
    var c = self.col
    var b = bytes()
    def e(b, pos, rgb) b.add(pos, 1) b.add(rgb, -3) end
    if p == 1
      import math
      for i: 0 .. 3 e(b, i * 85, pixmat.color(nil, math.rand() & 255)) end
      self.randt = newmota.millis()
    elif p == 2
      e(b, 0, c[0])
    elif p == 3
      e(b, 0, c[0]) e(b, 85, c[0]) e(b, 170, c[1]) e(b, 255, c[1])
    elif p == 4
      e(b, 0, c[2]) e(b, 128, c[1]) e(b, 255, c[0])
    elif p == 5
      if c[2]
        e(b, 0, c[0]) e(b, 79, c[0]) e(b, 80, c[1]) e(b, 159, c[1])
        e(b, 160, c[2]) e(b, 239, c[2]) e(b, 240, c[0]) e(b, 255, c[0])
      else
        e(b, 0, c[0]) e(b, 127, c[0]) e(b, 128, c[1]) e(b, 255, c[1])
      end
    else
      b = self.read_pal(p, nil)
      if b == nil b = self.read_pal(6, nil) end
    end
    self.palb = b
  end

  # Scans palettes.bin: with an ID returns that palette's bytes, with a name its ID; with
  # neither, the list of names.
  def read_pal(id, name)
    var f = open(self.PKG + "palettes.bin", "r")
    var names = ["Default", "* Random Cycle", "* Color 1", "* Colors 1&2", "* Color Gradient", "* Colors Only"]
    var r = nil
    import string
    if name != nil
      name = string.tolower(name)
      for i: 0 .. size(names) - 1 if string.tolower(names[i]) == name r = i end end
    end
    while r == nil
      var h = f.readbytes(3)
      if size(h) < 3 break end
      var body = f.readbytes(h[1] + h[2] * 4)
      var n = body[0 .. h[1] - 1].asstring()
      if id == h[0] r = body[h[1] ..]
      elif name != nil
        if string.tolower(n) == name r = h[0] end
      elif id == nil names.push(n)
      end
    end
    f.close()
    return (id == nil && name == nil) ? names : r
  end

  # ---- helpers for effects ----

  # Index bytes i*k/len & 255 for every pixel, cached; k 255 is WLED's palette mapping.
  def ramp(k)
    if self.rampk != k || size(self.rampb) != self.len
      var b = self.rampb
      var n = self.len
      b.resize(n)
      var i = 0
      while i < n b[i] = (i * k / n) & 255 i += 1 end
      self.rampk = k
    end
    return self.rampb
  end

  # The palette p seen from index off on, wrapping from the end to the start, as WLED's
  # moving palettes do; p(x) = original((x + off) & 255).
  def rot(p, off)
    off &= 255
    var n = size(p) / 4
    if off == 0 || n < 2 return p end
    var r = self.rotb
    r.clear()
    r.add(0, 1) r.add(pixmat.color(p, off), -3)
    var i = 0
    while i < n
      var q = p[i * 4]
      if q > off r.add(q - off, 1) r.add(p.get(i * 4 + 1, -3), -3) end
      i += 1
    end
    r.add(256 - off, 1) r.add(p.get(1, -3), -3)
    i = 0
    while i < n
      var q = p[i * 4]
      if q > 0 && q < off r.add(q - off + 256, 1) r.add(p.get(i * 4 + 1, -3), -3) end
      i += 1
    end
    r.add(255, 1) r.add(pixmat.color(p, off - 1), -3)
    return r
  end

  # WLED's color_from_palette(i, true, ..., mcol): colour of pixel i over the strip.
  def cfp(i, mcol)
    if self.pal == 0 && mcol < 3 return self.col[mcol] end
    return pixmat.color(self.palb, i * 255 / self.len)
  end

  # color_from_palette(index, false, ..., mcol, bri)
  def cfi(idx, mcol, bri)
    if self.pal == 0 && mcol < 3
      return bri == 255 ? self.col[mcol] : self.blend(0, self.col[mcol], bri)
    end
    return pixmat.color(self.palb, idx & 255, bri)
  end

  # Fills the frame with the palette over the strip, or with colour mcol for palette 0.
  def fillmap(f, mcol)
    if self.pal == 0 && mcol < 3 f.fill(self.col[mcol])
    else f.palette(self.palb, self.ramp(255))
    end
  end

  # WLED's color_wheel(): the hue wheel for palette 0, else the palette.
  def wheel(pos)
    return self.pal == 0 ? pixmat.color(nil, pos & 255) : pixmat.color(self.palb, pos & 255)
  end
  def wheelpal() return self.pal == 0 ? self.WHEEL : self.palb end

  # WLED's fade_out(rate): towards colour 2, the faster the higher the rate.
  def fade_out(f, rate)
    var m = 256 / (((256 - rate) >> 1) + 1)
    f.fade(m > 255 ? 255 : m, self.col[1])
  end

  static def blend(a, b, t)
    var u = 255 - t
    return ((((a & 0xFF00FF) * u + (b & 0xFF00FF) * t) >> 8) & 0xFF00FF) |
           ((((a & 0xFF00) * u + (b & 0xFF00) * t) >> 8) & 0xFF00)
  end
  def r8() import math return math.rand() & 255 end
  def r16(n) import math return ((math.rand() & 0xFFFF) * n) >> 16 end
  def sin8(t) return self.s8[t & 255] end
  def tri8(x) x &= 255 return ((x & 0x80) ? 255 - x : x) << 1 & 255 end
  def cubic8(x)                                  # ease8InOutCubic(triwave8(x))
    var i = self.tri8(x)
    return (i * i * ((3 << 8) - (i << 1))) >> 16
  end
  def sin16(t) import math return int(math.sin((t & 0xFFFF) * 0.0000958738) * 32767) end
  def beat88(b88) return ((self.now * b88 * 280) >> 16) & 0xFFFF end
  def beatsin16(bpm, lo, hi)
    var b = self.beat88(bpm < 256 ? bpm << 8 : bpm)
    return lo + (((self.sin16(b) + 32768) * (hi - lo + 1)) >> 16)
  end
  def beatsin88(b88, lo, hi)
    return lo + (((self.sin16(self.beat88(b88)) + 32768) * (hi - lo + 1)) >> 16)
  end
  def beatsin8(bpm, lo, hi)
    var b = self.beat88(bpm < 256 ? bpm << 8 : bpm) >> 8
    return lo + ((self.sin8(b) * (hi - lo + 1)) >> 8)
  end

  # ---- commands ----

  def state()
    var c = []
    for v: self.col c.push([(v >> 16) & 255, (v >> 8) & 255, v & 255]) end
    return {"on": self.on, "bri": self.bri, "fx": self.fx, "sx": self.sx, "ix": self.ix,
            "pal": self.pal, "c1": self.cx1, "c2": self.cx2, "c3": self.cx3,
            "o1": self.o1, "o2": self.o2, "o3": self.o3, "col": c}
  end

  # Kept in persist, which writes it at a controlled restart; no flash write per command.
  def changed()
    import persist
    persist.wled = self.state()
  end

  static def int8(p)
    var v = int(p)
    return (v < 0 || v > 255 || str(v) != p) ? nil : v
  end

  def cmd_fx(p)
    import json
    if p != ""
      var e = self.find_fx(self.int8(p) != nil ? int(p) : p)
      if e == nil newmota.resp_cmnd_error() return end
      self.set_fx(e[0], true)
      self.on = true
      if self.light_pin self.scheme14() end
      self.changed()
    end
    newmota.resp_cmnd(json.dump({"Fx": self.fx, "Name": self.fxe[1]}))
  end

  def cmd_val(name, key, p)
    import json
    if p != ""
      var v = self.int8(p)
      if v == nil newmota.resp_cmnd_error() return end
      self.apply({key: v})
    end
    newmota.resp_cmnd(json.dump({name: self.state()[key]}))
  end

  def cmd_pal(p)
    import json
    if p != ""
      var v = self.int8(p)
      if v == nil v = self.read_pal(nil, p) end
      if v == nil || v > 72 newmota.resp_cmnd_error() return end
      self.apply({"pal": v})
    end
    newmota.resp_cmnd(json.dump({"FxPalette": self.pal, "Name": self.read_pal(nil, nil)[self.pal]}))
  end

  def cmd_col(i, p)
    if i < 1 || i > 3 newmota.resp_cmnd_error() return end
    if p != ""
      var v = self.parse_col(p)
      if v == nil newmota.resp_cmnd_error() return end
      var c = self.col.copy()
      c[i - 1] = v
      self.apply({"col": c})
    end
    newmota.resp_cmnd_str(format("%06X", self.col[i - 1]))
  end

  # "RRGGBB", "#RRGGBB" or "r,g,b"
  def parse_col(p)
    import string
    if type(p) == 'int' return p & 0xFFFFFF end
    if type(p) == 'instance'                      # [r, g, b] list
      return size(p) >= 3 ? ((int(p[0]) & 255) << 16) | ((int(p[1]) & 255) << 8) | (int(p[2]) & 255) : nil
    end
    var a = string.split(p, ",")
    if size(a) == 3 return self.parse_col([int(a[0]), int(a[1]), int(a[2])]) end
    if p[0] == "#" p = p[1 ..] end
    if size(p) != 6 return nil end
    var v = 0
    for k: 0 .. 5
      var d = string.find("0123456789ABCDEF", string.toupper(p[k]))
      if d < 0 return nil end
      v = (v << 4) | d
    end
    return v
  end

  # Applies WLED JSON state keys, top level or in "seg" (an object or the first of a list).
  def apply(j)
    var seg = j.find("seg")
    if type(seg) == 'instance' && classname(seg) == 'list' seg = size(seg) ? seg[0] : nil end
    if seg != nil
      for k: seg.keys() if !j.contains(k) j[k] = seg[k] end end
    end
    var pal_changed = false
    if j.contains("on")
      var v = j["on"]
      self.on = v == "t" ? !self.on : bool(v)
    end
    if j.contains("bri") self.bri = int(j["bri"]) & 255 end
    if j.contains("fx") self.set_fx(int(j["fx"]), j.find("fxdef", false)) end
    for k: ["sx", "ix", "c1", "c2", "c3"]
      if j.contains(k)
        var v = int(j[k]) & 255
        if k == "sx" self.sx = v elif k == "ix" self.ix = v
        elif k == "c1" self.cx1 = v elif k == "c2" self.cx2 = v else self.cx3 = v
        end
      end
    end
    if j.contains("o1") self.o1 = bool(j["o1"]) end
    if j.contains("o2") self.o2 = bool(j["o2"]) end
    if j.contains("o3") self.o3 = bool(j["o3"]) end
    if j.contains("pal") self.pal = int(j["pal"]) pal_changed = true end
    if j.contains("col")
      var c = j["col"]
      for i: 0 .. 2
        if i < size(c)
          var v = self.parse_col(c[i])
          if v != nil self.col[i] = v pal_changed = true end
        end
      end
    end
    if pal_changed self.load_pal() end
    self.changed()
  end

  def cmd_wled(p, j)
    import json
    if p == "effects"
      var m = {}
      for e: self.EFFECTS m[str(e[0])] = e[1] end
      newmota.resp_cmnd(json.dump({"Effects": m}))
      return
    elif p == "palettes"
      newmota.resp_cmnd(json.dump({"Palettes": self.read_pal(nil, nil)}))
      return
    elif p != ""
      if j == nil || type(j) != 'instance' || classname(j) != 'map' newmota.resp_cmnd_error() return end
      self.apply(j)
      if self.light_pin && self.on self.scheme14() end
    end
    newmota.resp_cmnd(json.dump(self.state()))
  end
end
