# Matrix controller and screens of the Ulanzi extension, run with
# compile("/ext/ulanzi.next/screens.be", "file", true)(), so nothing here becomes a global.
# Port of berry/MatrixController.be and the screen files from
# https://github.com/Staars/ulanzi-tc001-tasmota (MIT, see README.md).

# The 32x8 matrix: a pixmat on the LED strip's buffer, or an offscreen pixmat without a pin.
class MatrixController
  var strip, matrix
  var fonts, font, font_width
  var row_size, col_size
  var dirty

  def init(w, h, fonts, pin, order, rev)
    self.col_size = w
    self.row_size = h
    self.fonts = fonts
    if pin != nil
      self.strip = led_strip(pin, w * h, order, rev)
      self.matrix = pixmat(self.strip.buffer(), w, h, 3, true) # serpentine
    else
      self.matrix = pixmat(w, h, 3, true)
    end
    self.change_font('MatrixDisplay3x5')
    self.clear()
  end

  def clear()
    self.matrix.clear(0)
  end

  # Sends the frame; while the strip still sends the previous one, flush() sends it later.
  def draw()
    if self.strip == nil return end
    if self.strip.busy()
      self.dirty = true
      return
    end
    self.dirty = false
    self.strip.show()
  end

  def flush()
    if self.dirty self.draw() end
  end

  def change_font(font_key)
    self.font = self.fonts[font_key]
    self.font_width = self.font['width']
  end

  def set_matrix_pixel_color(x, y, color, brightness)
    self.matrix.set(x, y, color, brightness)
  end

  # The color scaled by brightness, as the source's blit(glyph, x, y, brightness, color) does.
  def dim(color, brightness)
    var r = ((color >> 16) & 0xFF) * brightness / 255
    var g = ((color >> 8) & 0xFF) * brightness / 255
    var b = (color & 0xFF) * brightness / 255
    return (r << 16) | (g << 8) | b
  end

  def print_char(char, x, y, collapse, color, brightness)
    import string
    if char == " "
      return self.font_width - 2
    end
    var index = string.find(self.font['chars'], char)
    if index < 0
      print("Font does not contain char: ", char)
      return 0
    end
    var height = self.font['height']
    var glyphs = self.font['glyphs']
    var at = index * (height + 2)
    var bits = glyphs[at + 2 .. at + 1 + height]
    self.matrix.blit(bits, 8, height, x, y + glyphs[at + 1], self.dim(color, brightness))
    return collapse ? glyphs[at] + 1 : self.font_width
  end

  def print_string(string, x, y, collapse, color, brightness)
    var char_offset = 0
    for i: 0..(size(string) - 1)
      if x + char_offset > 1 - self.font_width
        char_offset += self.print_char(string[i], x + char_offset, y, collapse, color, brightness)
      end
    end
  end
end

class BaseScreen
  var screenManager
  var matrixController, offscreenController
  var duration

  def init(screenManager)
    self.screenManager = screenManager
    self.matrixController = screenManager.matrixController
    self.offscreenController = screenManager.offscreenController
    self.duration = 10 # seconds until the auto change
  end

  def loop()
  end

  def render(segue)
  end
end

class StartScreen : BaseScreen
  var img_matrix

  def init(screenManager)
    super(self).init(screenManager)
    self.screenManager.change_font('MatrixDisplay3x5')
    self.img_matrix = self.screenManager.load_image("Tasmota.bin", 8, 8, 3)
  end

  def render(segue)
    var screen = segue ? self.offscreenController : self.matrixController
    screen.clear()
    screen.matrix.blit(self.img_matrix, 0, 0, self.screenManager.brightness)
    screen.print_string("...boot!", 9, 2, true, 0x444444, self.screenManager.brightness)
  end
end

