"""Render the 72-second Trainer Tower promo from local single-screen captures."""

import argparse
import functools
from pathlib import Path
import subprocess as sp

import cv2
import numpy as np
from PIL import Image
from ds_font import glyph

args = argparse.ArgumentParser(description=__doc__)
args.add_argument("captures", type=Path)
args.add_argument("output", type=Path)
args.add_argument(
    "--mix", type=Path, help="Local synchronized 72-second audio or video"
)
options = args.parse_args()
outro = Path(__file__).resolve().parent / "public/Kanto5G-Outro.mp4"

cv2.setNumThreads(2)
gold = (72, 207, 255)
cyan = (244, 231, 71)
white = (255, 255, 255)
navy = (33, 17, 5)


@functools.lru_cache(None)
def label(s, k, c):
    img = Image.new("RGBA", (500, 16))
    x = 0
    for a in s:
        g, y = glyph(a)
        img.paste(g, (x, y))
        x += g.width + 1
    img = img.crop(img.getbbox())
    im = np.array(img)[:, :, [2, 1, 0, 3]]
    im[im[:, :, 0] == 255, :3] = c
    return cv2.resize(im, None, fx=k, fy=k, interpolation=0)


def txt(s, k, x, y, c=white):
    x *= 2
    y *= 2
    im = label(s, k * 2, c)
    h, w = im.shape[:2]
    x -= w // 2
    y -= h // 2
    np.copyto(b[y : y + h, x : x + w], im[:, :, :3], where=im[:, :, 3:] > 0)


def bar(x, y, w, h, c):
    b[2 * y : 2 * (y + h), 2 * x : 2 * (x + w)] = c


def panel(x, y, w, h):
    r = b[2 * y : 2 * (y + h), 2 * x : 2 * (x + w)]
    r[:] = cv2.addWeighted(r, 0.13, np.full_like(r, navy), 0.87, 0)


def fade(t):
    return min(1, max(0, t))


