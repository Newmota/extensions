# wled

217 WLED effects and 73 palette choices for a WS2812 RGB or RGBW strip or matrix. One
segment covers the whole output. The port follows [WLED at `47023f4`](https://github.com/wled/WLED/tree/47023f4/wled00)
for effect IDs, parameters and defaults.

The extension targets 42 frames per second. Each effect draws into a `pixmat`. On a strip, and
on a full matrix without segment options or a 1D mapping, a native `blit` copies the frame with
brightness applied, on a matrix into a serpentine `pixmat` over the strip buffer. Transformed
layouts, 1D mappings onto a matrix and a short last row use a lookup table of two bytes per
physical LED, which the native `remap` follows with brightness applied. Actual frame
rate depends on the processor, LED count and effect. The driver sends frames only when idle.

## Effects

| ID | Name |
| --- | --- |
| 0 | Solid |
| 1 | Blink |
| 2 | Breathe |
| 3 | Wipe |
| 4 | Wipe Random |
| 5 | Random Colors |
| 6 | Sweep |
| 7 | Dynamic |
| 8 | Colorloop |
| 9 | Rainbow |
| 10 | Scan |
| 11 | Scan Dual |
| 12 | Fade |
| 13 | Theater |
| 14 | Theater Rainbow |
| 15 | Running |
| 16 | Saw |
| 17 | Twinkle |
| 18 | Dissolve |
| 19 | Dissolve Rnd |
| 20 | Sparkle |
| 21 | Sparkle Dark |
| 22 | Sparkle+ |
| 23 | Strobe |
| 24 | Strobe Rainbow |
| 25 | Strobe Mega |
| 26 | Blink Rainbow |
| 27 | Android |
| 28 | Chase |
| 29 | Chase Random |
| 30 | Chase Rainbow |
| 31 | Chase Flash |
| 32 | Chase Flash Rnd |
| 33 | Rainbow Runner |
| 34 | Colorful |
| 35 | Traffic Light |
| 36 | Sweep Random |
| 37 | Chase 2 |
| 38 | Aurora |
| 39 | Stream |
| 40 | Scanner |
| 41 | Lighthouse |
| 42 | Fireworks |
| 43 | Rain |
| 44 | Tetrix |
| 45 | Fire Flicker |
| 46 | Gradient |
| 47 | Loading |
| 48 | Rolling Balls |
| 49 | Fairy |
| 50 | Two Dots |
| 51 | Fairytwinkle |
| 52 | Running Dual |
| 54 | Chase 3 |
| 55 | Tri Wipe |
| 56 | Tri Fade |
| 57 | Lightning |
| 58 | ICU |
| 59 | Multi Comet |
| 60 | Scanner Dual |
| 61 | Stream 2 |
| 62 | Oscillate |
| 63 | Pride 2015 |
| 64 | Juggle |
| 65 | Palette |
| 66 | Fire 2012 |
| 67 | Colorwaves |
| 68 | Bpm |
| 69 | Fill Noise |
| 70 | Noise 1 |
| 71 | Noise 2 |
| 72 | Noise 3 |
| 73 | Noise 4 |
| 74 | Colortwinkles |
| 75 | Lake |
| 76 | Meteor |
| 78 | Railway |
| 79 | Ripple |
| 80 | Twinklefox |
| 81 | Twinklecat |
| 82 | Halloween Eyes |
| 83 | Solid Pattern |
| 84 | Solid Pattern Tri |
| 85 | Spots |
| 86 | Spots Fade |
| 87 | Glitter |
| 88 | Candle |
| 89 | Fireworks Starburst |
| 90 | Fireworks 1D |
| 91 | Bouncing Balls |
| 92 | Sinelon |
| 93 | Sinelon Dual |
| 94 | Sinelon Rainbow |
| 95 | Popcorn |
| 96 | Drip |
| 97 | Plasma |
| 98 | Percent |
| 99 | Ripple Rainbow |
| 100 | Heartbeat |
| 101 | Pacifica |
| 102 | Candle Multi |
| 103 | Solid Glitter |
| 104 | Sunrise |
| 105 | Phased |
| 106 | Twinkleup |
| 107 | Noise Pal |
| 108 | Sine |
| 109 | Phased Noise |
| 110 | Flow |
| 111 | Chunchun |
| 112 | Dancing Shadows |
| 113 | Washing Machine |
| 114 | Rotozoomer |
| 115 | Blends |
| 116 | TV Simulator |
| 117 | Dynamic Smooth |
| 118 | Spaceships |
| 119 | Crazy Bees |
| 120 | Ghost Rider |
| 121 | Blobs |
| 122 | Scrolling Text |
| 123 | Drift Rose |
| 124 | Distortion Waves |
| 125 | Soap |
| 126 | Octopus |
| 127 | Waving Cell |
| 128 | Pixels |
| 129 | Pixelwave |
| 130 | Juggles |
| 131 | Matripix |
| 132 | Gravimeter |
| 133 | Plasmoid |
| 134 | Puddles |
| 135 | Midnoise |
| 136 | Noisemeter |
| 137 | Freqwave |
| 138 | Freqmatrix |
| 139 | GEQ |
| 140 | Waterfall |
| 141 | Freqpixels |
| 142 | Binmap |
| 143 | Noisefire |
| 144 | Puddlepeak |
| 145 | Noisemove |
| 146 | Noise2D |
| 147 | Perlin Move |
| 148 | Ripple Peak |
| 149 | Firenoise |
| 150 | Squared Swirl |
| 151 | PacMan |
| 152 | DNA |
| 153 | Matrix |
| 154 | Metaballs |
| 155 | Freqmap |
| 156 | Gravcenter |
| 157 | Gravcentric |
| 158 | Gravfreq |
| 159 | DJ Light |
| 160 | Funky Plank |
| 161 | Shimmer |
| 162 | Pulser |
| 163 | Blurz |
| 164 | Drift |
| 165 | Waverly |
| 166 | Sun Radiation |
| 167 | Colored Bursts |
| 168 | Julia |
| 172 | Game Of Life |
| 173 | Tartan |
| 174 | Polar Lights |
| 175 | Swirl |
| 176 | Lissajous |
| 177 | Frizzles |
| 178 | Plasma Ball |
| 179 | Flow Stripe |
| 180 | Hiphotic |
| 181 | Sindots |
| 182 | DNA Spiral |
| 183 | Black Hole |
| 184 | Wavesins |
| 185 | Rocktaves |
| 186 | Akemi |
| 187 | PS Volcano |
| 188 | PS Fire |
| 189 | PS Fireworks |
| 190 | PS Vortex |
| 191 | PS Fuzzy Noise |
| 192 | PS Ballpit |
| 193 | PS Box |
| 194 | PS Attractor |
| 195 | PS Impact |
| 196 | PS Waterfall |
| 197 | PS Spray |
| 198 | PS GEQ 2D |
| 199 | PS GEQ Nova |
| 200 | PS Ghost Rider |
| 201 | PS Blobs |
| 202 | PS DripDrop |
| 203 | PS Pinball |
| 204 | PS Dancing Shadows |
| 205 | PS Fireworks 1D |
| 206 | PS Sparkler |
| 207 | PS Hourglass |
| 208 | PS Spray 1D |
| 209 | PS 1D Balance |
| 210 | PS Chase |
| 211 | PS Starburst |
| 212 | PS GEQ 1D |
| 213 | PS Fire 1D |
| 214 | PS Sonic Stream |
| 215 | PS Sonic Boom |
| 216 | PS Springy |
| 217 | PS Galaxy |
| 218 | Color Clouds |
| 219 | Slow Transition |
| 220 | Analog Clock 2D |
| 221 | Morse Code |

IDs and names follow WLED, with the historical Binmap at ID 142. Dedicated matrix effects
show Solid on a single row or column.
Other effects can use the matrix mappings below. Select a palette such as `FxPalette 11`
for Hiphotic, since its default palette selects colour 1.

## Commands

| Command | Action |
| --- | --- |
| `Fx [<id>\|<name>]` | Selects an effect with its WLED defaults (speed, intensity, options, palette, 1D mapping), as WLED's web page does, and switches the effect on. Without a value: `{"Fx":<id>,"Name":"<name>"}` |
| `FxSpeed [0..255]` | WLED's `sx` |
| `FxIntensity [0..255]` | WLED's `ix` |
| `FxPalette [<id>\|<name>]` | WLED's `pal`, 0 to 72 with WLED's numbering and names |
| `FxColor<1..3> [RRGGBB\|r,g,b]` | WLED's three colours; `FxColor` is `FxColor1` |
| `Wled [<json>]` | Applies WLED JSON state keys, at the top level or in `seg`: `on` (also `"t"`), `bri`, `fx` (with `"fxdef":true` for the defaults), `sx`, `ix`, `c1`..`c3`, `o1`..`o3`, `pal`, `col` (`[[r,g,b],...]` or hex strings). Also accepts the segment name `n` (a string of at most 64 bytes, else an error) and the mapping keys below. Answers the state in the same keys |
| `Wled info` | Physical `leds.count`, `leds.rgbw`, `leds.maxseg` and, for height above 1, `leds.matrix.w` and `leds.matrix.h` |
| `Wled effects [<page>]` | Effect IDs and names, paged to fit the 1,024-byte command limit. Follow each reply’s `Next` value, such as `effects 2`, until it is absent |
| `Wled palettes` | Palette names in ID order |

The state is kept with `persist` and written at a controlled restart, not on every command.

The running effect is released before the next one loads. If that one fails to load, for example
for lack of memory, the command fails with the error in the log and Solid (ID 0) runs until another
effect is selected; the failed command saves nothing. An effect that fails while it runs, or a
saved effect that fails to load at the start, also leaves Solid and a line in the log.

## Matrices

On the configured WS2812 Light, select the layout with Newmota's
`Pixels <count>,<reverse>,<height>,<alternate>`. For a 32 × 8 matrix wired in alternating
rows, try the following commands in order.

```text
Pixels 256,0,8,1
Ext stop wled
Ext start wled
Wled info
Fx Matrix
Fx Fire 2012
Wled {"seg":{"fx":9,"fxdef":true,"m12":1}}
```

The `Pixels` reply supplies the total LED count (`Pixels`) and the number of rows
(`PixelsHeight`), as Tasmota's `pixmat(buffer, width, height, bpp, alternate)` takes them.
Width is the count divided by height, rounded up. Height is clamped to 1 through the LED count.
The first row runs from left to right. `PixelsAlternate` reverses each odd row; a short odd
last row then starts at the right edge. The missing cells of a short last row have no output.
The strip driver applies `PixelsReverse` to the whole strip. A panel wired in columns takes
its columns as rows, for example `Pixels 256,0,32,1` for 32 columns of 8 LEDs, and
`Wled {"tp":true}` draws the effects 32 wide.
The extension reads `Pixels` when it starts and again when the LED count changes; the effect
then starts over on the new layout. After a change of height or alternate alone, run
`Ext stop wled` and `Ext start wled` or restart.

The following [WLED segment options](https://kno.wled.ge/interfaces/json-api/) change how
the effect draws without changing the wiring.

| Key | Meaning |
| --- | --- |
| `rev`, `mi` | Reverse or mirror horizontally, also on a strip |
| `rY`, `mY` | Reverse or mirror vertically |
| `tp` | Transpose the axes |
| `m12` | Map a 1D effect onto a matrix. 0 pixels in row order, 1 horizontal bars from the bottom, 2 arcs from the top left, 3 square corners from the top left, 4 pinwheel |

`Fx` and `"fxdef":true` select the effect's default mapping. An explicit `m12` in the same
command wins. Fire 2012 defaults to bars, with independent columns and `c2` controlling
blur. Use `Fx Fire 2012` or `Wled {"fx":66,"fxdef":true}` to load those defaults. Fireworks,
Rain, Palette, Ripple, Halloween Eyes, Fireworks 1D, Ripple Rainbow and the dedicated matrix
effects draw in XY coordinates independently of `m12`. Palette uses WLED's aspect ratio
when rotating, also on strips with `o3` off.

### Text and time

```text
Wled {"seg":{"fx":122,"fxdef":true,"n":"Kitchen #HHMM0"}}
Fx Analog Clock 2D
```

Scrolling Text reads the segment name `n` (up to 64 UTF-8 bytes). An empty name selects
the local date and time. Tokens such as `#DATE`, `#DAY`, `#MON`, `#TIME` and `#HHMM` work
in either case. Append `0` for leading zeroes on numeric fields. The clock uses 24-hour
time in text and a 12-hour dial with optional seconds (`o1`) in Analog Clock 2D.
Until Newmota has a valid local clock (`USE_TIME`), text shows the literal name or
`WLED`, and the dial shows Solid.

Scrolling Text resets `rev`, `mi`, `rY` and `mY` with its defaults. Specify any overrides
in the same JSON command. Use `c1` for trail, `c2` for font size, `c3` (0–31) for rotation,
`o1` for a gradient, and `o3` for reverse scrolling. Builds with `USE_DISPLAY_FONTS` use the
available Spleen sizes. Enable `USE_DISPLAY_FONT_5X8` for eight-row panels. A built-in
3 × 5 uppercase alphabet covers basic Latin text and digits when no suitable font is
available. WLED custom fonts (`o2`) are unsupported.

### Audio

The audio-reactive effects use WLED's BeatSin simulation by default. With `USE_BERRY_AUDIO`,
they follow a running Newmota `audio.spectrum` session. The extension leaves microphone
control to the owner of the session. It groups the available third-octave bands into 16 bins,
maps −80 to −20 dBFS onto 0–255 and uses the strongest bin as the volume. A smoothed volume,
onset detector and dominant frequency (from the spectrum's peak frequency, or estimated from
the strongest bin in simulation) drive the volume, peak and frequency-based effects. Peak
threshold and frequency controls operate on that data. Live response differs from WLED's
microphone processing. When the spectrum stops, simulation resumes.

### Particles

The 31 PS effects share a Berry particle pool, allocated only while a PS effect runs. The pool
uses fixed-point positions and velocities, reuses slots as particles expire and limits each
record to 16 bytes. It holds up to 48 particles, or 24 for effects that use pairwise collisions.
The pool is reset when the effect or virtual geometry changes. Matrix PS effects use native XY
coordinates. Strip PS effects follow the same 1D mapping rules as the other strip effects.
The effects use the existing `pixmat` drawing, fading and blurring operations. Drawing uses
linear subpixel weights and a small halo for large particles. Physics and emission are adapted
to the smaller pool and Berry execution speed, so particle density, trajectories, collisions,
particle shape, saturation, lifetimes and exact frame rate can differ from WLED. The memory
budget and frame timing on devices remain to be measured.

## The strip and the Light

Optional settings, saved at once in `/_persist.json`. The line replaces all of them; a key left out
takes its default:

```text
Br import persist persist.wled_settings={"pin":4,"pixels":60} persist.save()
Ext stop wled
Ext start wled
```

`Br import persist persist.remove("wled_settings") persist.save()` removes them. The running state
(`Fx`, `Wled`) is kept apart from them.

| Key | Default | Meaning |
| --- | --- | --- |
| `pin` | the `WS2812` pin | GPIO of the strip |
| `pixels` | `30` | Pixel count, on a pin of its own |
| `height` | `1` | Number of rows, on a pin of its own |
| `alternate` | `false` | Reverse odd rows, on a pin of its own |
| `order` | `"GRB"` | Colour order, on a pin of its own; `W` appended or prepended for RGBW, as `led_strip` takes it |
| `reverse` | `false` | Reversed strip, on a pin of its own |
| `fps` | `42` | Frames per second |

On a pin of its own, the extension owns the strip: `Wled {"on":..,"bri":..}` switch and dim it.

On the pin of the configured `WS2812` Light (the default when `pin` is not set) it borrows the
Light's strip: the count, order, RGBW and reverse come from `Pixels` and `PixelType`. The effect then
follows the Light: it runs while the Light is on, at the Light's brightness (`Dimmer`), and
`Power`, `Dimmer` and the browser's Light controls work as usual. Selecting an effect (`Fx`, or
`Wled` with `on`) sets `Scheme 14`, where the Light leaves the pixels to the script. Another
`Scheme` makes the Light draw its own frames over the effect; `Wled {"on":false}` or `Ext stop wled`
leaves the strip to the Light.

## Differences from WLED

- One segment covers the whole output. Multiple segments, grouping, spacing, transitions,
  presets and playlists remain unported. `Wled` is a Newmota command.
  It accepts the first segment in a list and does not provide WLED's HTTP or realtime protocols.
- Image (53) needs animated GIF playback. Newmota's Berry `img` decodes JPEG. Copy Segment
  (77) requires multiple segments. These two effects are omitted, along with unused IDs
  169–171. Historical Binmap (142) is included from the earlier Berry port although the
  pinned WLED source defines its ID without registering an implementation. Sound simulation
  selection (`si`) is unavailable; the extension always uses BeatSin when live audio is absent.
- Perlin noise is the firmware's `pixmat.noise`, WLED's `perlin8`/`perlin16`. The effects around
  it still run in Berry, so Soap, Phased Noise and Color Clouds may run below the target rate on
  long strips and large matrices.
  Fireworks 1D limits each burst to 127 sparks. Clock and subpixel drawing can differ
  slightly at edges.
- Arc and Pinwheel sample the nearest radius or corresponding angular sector for each LED.
  Boundaries can differ from WLED's circle and ray drawing. Smear options adjust the effect
  parameters but use ordinary `pixmat.blur()`. Drift shows Solid below a longest side of four.
- On RGBW strips the effects draw with white 0, as WLED's default "Manual only" auto-white mode
  does with colours that have no white; the white part of WLED's colours (its white slider) and
  the automatic white modes are not ported.
- Colours are sent without gamma correction: WLED corrects every colour with gamma 2.2 before
  output, `pixmat` has no per-pixel gamma, so colours and fades look lighter than in WLED.
  Where WLED applies an inverse gamma inside an effect only to cancel its output gamma (Traffic
  Light, Aurora, Pride 2015, Colortwinkles, Twinklefox, Twinklecat, Noise Pal, Matrix and Funky
  Plank), the port leaves it out, so these brightness steps reach the LEDs as in WLED. Pacifica's
  built-in palettes, which WLED stores gamma 2.0 inverted, are the colours WLED's LEDs show.
  Fairytwinkle applies WLED's gamma 2.2 curve to its fade twice: once as WLED does inside the
  effect and once in place of WLED's output gamma.
- Slow Transition blends the RGB palette. Its duration is 10 seconds at speed 0 and
  1–255 minutes at other speeds. White and colour-temperature transitions are unavailable.
- Tetrix, Bouncing Balls, Popcorn, and Drip run independently in each matrix column
  when using Bar mapping. Bouncing Balls caps the total state at 512 balls, which
  can reduce the maximum density on wide matrices. Subpixel draw positions follow
  the available `pixmat` operations.
- Palettes are interpolated over their full gradient, where WLED first reduces them to 16 colours;
  a moving palette jumps from its end to its start where WLED blends over the last sixteenth.
  Fire 2012 and Colortwinkles blend palette colours where WLED does not. "Random Cycle" takes a
  new random palette every 5 s without blending.
- Fading towards colour 2 (WLED's `fade_out`) uses `pixmat.fade()`, which reaches the colour as
  WLED does but may step one count further per frame. Fading to black is WLED's exactly.
- Dissolve "Complete" (`o2`) and Meteor "Smooth" (`o3`) are not ported.

## Required features

`USE_BERRY_EXTENSIONS`, `USE_BERRY_LED_STRIP` (with `USE_WS2812`), `USE_BERRY_GPIO` and
`USE_BERRY_PERSIST`, and a firmware whose `pixmat` has `palette`, `color`, `noise`, `fade`, `blur`
and `remap` and stores RGBW pixels as W R G B, whose `led_strip` has `pixel_count` and `pixel_size`,
and whose `newmota` has `add_fast_loop`.

## Package

| Member | Content |
| --- | --- |
| `wled.be` | Main file: frame loop, palettes, commands, Light handling |
| `layout.be` | Sets up the lookup table for `remap` when an effect or its geometry changes; a matrix without transforms or 1D mapping does not load it |
| `fx<ID>.be` | One effect each, compiled when selected. Rain and Ripple Rainbow load their shared implementations from Fireworks and Ripple |
| `clock.be`, `noise.be`, `sound.be`, `wu.be`, `gamma.be` | Local time, the firmware's Perlin noise as an effect helper, audio input, subpixel drawing and WLED's gamma 2.2 table, loaded only by effects that use them |
| `particles.be`, `audio_shift.be`, `audio_gravity.be` | Shared particle simulation and renderer, audio scrolling and gravity meter helpers, loaded on selection |
| Other `.be` helpers | Shared implementations for effect families such as Blink, Chase, Candle, and Sinelon. Loaded on selection |
| `effects.txt` | The ported effects, one `<ID> <name>` line each; read by `Fx` and `Wled effects`, not kept in RAM |
| `palettes.bin` | WLED's palettes 6 to 72: ID, name length, entry count, name, then WLED's gradient entries (position, red, green, blue); written by `tools/wled_palettes.py` from a WLED checkout |

## Host check

From the repository root run `python3 tools/test.py <Newmota checkout>`. It builds a host Berry
with Newmota's native `pixmat` and runs `tests/wled.be`. The test substitutes
the strip and firmware services, checks layout, commands, brightness and resizing, compares the native matrix blit with the row order on RGB and RGBW
strips, and exercises every effect, asserting the selected ID remains active and each frame advances.
The particle runs cover RGB and RGBW, pool reuse, resizing, collisions, gravity and wrap,
including a full Hourglass cycle, drip impacts, Starburst fragment hues and Sonic Boom's
selected bin and positions. The audio cases cover live spectrum, fallback and native scrolling
on single-pixel, odd and even rows. Additional cases check Perlin samples
against WLED, a Game Of Life oscillator, the clock and text, spectrum input, command
pagination, mirrored RGBW panels and the recovery from effects that fail to load or run. It does not test device timing, physical audio input,
firmware fonts or LED hardware.

## Licence

The effects (`fx*.be`, their shared effect modules, `layout.be`, `sound.be`, `wu.be` and the helpers in `wled.be` that reproduce WLED's `color_from_palette`,
`fade_out`, `color_wheel` and palette loading) are ported from WLED, which is

> Copyright (c) 2016-present Christian Schwinne and individual WLED contributors
> Licensed under the EUPL v. 1.2 or later

`wled00/FX.cpp` also carries "Copyright (c) 2016 Harm Aldick, Licensed under the EUPL v. 1.2 or
later, Adapted from code originally licensed under the MIT license". The port is distributed under
the GPL v3 like this repository, by the compatibility clause of EUPL v. 1.2 (Article 5, GPL v3 is
in its appendix of compatible licences).

The beat and wave functions, Fire 2012, Twinklefox, Pacifica, Pride 2015, and the palettes Party, Cloud,
Lava, Ocean, Forest, Rainbow and Rainbow Bands, come from FastLED through WLED under the MIT
licence:

> The MIT License (MIT)
>
> Copyright (c) 2013 FastLED
>
> Permission is hereby granted, free of charge, to any person obtaining a copy of this software and
> associated documentation files (the "Software"), to deal in the Software without restriction,
> including without limitation the rights to use, copy, modify, merge, publish, distribute,
> sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is
> furnished to do so, subject to the following conditions:
>
> The above copyright notice and this permission notice shall be included in all copies or
> substantial portions of the Software.
>
> THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT
> NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
> NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM,
> DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT
> OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

Most gradient palettes (IDs 13 to 43, 54 and 56 to 70) come from the
[cpt-city](http://seaviewsensing.com/pub/cpt-city/) archive, as WLED's `palettes.cpp` notes for
each; cpt-city palettes carry their authors' own licences. The others (44 to 53, 55, 71 and 72)
have no outside source in `palettes.cpp` (three are marked "Custom palette by Aircoookie") and
are taken as part of WLED under the EUPL. Tasmota ships the same WLED palettes, the cpt-city ones
included, in its Berry animation library (`lib/libesp32/berry_animation/src/dsl/all_wled_palettes.be`).