class CalendarScreen : BaseScreen
  var img_matrix
  static var isAuto = true

  def init(screenManager)
    super(self).init(screenManager)
    self.screenManager.change_font('MatrixDisplay3x5')
    self.img_matrix = self.screenManager.load_image("cal.bin", 8, 8, 3)
  end

  def showImg(screen)
    screen.matrix.blit(self.img_matrix, 0, 0, self.screenManager.brightness)
    screen.matrix.blit(self.img_matrix, 1, 0, self.screenManager.brightness) # one pixel wider
  end

  def drawBars(screen)
    var wd = newmota.time_dump(newmota.rtc()["local"])["weekday"]
    var i = 10
    var day = 0
    while i < 30
      var color = day == wd ? self.screenManager.color : (self.screenManager.color / 5)
      screen.matrix.set(i, 7, color, self.screenManager.brightness)
      screen.matrix.set(i + 1, 7, color, self.screenManager.brightness)
      i += 3
      day += 1
    end
  end

  def render(segue)
    var screen = segue ? self.offscreenController : self.matrixController
    screen.clear()
    self.showImg(screen)
    self.drawBars(screen)
    var rtc = newmota.rtc()
    screen.print_string(newmota.strftime('%d', rtc['local']), 1, 2, true, 0x101010,
                        self.screenManager.brightness)
    screen.print_string(newmota.strftime('%H:%M', rtc['local']), 12, 1, true,
                        self.screenManager.color, self.screenManager.brightness)
  end
end

class BatteryScreen : BaseScreen
  var showVoltage

  def init(screenManager)
    super(self).init(screenManager)
    self.screenManager.change_font('MatrixDisplay3x5')
    self.showVoltage = false
  end

  def handleActionButton()
    self.showVoltage = !self.showVoltage
  end

  def render(segue)
    import ULP
    var screen = segue ? self.offscreenController : self.matrixController
    screen.clear()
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
    screen.print_string(bat_str, x_offset, 2, true, self.screenManager.color,
                        self.screenManager.brightness)
  end
end

class BasicScreen : BaseScreen
  var showSecondsDots

  def init(screenManager)
    super(self).init(screenManager)
    self.screenManager.change_font('TinyUnicode')
    self.showSecondsDots = false
  end

  def handleActionButton()
    self.showSecondsDots = !self.showSecondsDots
  end

  def render(segue)
    var screen = segue ? self.offscreenController : self.matrixController
    screen.clear()
    var rtc = newmota.rtc()
    screen.print_string(newmota.strftime('%H:%M', rtc['local']), 1, 0, false,
                        self.screenManager.color, self.screenManager.brightness)
    if !self.showSecondsDots return end
    var current_seconds = newmota.time_dump(rtc['local'])['sec']
    var seconds_brightness = self.screenManager.brightness >> 1
    var color = self.screenManager.color
    if current_seconds >= 12 screen.set_matrix_pixel_color(0, 0, color, seconds_brightness) end
    if current_seconds >= 24 screen.set_matrix_pixel_color(31, 0, color, seconds_brightness) end
    if current_seconds >= 36 screen.set_matrix_pixel_color(31, 7, color, seconds_brightness) end
    if current_seconds >= 48 screen.set_matrix_pixel_color(0, 7, color, seconds_brightness) end
  end
end

class WeatherScreen : BaseScreen
  var frames, img_idx
  static var isAuto = true

  def init(screenManager)
    super(self).init(screenManager)
    self.screenManager.change_font('MatrixDisplay3x5')
    self.frames = self.screenManager.load_anim("weather.bin", 8, 8, 3)
    self.img_idx = 0
  end

  def loop()
    self.img_idx += 1
    if self.img_idx >= size(self.frames) self.img_idx = 0 end
    self.showImg(self.matrixController)
    self.matrixController.draw()
  end

  def showImg(screen)
    screen.matrix.blit(self.frames[self.img_idx], 0, 0, self.screenManager.brightness)
  end

  def render(segue)
    var screen = segue ? self.offscreenController : self.matrixController
    screen.clear()
    self.showImg(screen)
    var weather = self.screenManager.weather
    if weather == nil return end # not fetched yet
    var temperature = weather['current']['temperature_2m']
    var x_offset = 10
    if temperature < 10 x_offset += 4 end
    screen.print_string(format("%.1f`C", temperature), x_offset, 2, true,
                        self.screenManager.color, self.screenManager.brightness)
  end
