# ulanzi

Clock app for the Ulanzi TC001 (ESP32, 32x8 WS2812 matrix, three buttons, light sensor, battery).
Port of the Berry app by Christian Baars,
[Staars/ulanzi-tc001-tasmota](https://github.com/Staars/ulanzi-tc001-tasmota), written for
Tasmota.

## Screens

Start (once after a start), calendar, battery, clock, weather, network, animation, and an alert
screen. A screen changes with a vertical slide.

| Button | Action |
| --- | --- |
| Left (GPIO26) | previous screen |
| Right (GPIO14) | next screen |
| Middle (GPIO27) | screen action: battery in % or raw ADC value, clock with second dots, network RSSI, IP or MAC |
| Left and right together | auto mode on or off |

In auto mode, which is on after a start, the screen changes every 10 s, and both buttons go to the
next of the calendar, weather and animation screens, as in the source.

The brightness follows the light sensor; it applies when a frame is sent, so screens draw at full
colour. The weather is the current temperature from
[Open-Meteo](https://open-meteo.com) at the device's `Latitude` and `Longitude`, fetched once
20 s after the start, as in the source.

## Hardware

The ULP coprocessor samples the light sensor (GPIO35), the battery (GPIO34) and the buttons every
50 ms.

The template is Tasmota's:

```text
Module 0
Template {"NAME":"Ulanzi TC001","GPIO":[0,0,0,0,0,0,0,0,0,0,34,480,0,0,0,0,0,640,608,0,0,0,32,33,0,0,0,0,1376,0,4705,4768,0,0,0,0],"FLAG":0,"BASE":1}
Pixels 256
```

The template gives GPIO34 and GPIO35 to the `ANALOG` sensor driver, which would keep the ADC from the
ULP. Turn the driver off once; the setting survives restarts:

```text
Backlog SensorDriver ANALOG 0; Restart 1
```

The matrix is drawn on the strip of the `WS2812` Light: `led_strip` borrows it with the Light's
count, order and reverse (`Pixels`, `PixelType`, `PixelsReverse`). It needs `Pixels 256` and an
RGB `PixelType`, else the start fails. The Light draws its own frames over the clock when it
changes, so keep it off or at `Scheme 14`. Without a `WS2812` pin in the template the extension
drives GPIO32 itself, as a 256-pixel GRB strip.

## Settings

Optional, saved at once in `/_persist.json`. The line replaces all of them; a key left out takes
its default:

```text
Br import persist persist.ulanzi_settings={"alert_topic":"ulanzi_alert"} persist.save()
Ext stop ulanzi
Ext start ulanzi
```

| Key | Default | Meaning |
| --- | --- | --- |
| `pin` | the `WS2812` pin, else `32` | GPIO of the matrix |
| `alert_topic` | none | MQTT topic; each message scrolls its text on the alert screen |

## Required features

`USE_BERRY_EXTENSIONS`, `USE_BERRY_LED_STRIP`, `USE_BERRY_GPIO`, `USE_BERRY_PERSIST`,
`USE_BERRY_ULP`, `USE_TIME`, `USE_TIMERS` (`Latitude`, `Longitude`) and `USE_BERRY_WEBCLIENT`;
`USE_MQTT` for `alert_topic`.
`USE_BERRY_ULP` is on in the Standard and Extended profiles.

## Package

From the Newmota repository root, with this repository beside it:

```sh
PYTHONPATH=tools python3 -m newmota.ext_pack ulanzi.next \
  ../newmota_extensions/ext/ulanzi/ulanzi.be ../newmota_extensions/ext/ulanzi/screens.be \
  ../newmota_extensions/ext/ulanzi/fonts.be ../newmota_extensions/ext/ulanzi/Tasmota.bin \
  ../newmota_extensions/ext/ulanzi/cal.bin ../newmota_extensions/ext/ulanzi/caution.bin \
  ../newmota_extensions/ext/ulanzi/red_eye.bin ../newmota_extensions/ext/ulanzi/weather.bin
```

Upload `ulanzi.next` to `/`, then `Ext start ulanzi`.

| Member | Content |
| --- | --- |
| `ulanzi.be` | Main file: screen manager, frames and strip output, ULP, buttons, weather |
| `screens.be` | The screens and their text drawing, run with `compile(..., "file", true)` |
| `fonts.be` | The source's 3x5 and TinyUnicode fonts as packed glyph rows |
| `*.bin` | 8x8 RGB images of 192 bytes a frame; `red_eye.bin` holds 42 frames one after the other |

## Differences from the source

- The matrix is a `led_strip` with a `pixmat` on its buffer instead of `Leds`. Screens draw into
  a full-colour 32x8 frame; sending it scales it by the brightness into the strip buffer.
- The screens are created once at the start and kept. What the source's new screen object reset
  on each visit is reset when the screen is shown: battery in %, clock without second dots,
  network on RSSI, animation at its first frame, alert on the demo text.
- A screen reads its image from the package when it is shown and drops it when it goes. An
  image of several frames, as `red_eye.bin`, stays open while its screen is shown and is read
  one frame per 50 ms step, from the start again after the last frame. So only one frame and
  the open member's 1 KiB Tamp window are in RAM, whatever the number and length of the
  animations. A one-frame image, as `weather.bin`, is drawn when the screen appears and when
  its text changes instead of 20 times a second. The weather and animation screens are one
  class.
- The weather is fetched over HTTP: Newmota's HTTPS client needs a pinned certificate.
- The ADC width is ESP-IDF 5's 12, the source's branch for Arduino core 3.
- Debug prints are left out, also for a character the font lacks. Previous from the start screen
  goes to the calendar.
- The unused temperature screen and the separate `anim/` demos are not part of the port.

`unload()` removes the weather timer and the alert subscription and blanks the matrix. The ULP
program keeps running until a restart.

## Licence

The source is under the MIT licence; its notice:

> The MIT License (MIT)
>
> Copyright © 2023 <copyright holders>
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

The port is GPLv3 like this repository.
