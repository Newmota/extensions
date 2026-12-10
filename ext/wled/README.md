# wled

WLED effects for a WS2812 RGB or RGBW strip: 23 of WLED's 1D effects and its palettes, with WLED's speed,
intensity, palette and colour semantics, on one segment that covers the whole strip. Ported from
[WLED](https://github.com/wled/WLED) `wled00/FX.cpp` (commit `47023f4`).

Each frame the effect draws into a `pixmat`, which is copied with the brightness into the strip
buffer and sent when the strip is not busy, at WLED's 42 frames per second by default. Effects
use `pixmat`'s native fill, palette, fade and blur wherever WLED's algorithm allows; Running and
Bpm with a palette other than Default, Fire 2012, Meteor, Ripple, Twinkle and Theater keep a loop
over the pixels in Berry.

## Effects

| ID | Name |
| --- | --- |
| 0 | Solid |
| 1 | Blink |
| 2 | Breathe |
| 3 | Wipe |
| 8 | Colorloop |
| 9 | Rainbow |
| 12 | Fade |
| 13 | Theater |
| 15 | Running |
| 17 | Twinkle |
| 18 | Dissolve |
| 20 | Sparkle |
| 40 | Scanner |
| 41 | Lighthouse |
| 64 | Juggle |
| 65 | Palette |
| 66 | Fire 2012 |
| 68 | Bpm |
| 74 | Colortwinkles |
| 76 | Meteor |
| 79 | Ripple |
| 87 | Glitter |
| 92 | Sinelon |

IDs and names are WLED's. "Colorloop" is the whole strip cycling through the colours, "Rainbow"
the rainbow along the strip.

## Commands

| Command | Action |
| --- | --- |
| `Fx [<id>\|<name>]` | Selects an effect with its WLED defaults (speed, intensity, options, palette), as WLED's web page does, and switches the effect on. Without a value: `{"Fx":<id>,"Name":"<name>"}` |
| `FxSpeed [0..255]` | WLED's `sx` |
| `FxIntensity [0..255]` | WLED's `ix` |
| `FxPalette [<id>\|<name>]` | WLED's `pal`, 0 to 72 with WLED's numbering and names |
| `FxColor<1..3> [RRGGBB\|r,g,b]` | WLED's three colours; `FxColor` is `FxColor1` |
| `Wled [<json>]` | Applies WLED JSON state keys, at the top level or in `seg`: `on` (also `"t"`), `bri`, `fx` (with `"fxdef":true` for the defaults), `sx`, `ix`, `c1`..`c3`, `o1`..`o3`, `pal`, `col` (`[[r,g,b],...]` or hex strings). Answers the state in the same keys |
| `Wled effects`, `Wled palettes` | The effect IDs and names, the palette names in ID order |

The state is kept with `persist` and written at a controlled restart, not on every command.

## The strip and the Light

`/ext/wled.json`, optional:

| Key | Default | Meaning |
| --- | --- | --- |
| `pin` | the `WS2812` pin | GPIO of the strip |
| `pixels` | `30` | Pixel count, on a pin of its own |
| `order` | `"GRB"` | Colour order, on a pin of its own; `W` appended or prepended for RGBW, as `led_strip` takes it |
| `reverse` | `false` | Reversed strip, on a pin of its own |
| `fps` | `42` | Frames per second |

On a pin of its own, the extension owns the strip: `Wled {"on":..,"bri":..}` switch and dim it.

On the pin of the configured `WS2812` Light (the default when `pin` is not set) it borrows the
Light's strip: the count, order, RGBW and reverse come from `Pixels` and `PixelType`. The effect then
follows the Light: it runs while the Light is on, at the Light's brightness (`Dimmer`), and
`Power`, `Dimmer` and the browser's Light controls work as usual. Selecting an effect (`Fx`, or
`Wled` with `on`) sets `Scheme 14`, where the Light leaves the pixels to the script. Another
`Scheme` makes the Light draw its own frames over the effect; `Wled {"on":false}` or `ExtStop wled`
leaves the strip to the Light.

## Differences from WLED

- One segment over the whole strip; no segments, transitions, presets, playlists or 2D options.
- On RGBW strips the effects draw with white 0, as WLED's default "Manual only" auto-white mode
  does with colours that have no white; the white part of WLED's colours (its white slider) and
  the automatic white modes are not ported.
- Colours are sent without gamma correction: WLED corrects every colour with gamma 2.2 before
  output, `pixmat` has no per-pixel gamma, so colours and fades look lighter than in WLED.
- Palettes are interpolated over their full gradient, where WLED first reduces them to 16 colours;
  a moving palette jumps from its end to its start where WLED blends over the last sixteenth.
  Fire 2012 and Colortwinkles blend palette colours where WLED does not. "Random Cycle" takes a
  new random palette every 5 s without blending.
- Fading towards colour 2 (WLED's `fade_out`) uses `pixmat.fade()`, which reaches the colour as
  WLED does but may step one count further per frame. Fading to black is WLED's exactly.
- Options not ported: Dissolve "Complete" (`o2`), Meteor "Smooth" (`o3`), Fire 2012's 2D blur.

## Required features

`USE_BERRY_EXTENSIONS`, `USE_BERRY_LED_STRIP` (with `USE_WS2812`), `USE_BERRY_GPIO` and
`USE_BERRY_PERSIST`, and a firmware whose `pixmat` has `palette`, `color`, `fade` and `blur` and
whose `newmota` has `add_fast_loop` (Newmota `ac048bfc` or later).

## Package

| Member | Content |
| --- | --- |
| `wled.be` | Main file: frame loop, palettes, commands, Light handling |
| `fx<ID>.be` | One effect each, compiled when it is selected, so only the running effect takes RAM |
| `palettes.bin` | WLED's palettes 6 to 72: ID, name length, entry count, name, then WLED's gradient entries (position, red, green, blue); written by `tools/wled_palettes.py` from a WLED checkout |

## Licence

The effects (`fx*.be`, and the helpers in `wled.be` that reproduce WLED's `color_from_palette`,
`fade_out`, `color_wheel` and palette loading) are ported from WLED, which is

> Copyright (c) 2016-present Christian Schwinne and individual WLED contributors
> Licensed under the EUPL v. 1.2 or later

`wled00/FX.cpp` also carries "Copyright (c) 2016 Harm Aldick, Licensed under the EUPL v. 1.2 or
later, Adapted from code originally licensed under the MIT license". The port is distributed under
the GPL v3 like this repository, by the compatibility clause of EUPL v. 1.2 (Article 5, GPL v3 is
in its appendix of compatible licences).

The beat and wave functions and Fire 2012 (by Mark Kriegsman), and the palettes Party, Cloud,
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
