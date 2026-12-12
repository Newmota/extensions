# WLED BeatSin simulation (util.cpp, EUPL-1.2, see README.md), or live Newmota audio.
# Observe an existing spectrum session. Starting one would take over the I2S input.
var spectrum
try
  import audio
  spectrum = audio.spectrum
except "import_error"
  spectrum = nil
end
var bands = bytes()
bands.resize(17)
# The spectrum frame the bands hold (-1: the simulation), and when a stopped spectrum was
# last polled; it is polled once a second.
var frame = -1, idle
return def (e)
  if spectrum != nil && (idle == nil || newmota.millis() - idle >= 1000)
    var status = spectrum.status()
    if status["running"]
      idle = nil
      if status.find("frames") == frame return bands end
      # Map the available logarithmic bands to 16 bins and -80..-20 dBFS to 0..255.
      var db = spectrum.bands()["db"], n = size(db), peak = 0
      if n
        var i = 0
        while i <= 15
          var start = i*n / 16, stop = (i+1)*n / 16, level = db[start]
          var j = start + 1
          while j < stop
            if db[j] > level level = db[j] end
            j += 1
          end
          var v = int((level + 80) * 4.25)
          bands[i] = v < 0 ? 0 : (v > 255 ? 255 : v)
          if bands[i] > peak peak = bands[i] end
          i += 1
        end
        bands[16] = peak
        frame = status.find("frames")
        return bands
      end
    else
      idle = newmota.millis()
    end
  end
  frame = -1
  var i = 0
  while i <= 15 bands[i] = e.beatsin8(120 / (i + 1), 0, 255) i += 1 end
  bands[16] = bands[8]
  return bands
end
