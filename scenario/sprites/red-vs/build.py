"""Encode the supplied rival sheets as Black trainer archives."""
from pathlib import Path
from struct import pack
import sys

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path.insert(0, str(ROOT / "scenario/heartgold"))
import portraits


def encode(rgba, wide=False):
    # Merge the least expensive pair of BGR555 shades until 15 remain.
    rgb = rgba[..., :3].astype(int) >> 3
    visible = rgba[..., 3] != 0
    colors, counts = np.unique(rgb[visible], axis=0, return_counts=True)
    while len(colors) > 15:
        cost = ((colors[:, None] - colors)**2).sum(axis=2) * counts[:, None]
        np.fill_diagonal(cost, np.iinfo(int).max)
        i, j = np.unravel_index(cost.argmin(), cost.shape)
        counts[j] += counts[i]
        colors, counts = np.delete(colors, i, 0), np.delete(counts, i)
    indices = np.zeros(visible.shape, np.uint8)
    indices[visible] = ((rgb[visible, None] - colors)**2).sum(axis=2).argmin(axis=1) + 1
    words = [0, *(colors @ [1, 32, 1024])]
    raw = bytes(40) + pack("<16H", *words, *([0] * (16-len(words))))
    return indices, portraits.palette(raw, range(16), "0,"*15+"0", wide)


def bank(magic, section, data):
    return pack("<4sHHIHH4sI", magic, 0xfeff, 0x100, len(data)+24, 16, 1,
                section, len(data)+8) + data


def animation(kind, sequences):
    # Nitro animation offsets are relative to the starts of the three arrays.
    seq, frames, values = bytearray(), bytearray(), bytearray()
    for loop, steps in sequences:
        affine = isinstance(steps[0][0], tuple)
        seq += pack("<HHIII", len(steps), 0, (kind << 16) | affine, loop, len(frames))
        for index, duration in steps:
            frames += pack("<IHH", len(values), duration, 0xbeef)
            if affine:
                cell, angle, x, y = index
                values += pack("<HHiihh", cell, angle, 4096, 4096, x, y)
            else:
                values += pack("<HH", index, 0xcccc)
    header = pack("<HH5I", len(sequences), len(frames)//8, 24, 24+len(seq),
                  24+len(seq)+len(frames), 0, 0)
    return bank(b"RNAN" if kind == 1 else b"RAMN", b"KNBA", header+seq+frames+values)


# Shoulder and neck pivots in the five 80 px drawings, shared by both outfits.
# Cell order is front arm, head, torso, far arm.
PIVOTS = (
    ((37, 51), (33, 42), (30, 73), (18, 54)),
    ((23, 54), (30, 43), (33, 73), (40, 47)),
    ((45, 54), (42, 43), (37, 73), (31, 48)),
    ((23, 52), (36, 40), (29, 73), (45, 40)),
    ((19, 53), (34, 45), (26, 73), (40, 52)),
)


def split_pose(pose, i):
    y, x = np.indices(pose.shape)
    # Follow the cuffs, backpack straps and collar rather than cutting at
    # a fixed height. Keep a little material behind each rotating joint.
    if i == 0:
        near = ((x >= 35) & (y >= 46)) | ((x >= 29) & (y >= 60))
        far = (x < 15) & (y >= 59)
        head = y < 43
    elif i == 1:
        near = (x < 22) & (y >= 44)
        far = ((x >= 38) & (y >= 39) & (y < 51)) | ((x >= 46) & (y >= 39))
        head = y < 44
    elif i == 2:
        near = ((x >= 43) & (y >= 49)) | ((x >= 37) & (y >= 65))
        far = ((x < 20) & (y < 56)) | ((y >= 44) & (x < 27) & (y < 56))
        far |= (x < 31) & (y >= 44) & (y < 50)
        head = y < 43
    elif i == 3:
        near = (x < 21) & (y >= 58)
        far = ((x >= 50) & (y >= 26)) | ((x >= 45) & (y >= 38) & (y < 42))
        head = y < 41
    else:
        near = ((x < 19) & (y >= 50)) | ((x < 14) & (y >= 60))
        far = ((x >= 40) & (y >= 49) & (y < 60)) | ((x >= 44) & (y >= 51))
        head = y < 46
    labels = np.select([near, far, head], [0, 3, 1], default=2)
    for layer in range(4):
        mask = (labels == layer) & (pose != 0)
        if layer in (1, 2):
            mask = np.lib.stride_tricks.sliding_window_view(np.pad(mask, 2), (5, 5)).any(axis=(2, 3))
        rows, cols = np.where(mask & (pose != 0))
        left, top = cols.min(), rows.min()
        tile = np.where(mask, pose, 0)[top:rows.max()+1, left:cols.max()+1]
        px, py = PIVOTS[i][layer]
        yield tile, left-px, py-top


