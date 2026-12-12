# WLED "Pacifica" (ID 101), ported from mode_pacifica() in wled00/FX.cpp,
# EUPL-1.2, see README.md. Returns [function(engine, frame), defaults].
return [def (e, f)
  var n = e.len
  if e.data == nil
    # Layer starts, built-in layer palettes (each entry is [index, R, G, B]), then per-frame
    # scales, levels and phases. WLED's palettes are gamma 2.0 inverted; these are their colours
    # after WLED's gamma 2.2 output, since Newmota sends colours without gamma correction.
    e.data = [[0,0,0,0], [
      bytes("0000040610000308200002093000020B4000020E5000020F60007311700073148000001690000018A0000022B000002CC0000035D0000040E0114F45F023A549"),
      bytes("0000040610000308200002093000020B4000020E5000020F60007311700073148000001690000018A0000022B000002CC0000035D0000040E00A584BF016BA58"),
      bytes("000002071000020C20000411300005174000071C500008226000092870000A2D80000C3390000E3AA0001149B0001459C000186AD0001C79E00E3ABAF01C59FF")
    ], [0, 0, 788, 660], [0, 0, 0, 0], [0, 0, 0, 0]]
  end
  var start = e.data[0], palettes = e.data[1], scales = e.data[2], levels = e.data[3], phases = e.data[4]
  # WLED's (now >> 2) + ((now * speed) >> 7) in uint32: the product wraps at 2^32.
  var now = e.now, dt = (e.period >> 2) + ((e.period * e.sx) >> 7)
  e.now = (now >> 2) + (((now * e.sx) >> 7) & 0x1FFFFFF)
  var d1 = dt * e.beatsin16(3, 179, 269) / 256, d2 = dt * e.beatsin16(4, 179, 269) / 256
  start[0] = (start[0] + d1 * e.beatsin88(1011, 10, 13)) & 65535
  start[1] = (start[1] - ((d1 + d2) / 2) * e.beatsin88(777, 8, 11)) & 65535
  start[2] = (start[2] - d1 * e.beatsin88(501, 5, 7)) & 65535
  start[3] = (start[3] - d2 * e.beatsin88(257, 4, 6)) & 65535
  scales[0] = (e.beatsin16(3, 2816, 3584) >> 1) + 20 scales[1] = (e.beatsin16(4, 1536, 2304) >> 1) + 20
  levels[0] = e.beatsin8(10, 70, 130) levels[1] = e.beatsin8(17, 40, 80)
  levels[2] = e.beatsin8(9, 10, 38) levels[3] = e.beatsin8(8, 10, 28)
  phases[0] = -e.beat88(301) phases[1] = e.beat88(401) phases[2] = -e.beat88(503) phases[3] = e.beat88(601)
  var but = e.beatsin8(9, 55, 65), wave = e.beat88(7 << 8) >> 8
  e.now = now
  var i = 0
  while i < n
    var r = 2, g = 6, b = 10, j = 0
    while j < 4                                # a while loop allocates no range per pixel
      var scale = ((e.sin16(phases[j] + (120 + e.ix) * i) + 32768) * scales[j] >> 16) + scales[j]
      var index = ((e.sin16(start[j] + scale * i) + 32768) * 240) >> 16
      var p = e.pal ? e.palb : palettes[j > 2 ? 2 : j]
      var c = pixmat.color(p, index, levels[j])
      r += c >> 16 g += (c >> 8) & 255 b += c & 255
      j += 1
    end
    var threshold = but + e.sin8(wave) * 20 / 256
    wave += 7
    var extra = (r + g + b) / 3 - threshold
    if extra > 0 r += extra g += extra * 2 b += extra * 4 end
    f.set(i, 0, ((r > 255 ? 255 : r) << 16) | ((g > 255 ? 255 : g) << 8) | (b > 255 ? 255 : b))
    i += 1
  end
end, {"pal": 51}]
