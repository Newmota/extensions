"""Write ext/wled/palettes.bin from a WLED checkout.

    python3 tools/wled_palettes.py <WLED checkout> ext/wled/palettes.bin

Each record is: palette ID, name length, entry count, the name, then the entries as WLED's
gradient palettes hold them: position, red, green, blue. The 16-colour FastLED palettes (IDs 6
to 12) become 17 entries at positions 0, 16, ..., 240 and 255, the last repeating the first, as
FastLED's LINEARBLEND wraps. IDs 0 to 5 are built from the colours at run time and not stored.
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path


def strip_comments(text: str) -> str:
    return re.sub(r"//[^\n]*|/\*.*?\*/", "", text, flags=re.S)


def main() -> int:
    if len(sys.argv) != 3:
        sys.exit("usage: wled_palettes.py <WLED checkout> <output>")
    wled = Path(sys.argv[1]) / "wled00"
    source = strip_comments((wled / "palettes.cpp").read_text())
    fastled = (wled / "src/dependencies/fastled_slim/fastled_slim.h").read_text()
    names_block = re.search(r'JSON_palette_names\[\] PROGMEM = R"=====\((.*?)\)====="',
                            (wled / "FX_fcn.cpp").read_text(), re.S).group(1)
    names = json.loads(names_block)
    crgb = {name: int(value, 16) for name, value in re.findall(r"(\w+)=0x([0-9A-Fa-f]{6})", fastled)}

    arrays = {}
    for name, body in re.findall(r"(?:uint8_t|byte)\s+(\w+)\[\]\s+PROGMEM\s*=\s*\{(.*?)\};", source, re.S):
        arrays[name] = [int(v, 0) for v in re.findall(r"0x[0-9A-Fa-f]+|\d+", body)]
    sixteen = {}
    for name, body in re.findall(r"TProgmemRGBPalette16\s+(\w+)\s+PROGMEM\s*=\s*\{(.*?)\};", source, re.S):
        colours = []
        for item in (v.strip() for v in body.split(",")):
            if item:
                colours.append(crgb[item[6:]] if item.startswith("CRGB::") else int(item, 0))
        sixteen[name] = colours
    order16 = re.findall(r"&(\w+)", re.search(r"fastledPalettes\[\] PROGMEM = \{(.*?)\};", source, re.S).group(1))
    order_gp = re.findall(r"(\w+_gp)\b", re.search(r"gGradientPalettes\[\] PROGMEM = \{(.*?)\};", source, re.S).group(1))

    out = bytearray()
    palettes = [(6 + i, sixteen[n]) for i, n in enumerate(order16)]
    palettes += [(6 + len(order16) + i, arrays[n]) for i, n in enumerate(order_gp)]
    for pal_id, data in palettes:
        if len(data) == 16:
            entries = bytearray()
            for k, colour in enumerate(data + data[:1]):
                entries += bytes((min(k * 16, 255), colour >> 16, (colour >> 8) & 255, colour & 255))
        else:
            if len(data) % 4 or data[0] != 0 or data[-4] != 255:
                sys.exit(f"palette {pal_id}: unexpected gradient")
            entries = bytes(data)
        name = names[pal_id].encode()
        out += bytes((pal_id, len(name), len(entries) // 4)) + name + entries
    Path(sys.argv[2]).write_bytes(out)
    print(f"{len(palettes)} palettes, {len(out)} bytes")
    return 0


if __name__ == "__main__":
    sys.exit(main())
