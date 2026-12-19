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
bands.resize(22)
# The spectrum frame the bands hold (-1: the simulation), and when a stopped spectrum was
# last polled; it is polled once a second.
var frame = -1, idle
var average = 0, smooth = 0, peak_at = -1000, last_call = -1, last_now = -1, live = false
# The additional bytes are smoothed volume, a per-update onset, log-frequency hue,
# and a 16-bit dominant frequency. Keep bins and volume at their original offsets.
def derived(e, hz, fresh, is_live)
  import math
  var v = bands[16]
  if !fresh && live == is_live && last_now == e.now && e.call >= last_call return bands end
  if live != is_live || e.call < last_call || e.now < last_now || (e.call == 0 && last_call >= 0 && e.now != last_now)
    smooth = 0 average = 0 peak_at = -1000
  end
  live = is_live
  last_call = e.call last_now = e.now
  if fresh smooth = (smooth*3 + v + 2)/4 end
  bands[17] = smooth
  bands[18] = int(fresh && v > 35 && v > average+28 && e.now-peak_at >= 160)
  if bands[18] peak_at = e.now end
  if fresh average = (average*15 + v + 8)/16 end
  hz = math.max(1,math.min(65535,hz))
  bands[19] = math.max(0,math.min(255,int((math.log10(hz)-1.78)*132)))
  bands.set(20,hz,2)
  return bands
end
return def (e)
  import math
  if spectrum != nil && (idle == nil || newmota.millis() - idle >= 1000)
    var status = spectrum.status()
    if status["running"]
      idle = nil
      if status.find("frames") != nil && status.find("frames") == frame && e.call >= last_call && e.now >= last_now && e.call != 0
        return derived(e, bands.get(20,2), false, true)
      end
      # Map the available logarithmic bands to 16 bins and -80..-20 dBFS to 0..255.
      var values = spectrum.bands(), db = values["db"], n = size(db), peak = 0, strongest = 0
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
          if bands[i] > peak peak = bands[i] strongest = i end
          i += 1
        end
        bands[16] = peak
        frame = status.find("frames")
        var hz = status.find("peak_hz", 0)
        if !hz
          var centers = values.find("hz")
          hz = centers == nil ? int(60 * math.pow(1.37, strongest)) : centers[strongest*n/16]
        end
        return derived(e,hz,true,true)
      end
    else
      idle = newmota.millis()
    end
  end
  frame = -1
  var i = 0
  while i <= 15 bands[i] = e.beatsin8(120 / (i + 1), 0, 255) i += 1 end
  bands[16] = bands[8]
  var strongest = 0
  for j: 1 .. 15 if bands[j] > bands[strongest] strongest = j end end
  return derived(e,int(60*math.pow(1.37,strongest)),true,false)
end
