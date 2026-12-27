"""Render the AI disclosure end cards into public/ (see ai-card.mjs)."""
from pathlib import Path

from PIL import Image, ImageDraw

from ds_font import label

GOLD = (255, 202, 76)
# Integer scales keep the pixels sharp. title: scale, y. text: scale, y, step.
CARDS = {
    "AI-Card-16x9.png": dict(
        size=(1920, 1080), title=(16, 290), rule=590, text=(6, 690, 130),
        lines=["AI was used heavily to make this mod and video."],
    ),
    "AI-Card-9x16.png": dict(
        size=(1080, 1920), title=(11, 620), rule=840, text=(6, 930, 116),
        lines=["AI was used heavily to", "make this mod and video."],
    ),
}


def text(im, value, scale, y):
    art = label(value)
    art = art.resize((art.width * scale, art.height * scale), Image.Resampling.NEAREST)
    if art.width > im.width - 100:
        raise ValueError("Too wide: " + value)
    im.paste(art, ((im.width - art.width) // 2, y), art)


for file, c in CARDS.items():
    w, h = c["size"]
    glow = Image.radial_gradient("L").resize((w, h), Image.Resampling.BICUBIC)
    im = Image.composite(Image.new("RGB", (w, h), (2, 6, 13)), Image.new("RGB", (w, h), (21, 56, 98)),
                         glow.point(lambda v: min(255, round(v * 1.5))))
    d = ImageDraw.Draw(im)
    text(im, "AI-ASSISTED", *c["title"])
    half = w * 2 // 5
    for x in range(-half, half):
        k = 1 - abs(x) / half
        px = w // 2 + x
        base = im.getpixel((px, c["rule"]))
        d.line((px, c["rule"], px, c["rule"] + 5), fill=tuple(round(b + (g - b) * k) for b, g in zip(base, GOLD)))
    scale, y, gap = c["text"]
    for i, line in enumerate(c["lines"]):
        text(im, line, scale, y + i * gap)
    im.save(Path(__file__).parent / "public" / file, optimize=True)
