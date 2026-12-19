# Screens of the Ulanzi extension, run with compile("/ext/ulanzi.next/screens.be", "file", true),
# so nothing here becomes a global. The chunk returns a function that builds the screen objects
# once; the screen manager keeps them.
# Port of the screen files and the text drawing of berry/MatrixController.be from
# https://github.com/Staars/ulanzi-tc001-tasmota (MIT, see README.md).
#
# render(m) draws into m, the manager's frame or, before a slide, its offscreen frame, at full
# colour; the manager applies the brightness when it sends the frame.

class BaseScreen
  static var FRAME = 192 # bytes of one 8x8 RGB frame
  var screenManager
  var font
  var duration
  var auto  # the next screen in auto mode
  var image # the package member of the screen's 8x8 image, or nil
  var img   # the image's current frame, only while the screen is shown
  var file  # the open member while an image of several frames is shown

  def init(screenManager, font)
    self.screenManager = screenManager
    self.font = screenManager.fonts[font]
    self.duration = 10 # seconds until the auto change
  end

  # The manager calls enter() when the screen is shown and leave() when it goes. enter() reads
  # the image's first frame; a file of several frames stays open and next_frame() reads one
  # frame after the other, so no image is held while its screen is not shown.
  def enter()
    if self.image != nil
      var f = open(self.screenManager.PKG + self.image, "r")
      self.img = pixmat(f.readbytes(self.FRAME), 8, 8, 3)
      if f.size() > self.FRAME
        self.file = f
      else
        f.close()
      end
    end
    self.activate()
  end

  def leave()
    if self.file != nil
      self.file.close()
      self.file = nil
    end
    self.img = nil
  end

  # Reads the next frame into img, after the last one the first again.
  def next_frame()
    var f = self.file
    if f.tell() == f.size() f.seek(0) end # a Tamp member restarts its stream
    self.img._buf = f.readbytes(self.FRAME)
  end

  # Called by enter(); resets what the source's new screen object reset.
  def activate()
  end

  def handleActionButton()
  end

  def loop()
  end

  def render(m)
    m.clear()
    self.paint(m)
  end

  def paint(m)
  end

  def print_char(m, char, x, y, collapse, color)
    import string
    var font = self.font
    if char == " "
      return font['width'] - 2
    end
    var index = string.find(font['chars'], char)
    if index < 0
      return 0
    end
    var height = font['height']
    var glyphs = font['glyphs']
    var at = index * (height + 2)
    var rows = self.screenManager.glyph
    rows.setbytes(0, glyphs, at + 2, height)
    m.blit(rows, 8, height, x, y + glyphs[at + 1], color)
    return collapse ? glyphs[at] + 1 : font['width']
  end

  def print_string(m, string, x, y, collapse, color)
    var char_offset = 0
    var width = self.font['width']
    var i = 0
    while i < size(string)
      if x + char_offset > 1 - width
        char_offset += self.print_char(m, string[i], x + char_offset, y, collapse, color)
      end
      i += 1
    end
  end
end

class StartScreen : BaseScreen
  def init(screenManager)
    super(self).init(screenManager, 'MatrixDisplay3x5')
    self.image = "Tasmota.bin"
  end

  def paint(m)
    m.blit(self.img, 0, 0)
    self.print_string(m, "...boot!", 9, 2, true, 0x444444)
  end
end

class CalendarScreen : BaseScreen
  def init(screenManager)
    super(self).init(screenManager, 'MatrixDisplay3x5')
    self.auto = true
    self.image = "cal.bin"
  end

  def showImg(m)
    m.blit(self.img, 0, 0)
    m.blit(self.img, 1, 0) # one pixel wider
  end

  def drawBars(m, now)
    var wd = (now / 86400 + 4) % 7 # 1970-01-01 was a Thursday
    var color = self.screenManager.color
    var i = 10
    var day = 0
    while i < 30
      m.fill(day == wd ? color : color / 5, i, 7, 2, 1)
      i += 3
      day += 1
    end
  end

  def paint(m)
    self.showImg(m)
    var now = newmota.rtc("local")
    self.drawBars(m, now)
    self.print_string(m, newmota.strftime('%d', now), 1, 2, true, 0x101010)
    self.print_string(m, newmota.strftime('%H:%M', now), 12, 1, true, self.screenManager.color)
  end
end

class BatteryScreen : BaseScreen
  var showVoltage

  def init(screenManager)
    super(self).init(screenManager, 'MatrixDisplay3x5')
  end

  def activate()
    self.showVoltage = false
  end

  def handleActionButton()
    self.showVoltage = !self.showVoltage
  end

  def paint(m)
    import ULP
    var value = ULP.get_mem(33)
    var x_offset = 2
    var bat_str
    if self.showVoltage
      bat_str = str(value) + "mV" # the raw ADC reading, as in the source
      x_offset += 3
    else
      var min = 2000
      var max = 2700
      if value < min value = min end
      if value > max value = max end
      value = int(((value - min) * 100) / (max - min))
      bat_str = 'BAT' + format("%3d", value) + "%"
    end
    self.print_string(m, bat_str, x_offset, 2, true, self.screenManager.color)
  end
end

