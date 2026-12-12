# WLED Slow Transition, by DedeHai, FX.cpp, EUPL-1.2, see README.md.
# Snapshot 16 palette entries so changes can restart from the displayed blend.
def snapshot(palette)
  var result = bytes()
  var i = 0
  while i <= 15
    result.add(i * 16, 1)
    result.add(pixmat.color(palette, i * 16), -3)
    i += 1
  end
  result.add(255, 1)
  result.add(result.get(61, -3), -3)
  return result
end
return [def (e, f)
  if e.data == nil
    var target = snapshot(e.palb)
    e.data = {"source": e.palb, "start": target.copy(), "current": target.copy(),
              "target": target, "speed": e.sx, "changed": e.now, "complete": true,
              "progress": -1, "sweep": e.o2}
  end
  var state = e.data
  var changed = state["speed"] != e.sx
  if state["source"] != e.palb
    state["source"] = e.palb
    var target = snapshot(e.palb)
    if target.tohex() != state["target"].tohex()
      state["target"] = target
      changed = true
    end
  end
  if changed
    state["start"] = state["current"].copy()
    state["speed"] = e.sx
    state["changed"] = e.now
    state["progress"] = -1
    state["complete"] = false
  end
  if !state["complete"]
    var duration = e.sx ? e.sx * 60000 : 10000
    var elapsed = e.now - state["changed"]
    if elapsed < 0 || elapsed >= duration
      state["current"] = state["target"].copy()
      state["complete"] = true
    else
      var sweep = e.o2
      var n = sweep ? 4080 : 255
      var progress = int(real(elapsed) * n / duration)
      if progress != state["progress"] || sweep != state["sweep"]
        var current = state["current"], first = sweep ? progress % 16 : 0
        var last = sweep ? first : 15, amount = sweep ? progress / 16 : progress
        var i = first
        while i <= last
          var at = i * 4 + 1
          var from = state["start"].get(at, -3), to = state["target"].get(at, -3)
          current.set(at, amount == 0 ? from : e.blend(from, to, amount), -3)
          i += 1
        end
        current.set(65, current.get(61, -3), -3)
        state["progress"] = progress
        state["sweep"] = sweep
      end
    end
  end
  f.palette(state["current"], e.ramp(255))
end, {"pal": 2, "sx": 0, "ix": 0}]
