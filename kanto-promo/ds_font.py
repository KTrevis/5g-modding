"""Read the local DS font without exporting any promo assets."""
import struct
import sys
from pathlib import Path

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "mods/better-shinies"))
from preview import narc

font = narc.Narc(
    (
        Path.home() / "Library/Application Support/eidos/extract/data/a/0/2/3"
    ).read_bytes()
).read(0)


def glyph(c):
    n = (
        ord(c) - 32
        if c != "é"
        else struct.unpack_from("<H", font, 245648 + 2 * (233 - 167))[0]
    )
    raw = font[60 + 48 * n : 60 + 48 * (n + 1)]
    im = Image.new("RGBA", (12, 16))
    im.putdata(
        [
            [
                (0, 0, 0, 0),
                (255, 255, 255, 255),
                (35, 46, 61, 255),
                (142, 163, 182, 255),
            ][v >> b & 3]
            for v in raw
            for b in (6, 4, 2, 0)
        ]
    )
    im = im.crop((0, 1, 12, 16))
    bounds = im.getbbox()
    if not bounds:
        return Image.new("RGBA", (4, 1)), 0
    # Keep raised punctuation at the vertical position stored in the DS font.
    glyph = im.crop(bounds)
    y = bounds[1] if c in "'‘’-" else 13 - glyph.height + (2 if c in "gpqy" else 0)
    return glyph, y