end

class NetScreen : BaseScreen
  static var pageSize = 8
  static var pageDisplayTime = 2
  static var modes = ['rssi', 'ip', 'mac']
  var modeIdx, page, displayTimeCounter

  def init(screenManager)
    super(self).init(screenManager)
    self.screenManager.change_font('MatrixDisplay3x5')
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

  def render(segue)
    var screen = segue ? self.offscreenController : self.matrixController
    screen.clear()
    var x_offset = 1
    var wifi_str
    var _pageSize = self.pageSize
    var mode = self.modes[self.modeIdx]
    # newmota.wifi() has the IP only while connected; the signal and the MAC come from Status.
    var ip = newmota.wifi().find("ip")
    if ip != nil
      if mode == "ip"
        wifi_str = ip
      elif mode == "rssi"
        x_offset += 3
        var wifi = newmota.cmd("Status 11").find("StatusSTS", {}).find("Wifi", {})
        wifi_str = str(wifi.find("Signal", "?")) + " dBm"
      else
        wifi_str = newmota.cmd("Status 5").find("StatusNET", {}).find("Mac", "???")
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
    screen.print_string(wifi_str, x_offset, 2, true, self.screenManager.color,
                        self.screenManager.brightness)
  end
end

class ImgScreen : BaseScreen
  var frames, img_idx
  static var isAuto = true

  def init(screenManager)
    super(self).init(screenManager)
    self.screenManager.change_font('MatrixDisplay3x5')
    self.frames = self.screenManager.load_anim("red_eye.bin", 8, 8, 3)
    self.img_idx = 0
  end

  def loop()
    self.img_idx += 1
    if self.img_idx >= size(self.frames) self.img_idx = 0 end
    self.showImg(self.matrixController)
    self.matrixController.draw()
  end

  def showImg(screen)
    screen.matrix.blit(self.frames[self.img_idx], 0, 0, self.screenManager.brightness)
  end

  def render(segue)
    var screen = segue ? self.offscreenController : self.matrixController
    screen.clear()
    self.showImg(screen)
    screen.print_string(newmota.strftime('%H:%M', newmota.rtc()['local']), 12, 2, true,
                        self.screenManager.color, self.screenManager.brightness)
  end
end

class AlertScreen : BaseScreen
  var textPosition, text
  var scrollsLeft
  var img_matrix
  var can_render

  def init(screenManager)
    super(self).init(screenManager)
    self.screenManager.change_font('TinyUnicode')
    self.textPosition = 0
    self.text = " >> Demo alert !! >>"
    self.duration = 20
    self.img_matrix = self.screenManager.load_image("caution.bin", 8, 8, 3)
    self.can_render = true
  end

  def loop()
    if self.can_render return end
    self.offscreenController.matrix.scroll(1)
    self.matrixController.matrix.scroll(1, self.offscreenController.matrix)
    self.matrixController.draw()
    self.scrollsLeft -= 1
    if self.scrollsLeft > 0 return end
    self.nextChar()
  end

  def showImg(screen)
    screen.matrix.blit(self.img_matrix, 0, 0, self.screenManager.brightness)
    screen.matrix.blit(self.img_matrix, 12, 0, self.screenManager.brightness)
  end

  def nextChar()
    self.offscreenController.clear()
    self.scrollsLeft = self.offscreenController.print_char(
      self.text[self.textPosition], 0, 0, true,
      self.screenManager.color, self.screenManager.brightness
    ) + 1
    self.textPosition += 1
    if self.textPosition == (size(self.text) - 1) self.textPosition = 0 end
  end

  def render(segue)
    if !self.can_render return end
    var screen = segue ? self.offscreenController : self.matrixController
    screen.clear()
    self.showImg(screen)
    self.scrollsLeft = 8
    self.can_render = false
  end
end

return {
  "matrix": MatrixController,
  # In the source's order; StartScreen is shown once, AlertScreen only on an alert.
  "screens": [StartScreen, CalendarScreen, BatteryScreen, BasicScreen, WeatherScreen,
              NetScreen, ImgScreen, AlertScreen],
}
