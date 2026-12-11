#@ extension:{"id":"ulanzi","version":1,"api":1,"class":"Ulanzi"}
#@ requires:USE_BERRY_LED_STRIP,USE_BERRY_ULP,USE_TIME,USE_TIMERS,USE_BERRY_WEBCLIENT
# Ulanzi TC001 clock: screens on the 32x8 matrix, three buttons, light sensor and battery.
# Port of berry/ScreenManager.be and autoexec.be from
# https://github.com/Staars/ulanzi-tc001-tasmota (MIT, see README.md).

class Ulanzi
  static var PKG = "/ext/ulanzi.next/"
  static var WEATHER = "ulanzi_weather"
  # The source's ULP-FSM program. Every 50 ms it stores the battery ADC (ADC1 channel 6, GPIO34)
  # in word 33, the light sensor (channel 7, GPIO35) in word 34, and the RTC inputs of the buttons
  # in words 36 and 37.
  static var ULP_CODE = "dWxwAAwAgAAAABgAAwKAcg4AANAaAAByDgAAaAAAgHIAAEB0HQAAUBAAAHAQAAB0EAAGhUAAwHITAoByDAAAaAAAgHIAAEB0IQAAUBAAAHAQAAB0EAAGhUAAwHIjAoByDAAAaBEC2C4zAoByDAAAaAkBuC5DAoByDAAAaAkB+C9TAoByDAAAaAAAALA="

  var matrixController, offscreenController
  var fonts, screens
  var brightness, color
  var currentScreen, currentScreenIdx
  var nextScreen, segueCtr, loop_50ms
  var changeCounter, autoMode
  var weather, alert_topic

  def init(settings)
    var lib = compile(self.PKG + "screens.be", "file", true)()
    self.fonts = compile(self.PKG + "fonts.be", "file", true)()
    self.screens = lib["screens"]
    var matrix_width = 32
    var matrix_height = 8
    var controller = lib["matrix"]
    # The matrix is the WS2812 Light's strip, or a pin of its own from the settings.
    import gpio
    var lp = gpio.pin(gpio.WS2812)
    var pin = settings.find("pin", lp >= 0 ? lp : 32)
    var order = "GRB", rev = false
    if pin == lp
      var p = newmota.cmd("Pixels")
      if p["Pixels"] != matrix_width * matrix_height
        raise "value_error", "ulanzi: the WS2812 Light needs Pixels 256"
      end
      rev = p["PixelsReverse"] != 0
      order = ["GRB", "GRB", "RGB", "RBG", "BRG", "BGR", "GBR"][newmota.cmd("PixelType")["PixelType"] & 7]
    end
    self.matrixController = controller(matrix_width, matrix_height, self.fonts, pin, order, rev)
    self.offscreenController = controller(matrix_width, matrix_height, self.fonts, nil, nil, nil)

    self.brightness = 40
    self.color = self.getColor()

    self.initULP()

    self.matrixController.print_string("booting", 0, 0, true, self.color, self.brightness)
    self.matrixController.draw()

    self.currentScreenIdx = 0
    self.currentScreen = self.screens[self.currentScreenIdx](self)
    self.loop_50ms = / -> self.currentScreen.loop()
    self.changeCounter = 0
    self.autoMode = true
    self.segueCtr = 0

    # As autoexec.be of the source: the weather is fetched once, 20 s after the start.
    newmota.set_timer(20000, / -> self.get_weather(), self.WEATHER)
    self.alert_topic = settings.find("alert_topic")
    if self.alert_topic
      import mqtt
      mqtt.subscribe(self.alert_topic, / topic, idx, payload -> self.alert(payload))
    end
  end

  # Removes the weather timer and the alert subscription and blanks the matrix. The ULP program
  # keeps running; the LED strip stays open, as every strip does.
  def unload()
    newmota.remove_timer(self.WEATHER)
    if self.alert_topic
      import mqtt
      mqtt.unsubscribe(self.alert_topic)
    end
    self.loop_50ms = nil
    self.currentScreen = nil
    self.nextScreen = nil
    var strip = self.matrixController.strip
    self.matrixController.clear()
    if strip.busy() newmota.delay(20) end
    if !strip.busy() strip.show() end
  end

  # Newmota calls this only before a planned restart, about a second ahead of it.
  def save_before_restart()
    self.loop_50ms = / -> nil
    self.currentScreen = nil
    self.nextScreen = nil
    self.matrixController.change_font('MatrixDisplay3x5')
    self.matrixController.clear()
    self.matrixController.print_string("Reboot...", 0, 1, true, self.color, self.brightness)
    self.matrixController.draw()
  end

  def initULP()
    import ULP
    ULP.load(bytes().fromb64(self.ULP_CODE))
    # ESP-IDF 5 bit width, the source's branch for Arduino core 3.
    ULP.adc_config(6, 3, 12) # battery
    ULP.adc_config(7, 3, 12) # light
    ULP.gpio_init(14, 0) # RTC_GPIO16, RTC_GPIO_MODE_INPUT_ONLY
    ULP.gpio_init(26, 0) # RTC_GPIO7,  RTC_GPIO_MODE_INPUT_ONLY
    ULP.gpio_init(27, 0) # RTC_GPIO17, RTC_GPIO_MODE_INPUT_ONLY
    ULP.wake_period(0, 50000) # timer register 0 - every 50 ms
    ULP.run()
  end

  def get_weather()
    import json
    var lat = newmota.cmd("Latitude")["Latitude"]
    var lon = newmota.cmd("Longitude")["Longitude"]
    var cl = webclient()
    cl.begin(format("http://api.open-meteo.com/v1/forecast?latitude=%s&longitude=%s&current=temperature_2m",
                    str(lat), str(lon)))
    if cl.GET() == 200
      self.weather = json.load(cl.get_string())
    end
    cl.close()
  end

  # Reads a member of the package as bytes.
  def read_member(name)
    var f = open(self.PKG + name, "r")
    var data = f.readbytes()
    f.close()
    return data
  end

  def load_image(name, width, height, bpp)
    return pixmat(self.read_member(name), width, height, bpp, false)
  end

  def load_anim(name, width, height, bpp)
    var buf = self.read_member(name)
    var frames = []
    var frame_len = width * height * bpp
    var pos = 0
    while pos + frame_len <= size(buf)
      frames.push(pixmat(buf[pos .. pos + frame_len - 1], width, height, bpp, false))
      pos += frame_len
    end
    return frames
  end

  def getColor()
    return 0xffffff # the source uses white with and without Wi-Fi
  end

  def change_font(font)
    self.matrixController.change_font(font)
    self.offscreenController.change_font(font)
  end

  def on_button_prev()
    self.initSegue(-1)
  end

  def on_button_action()
    import introspect
    if introspect.get(self.currentScreen, "handleActionButton") != nil
      self.currentScreen.handleActionButton()
    end
  end

  def on_button_next()
    self.initSegue(1)
  end

  # In auto mode both buttons go to the next screen that has isAuto, as in the source.
  def getNextScreenIdx(steps)
    var count = size(self.screens) - 1 # the last screen is the alert
    if self.autoMode
      import introspect
      var idx = self.currentScreenIdx
      while true
        idx += 1
        if introspect.contains(self.screens[idx % count], "isAuto")
          return idx % count
        end
      end
    end
    return (self.currentScreenIdx + steps) % count
  end

  def initSegue(steps, screenIdx)
    if screenIdx
      self.currentScreenIdx = screenIdx # alert or other override
    else
      self.currentScreenIdx = self.getNextScreenIdx(steps)
    end
    if self.currentScreenIdx <= 0 self.currentScreenIdx = 1 end # screen 0 only after a start
    self.nextScreen = self.screens[self.currentScreenIdx](self)
    self.nextScreen.render(true)
    self.segueCtr = self.matrixController.row_size
    var direction = steps > 0 ? 0 : 2
    self.loop_50ms = / -> self.doSegue(direction)
  end

  def doSegue(direction)
    self.offscreenController.matrix.scroll(direction)
    self.matrixController.matrix.scroll(direction, self.offscreenController.matrix)
    self.matrixController.draw()

    self.segueCtr -= 1
    if self.segueCtr == 0
      self.currentScreen = self.nextScreen
      self.nextScreen = nil
      self.loop_50ms = / -> self.currentScreen.loop()
      self.redraw()
    end
  end

  def autoChangeScreen()
    if !self.autoMode return end
    if self.changeCounter == self.currentScreen.duration
      self.on_button_next()
      self.changeCounter = 0
    end
    self.changeCounter += 1
  end

  def alert(message)
    self.changeCounter = 0 # prevent overlapping auto change
    self.initSegue(1, size(self.screens) - 1)
    self.nextScreen.text += message
  end

  def every_second()
    if self.segueCtr != 0 || self.currentScreen == nil return end
    self.update_brightness_from_sensor()
    self.redraw()
    self.autoChangeScreen()
  end

  def every_50ms()
    self.matrixController.flush()
    self.loop_50ms()
  end

  def every_100ms()
    if self.segueCtr != 0 || self.currentScreen == nil return end
    import ULP
    var prev = (ULP.get_mem(36) & (1 << 7)) == 0 # GPIO26, low half of the RTC inputs
    var high = ULP.get_mem(37)
    var next = (high & (1 << 0)) == 0 # GPIO14
    if !next && (high & (1 << 1)) == 0 # GPIO27
      self.on_button_action()
    end
    if prev && next
      self.autoMode = !self.autoMode
      return
    end
    if prev
      self.on_button_prev()
    elif next
      self.on_button_next()
    end
  end

  def redraw()
    self.currentScreen.render()
    self.matrixController.draw()
  end

  def update_brightness_from_sensor()
    import ULP
    import math
    var illuminance = ULP.get_mem(34) / 100
    var brightness = 10
    if illuminance > 0
      brightness = int(10 * math.log(illuminance))
    end
    if brightness < 10 brightness = 10 end
    if brightness > 128 brightness = 128 end
    self.brightness = brightness
  end
end