class BasicScreen : BaseScreen
  var showSecondsDots

  def init(screenManager)
    super(self).init(screenManager, 'TinyUnicode')
  end

  def activate()
    self.showSecondsDots = false
  end

  def handleActionButton()
    self.showSecondsDots = !self.showSecondsDots
  end

  def paint(m)
    var now = newmota.rtc("local")
    var color = self.screenManager.color
    self.print_string(m, newmota.strftime('%H:%M', now), 1, 0, false, color)
    if !self.showSecondsDots return end
    var current_seconds = now % 60
    # Half the brightness of the digits, as in the source.
    if current_seconds >= 12 m.set(0, 0, color, 128) end
    if current_seconds >= 24 m.set(31, 0, color, 128) end
    if current_seconds >= 36 m.set(31, 7, color, 128) end
    if current_seconds >= 48 m.set(0, 7, color, 128) end
  end
end

class NetScreen : BaseScreen
  static var pageSize = 8
  static var pageDisplayTime = 2
  static var modes = ['rssi', 'ip', 'mac']
  var modeIdx, page, displayTimeCounter

  def init(screenManager)
    super(self).init(screenManager, 'MatrixDisplay3x5')
  end

  def activate()
    self.modeIdx = 0
    self.page = 0
    self.displayTimeCounter = 0
  end

  def handleActionButton()
    self.modeIdx = (self.modeIdx + 1) % size(self.modes)
    self.page = 0
    self.displayTimeCounter = 0
  end

  # Splits a string into chunks of chunkSize characters.
  def split(value, chunkSize)
    var output = []
    var i = 0
    while i < size(value)
      output.push(value[i .. i + chunkSize - 1])
      i += chunkSize
    end
    return output
  end

  def paint(m)
    var x_offset = 1
    var wifi_str
    var _pageSize = self.pageSize
    var mode = self.modes[self.modeIdx]
    var ip = newmota.wifi("ip") # only while connected
    if ip != nil
      if mode == "ip"
        wifi_str = ip
      elif mode == "rssi"
        x_offset += 3
        wifi_str = str(newmota.wifi("rssi")) + " dBm"
      else
        wifi_str = newmota.wifi("mac")
        _pageSize += 1
      end
    else
      x_offset += 6
      wifi_str = "DOWN"
    end

    if size(wifi_str) > self.pageSize
      var splitStr = self.split(wifi_str, _pageSize)
      if self.page >= size(splitStr) self.page = 0 end
      wifi_str = splitStr[self.page]
      self.displayTimeCounter = (self.displayTimeCounter + 1) % (self.pageDisplayTime + 1)
      if self.displayTimeCounter == self.pageDisplayTime
        self.page = (self.page + 1) % size(splitStr)
      end
    else
      self.page = 0
      self.displayTimeCounter = 0
    end
    self.print_string(m, wifi_str, x_offset, 2, true, self.screenManager.color)
  end
end

# An 8x8 image with a label beside it. A file of several 8x8 frames one after the other
# animates, one frame per loop step; a still image is drawn when the screen is shown and again
# only when the label changes.
class ImgScreen : BaseScreen
  var label, x # label(self) returns the text or nil and may move x
  var shown, painted

  def init(screenManager, image, x, label)
    super(self).init(screenManager, 'MatrixDisplay3x5')
    self.auto = true
    self.image = image
    self.x = x
    self.label = label
  end

  def activate()
    self.painted = false
  end

  def loop()
    if self.file == nil return end
    self.next_frame()
    self.showImg(self.screenManager.frame)
    self.screenManager.draw()
  end

  def showImg(m)
    m.blit(self.img, 0, 0)
  end

  def render(m)
    var text = self.label(self)
    if self.painted && text == self.shown return end
    self.painted = true
    self.shown = text
    m.clear()
    self.showImg(m)
    if text != nil
      self.print_string(m, text, self.x, 2, true, self.screenManager.color)
    end
  end
end

class AlertScreen : BaseScreen
  var textPosition, text
  var scrollsLeft
  var can_render

  def init(screenManager)
    super(self).init(screenManager, 'TinyUnicode')
    self.duration = 20
    self.image = "caution.bin"
  end

  def activate()
    self.textPosition = 0
    self.text = " >> Demo alert !! >>"
    self.can_render = true
  end

  def loop()
    if self.can_render return end
    var mgr = self.screenManager
    mgr.off.scroll(1)
    mgr.frame.scroll(1, mgr.off)
    mgr.draw()
    self.scrollsLeft -= 1
    if self.scrollsLeft > 0 return end
    self.nextChar()
  end

  def showImg(m)
    m.blit(self.img, 0, 0)
    m.blit(self.img, 12, 0)
  end

  def nextChar()
    var off = self.screenManager.off
    off.clear()
    self.scrollsLeft = self.print_char(off, self.text[self.textPosition], 0, 0, true,
                                       self.screenManager.color) + 1
    self.textPosition += 1
    if self.textPosition == (size(self.text) - 1) self.textPosition = 0 end
  end

  def render(m)
    if !self.can_render return end
    m.clear()
    self.showImg(m)
    self.scrollsLeft = 8
    self.can_render = false
  end
end

# In the source's order; StartScreen is shown once, AlertScreen only on an alert.
return def (mgr)
  return [
    StartScreen(mgr), CalendarScreen(mgr), BatteryScreen(mgr), BasicScreen(mgr),
    ImgScreen(mgr, "weather.bin", 10, def (s)
      var weather = mgr.weather
      if weather == nil return nil end # not fetched yet
      var temperature = weather['current']['temperature_2m']
      s.x = temperature < 10 ? 14 : 10
      return format("%.1f`C", temperature)
    end),
    NetScreen(mgr),
    ImgScreen(mgr, "red_eye.bin", 12, / s -> newmota.strftime('%H:%M', newmota.rtc("local"))),
    AlertScreen(mgr),
  ]
end