def pack_parts(tiles):
    texture = np.zeros((128, 256), np.uint8)
    heights = np.zeros(256, int)
    parts = [None] * len(tiles)
    for index in sorted(range(len(tiles)), key=lambda j: -tiles[j][0].shape[0]):
        tile, x, y = tiles[index]
        h, w = tile.shape
        skyline = np.lib.stride_tricks.sliding_window_view(heights, w).max(axis=1)
        s = int(skyline.argmin())
        t = heights[s:s+w].max()
        if t+h > 128:
            raise ValueError("Trainer cells overflow the back texture")
        texture[t:t+h, s:s+w] = tile
        heights[s:s+w] = t+h
        parts[index] = (x, y, w, h, s, t)
    return texture, parts


def throw_tracks():
    # Duration, drawing, horizontal/vertical travel and joint angles (degrees).
    # The effect starts at tick 36 but the ball appears about 14 ticks
    # later. Keep the throwing hand up until then and follow through.
    keys = (
        (10, 0, (0, 0), (-9, 2, 0, 0)),
        (14, 1, (1, 2), (13, -3, 0, -13)),
        (28, 2, (-6, 0), (-12, 3, 0, -17)),
        (9, 3, (2, -2), (-10, 2, 0, 9)),
        (14, 4, (6, 0), (12, -2, 0, 12)),
    )
    tracks = [[] for _ in range(4)]
    for i, (duration, drawing, end, angles) in enumerate(keys):
        start = ((0, 0), (0, 0), (-10, 2), (0, 0), (5, -2))[i]
        for frame in range(duration):
            u = frame / (duration-1)
            u = u*u*(3-2*u)
            dx, dy = [round(a+(b-a)*u) for a, b in zip(start, end)]
            for layer, (px, py) in enumerate(PIVOTS[drawing]):
                angle = angles[layer] * (u if i == 0 else 2*u-1)
                rot = round(angle * 65536/360) & 0xffff
                tracks[layer].append(((4*drawing+layer, rot, px-40+dx, py-85+dy), 1))
    # Hold the last drawing through the ball flight. Returning to the first
    # drawing while the trainer is still on screen would snap the shoulders.
    for track in tracks:
        track.append((track[-1][0], 100-len(track)))
    return tracks


def back(frames):
    poses, palette = encode(frames)
    texture, parts = pack_parts([part for i, pose in enumerate(poses) for part in split_pose(pose, i)])
    idle = [[((i, 0, x-40, y-85), 4)] for i, (x, y) in enumerate(PIVOTS[0])]
    tracks = [(1, steps) for steps in idle + throw_tracks()]
    yield portraits.graphics(portraits.tiled(poses[0]), 80, 80)
    yield portraits.graphics(texture.flatten(), 256, 128, True)
    yield from rig(parts, 4, [(1, [(0, 4)]), (1, [(1, 100)])], tracks)
    yield palette


def rig(parts, per_pose, sequences, tracks=None):
    # MCSS reads the actual texture rectangles from the fixed-point cell header.
    count = len(parts)
    if tracks is None:
        tracks = [(2, [(i, 4)]) for i in range(count)]
    poses = len(tracks) // per_pose
    cells = pack("<HH5I", count, 0, 24, 1, 0, 0, 0)
    cells += b"".join(pack("<HHI", 1, 0, 6*i) for i in range(count)) + bytes(count*6)
    multi = pack("<HH4I", poses, 0xbeef, 20, 20+8*poses, 0, 0)
    multi += b"".join(pack("<HHI", per_pose, per_pose, 8*per_pose*i) for i in range(poses))
    # MCSS positions use 1/16 world units per pixel. Sizes and UVs use pixels.
    header = pack("<III", count, 0, 0)
    for i, rect in enumerate(parts):
        header += pack("<6i", rect[0]*256, rect[1]*256, *(v*4096 for v in rect[2:])) + bytes(24)
    for i in range(len(tracks)):
        multi += pack("<HhhH", i, 0, 0, 0x21 | (i % per_pose) << 8)
    yield bank(b"RECN", b"KBEC", cells + bytes(-len(cells) % 4))
    yield portraits.lz11.compress(animation(1, tracks))
    yield bank(b"RCMN", b"KBCM", multi)
    yield animation(2, sequences)
    yield header


def assets():
    front = [(-40, 80, 80, 80, i*80, 0) for i in range(3)]
    for member, data in enumerate(rig(front, 1, [(1, [(0, 82), (1, 12), (2, 12), (0, 12)])])):
        yield portraits.BATTLE/str(730+member), data
    vs, colors = encode(np.array(Image.open(HERE/"red-vs.png")), True)
    canvas = np.zeros((128, 128), np.uint8)
    canvas[:64, 12:108] = vs
    yield portraits.VS/"3", portraits.graphics(portraits.tiled(canvas), 128, 128)
    yield portraits.VS/"25", colors
    sheet = np.array(Image.open(HERE/"backs.png"))
    for slot, y in ((7, 2), (8, 164)):
        poses = np.stack([sheet[y:y+160:2, x:x+160:2] for x in range(2, 812, 162)])
        for member, data in enumerate(back(poses)):
            yield Path("mods/kanto/a/0/7/3")/str(8*slot+member), data


if __name__ == "__main__":
    for relative, data in assets():
        if "--check" in sys.argv:
            assert (ROOT/relative).read_bytes() == data, relative
        else:
            (ROOT/relative).write_bytes(data)