def caption(s):
    w = label(s, 4, white).shape[1] + 70
    panel(480 - w // 2, 414, w, 83)
    bar(480 - w // 2, 414, 5, 83, cyan)
    txt(s, 4, 480, 455)


def badge(n):
    x = 37 - int(220 * (1 - fade(t * 6)) ** 3)
    if x < 0:
        return
    y = 317 if n in (5, 6, 7, 8) else 388
    panel(x, y, 200, 111)
    bar(x, y, 5, 111, cyan)
    txt(str(n) + "F", 5, x + 101, y + 43, gold)
    for j in range(8):
        bar(
            x + 20 + j * 21,
            y + 85,
            16,
            8,
            gold if j == n - 2 else cyan if j < n - 2 else (97, 69, 44),
        )


shots = [
    (2, "3/1710", 92, 0),
    (2, "6/2480", 101, 0),
    (3.5, "rewards0/958", 0, "title"),
    (4.5, "records/960", 72, "board"),
    (3, "2/1000", 8, 2),
    (1.5, "2/1510", 21, 0),
    (2, "2/1840", 12, 0),
    (2, "2/1840", 225, 0),
    (5, "bolt/2560", 44, 0),
    (2, "walk/5430", 28, "climb"),
    (2, "3/1000", 77, 3),
    (2, "3/2070", 130, 0),
    (2, "4/1080", 0, 4),
    (2, "4/2990", 46, 0),
    (2, "5/1810", 30, 5),
    (2, "6/3950", 44, 6),
    (2, "7/1810", 31, 7),
    (2, "8/1780", 39, 8),
    (3, "9/1000", 15, 9),
    (1.5, "9/1580", 0, 0),
    (3, "9/4820", 43, 0),
    (2, "9/5240", 0, 0),
    (2.5, "9/6470", 26, "clear"),
    (1.5, "roof/960", 25, 0),
    (2.5, "roof/960", 290, "prize"),
    (3, "roof/960", 612, "candy"),
    (3.5, "rewards2/958", 334, "sheet"),
    (6, "outro", 0, "end"),
]
fps = 60
mask = cv2.fillConvexPoly(
    np.zeros((80, 500), np.uint8),
    np.int32([(25, 0), (474, 0), (454, 79), (45, 79)]),
    255,
)
inputs = {
    key: outro if g == "end" else options.captures / (key + ".mp4")
    for _, key, _, g in shots
}
for path in inputs.values():
    if not path.is_file():
        raise FileNotFoundError(path)
cmd = "ffmpeg -v error -n -f rawvideo -pix_fmt bgr24 -s 1920x1080 -r 60 -i -".split()
if options.mix:
    cmd += ["-i", str(options.mix), "-map", "0:v", "-map", "1:a:0", "-c:a", "copy"]
cmd += "-c:v libx264 -threads 6 -preset veryfast -crf 15 -pix_fmt yuv420p -movflags +faststart".split()
v = sp.Popen(cmd + [str(options.output)], stdin=sp.PIPE)
time = 0
for length, key, start, g in shots:
    print(time, key, g, flush=True)
    cap = cv2.VideoCapture(str(inputs[key]))
    cap.set(1, start)
    for j in range(round(length * fps)):
        t = j / fps
        if (g != "board" or j < 258) and (g != "title" or j < 104):
            ok, a = cap.read()
            if not ok:
                raise RuntimeError(f"Missing frame {start+j} in {inputs[key]}")
        if g == "end":
            v.stdin.write(a.tobytes())
            continue
        zone = key.split("/")[0]
        if zone.isdigit() or zone in ("walk", "bolt"):
            floor = {"walk": "2", "bolt": "2"}.get(zone, zone)
            face = a[:34, 540:740]
            face[2:28, 138:174] = face[2:28, 132:133]
            glyphs = label(floor + "F", 2, cyan)
            h, w = glyphs.shape[:2]
            assert w <= 36 and h <= 26, (w, h)
            y = 15 - h // 2
            x = 156 - w // 2
            np.copyto(
                face[y : y + h, x : x + w], glyphs[:, :, :3], where=glyphs[:, :, 3:] > 0
            )
        if g == "board":
            crop = a[53:629, 128:1152]
        elif g == "sheet":
            crop = a[122:554, 256:1024]
        elif key == "roof/960":
            crop = a[122:572, 240:1040]
        elif g in (2, 3, 4, 9, "climb", "clear"):
            crop = a[40:715, 40:1240]
        elif g == "title":
            crop = a[81:711, 80:1200]
        else:
            crop = a
        b = cv2.resize(crop, (1920, 1080), interpolation=cv2.INTER_CUBIC)
        if g in (2, 3, 4, 9, "climb", "clear"):
            # Preserve the native timer and floor label from the very same frame.
            k = 5 if g == "climb" else 3
            b[: 34 * k] = 0
            b[34 * k :] = cv2.resize(
                a[81 : 81 + round((1080 - 34 * k) / 1.5)],
                (1920, 1080 - 34 * k),
                interpolation=cv2.INTER_CUBIC,
            )
            clock = a[:34, 540:740]
            b[: 34 * k, 960 - 100 * k : 960 + 100 * k] = cv2.resize(
                clock, None, fx=k, fy=k, interpolation=0
            )
        if (
            "/" in key
            and key.split("/")[0] in ("2", "3", "4", "5", "6", "7", "8", "9", "bolt")
            and g not in (2, 3, 4, 9, "clear")
        ):
            # Enlarge only the live in-game timer at the top center.
            clock = a[:34, 540:740]
            enlarged = cv2.resize(
                clock[:32], (500, 80), interpolation=cv2.INTER_NEAREST
            )
            cv2.copyTo(enlarged, mask, b[:80, 710:1210])
        if g == "title":

            b = (b * 0.39).astype("uint8")
            txt("SEVEN ISLAND", 3, 480, 145, cyan)
            txt("TRAINER TOWER", 9, 480, 241 + int(35 * (1 - fade(t * 4)) ** 3))
            l = int(343 * fade(t * 2.7))
            bar(480 - l, 315, l * 2, 3, gold)
            if t > 0.42:
                txt("Eight floors. One clock.", 4, 480, 377, gold)
        elif g in ("board", "sheet"):
            pass
        elif g == "climb":
            caption("The clock keeps ticking.")
        elif g == "clear":
            caption("Stop the clock on the roof!")
        elif g == "prize":
            caption("Up-Grade")
        elif g == "candy":
            caption("Time bonus: Rare Candy")
        elif g:
            badge(g)
            if g == 2:
                panel(37, 315, 200, 65)
                txt("SINGLES", 3, 137, 348)

        v.stdin.write(b.tobytes())
    time += length
    cap.release()
v.stdin.close()
if v.wait():
    raise RuntimeError("FFmpeg failed")
