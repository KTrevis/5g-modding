"""Generate offline visual indexes for agent and human use."""
import csv
import json
import os
from pathlib import Path
import re
import struct
import subprocess
import sys

import ndspy.narc
import numpy as np
from PIL import Image, ImageDraw

import portraits

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]


def members(raw, archive):
    return ndspy.narc.NARC((raw / archive).read_bytes()).files


def rows(name):
    with (HERE / name).open() as stream:
        return list(csv.DictReader(stream, delimiter="\t"))


def tiles(data, width):
    pixels = np.frombuffer(data, np.uint8)
    pairs = np.stack((pixels & 15, pixels >> 4), axis=1)
    return pairs.reshape(-1, width // 8, 8, 8).transpose(0, 2, 1, 3).reshape(-1, width)


def indexed(indices, palette):
    words = struct.unpack_from("<16H", palette, 40)
    colors = np.array([[round(((word >> k) & 31) * 255 / 31) for k in (0, 5, 10)] + [255]
                       for word in words], dtype=np.uint8)
    colors[0] = 0
    return Image.fromarray(colors[indices])


def pictures(raw, hg, group):
    if group == "items":
        path = "a/0/1/8" if hg else "a/0/2/5"
        bank = members(raw, path)
        for i, data in enumerate(bank):
            if data[:4] != b"RGCN":
                continue
            for j in range(i + 1, len(bank)):
                if bank[j][:4] != b"RLCN":
                    break
                yield path, i, j, "", indexed(tiles(data[48:], 32), bank[j])
    else:
        path = "a/0/5/8" if hg else "a/0/7/2"
        bank = members(raw, path)
        names = {int(r["source"]): r["name"] for r in rows("portraits.tsv") if r["kind"] == "battle"}
        # Keep HGSS references searchable when Kanto uses their PWT counterparts.
        names.update({430: "lance", 490: "brock", 515: "misty", 520: "lt-surge",
                      525: "erika", 535: "sabrina", 540: "blaine", 545: "red",
                      550: "blue", 620: "giovanni"})
        for i in range(0, len(bank), 5 if hg else 8):
            data = bank[i]
            if hg:
                if len(data) < 3248:
                    continue
                frames = [portraits.cells(data[j:j+3248], False, False)
                          for j in range(0, len(data) - 48, 3200)]
                yield path, i, i+1, names.get(i, ""), indexed(np.hstack(frames), bank[i+1])
            else:
                data = portraits.decompress_lz11(data) if data[0] == 17 else data
                yield path, i, i+7, "", indexed(tiles(data[48:3248], 80), bank[i+7])


def gallery(raw, hg, group, out):
    out.mkdir()
    entries = []
    for path, i, j, name, image in pictures(raw, hg, group):
        n = len(entries)
        image.save(out / f"{n}.png")
        entries.append(dict(id=f"{i}-{j}", name=name or f"{group} {i}", category=group,
                            size=image.size, sources=[dict(archive=path, member=i, palette=j)]))
        if n % 100 == 0:
            page = Image.new("RGB", (1000, 1000), "#edf0f6")
            draw = ImageDraw.Draw(page)
        x, y = n % 10 * 100, n // 10 % 10 * 100
        image.thumbnail((96, 80), Image.Resampling.NEAREST)
        page.paste(image, (x + (100-image.width)//2, y + (80-image.height)//2), image)
        draw.text((x+40, y+81), str(n), fill="black")
        if n % 100 == 99:
            page.save(out / f"{group}-{n//100+1}.png")
    if len(entries) % 100:
        page.save(out / f"{group}-{len(entries)//100+1}.png")
    (out / "index.json").write_text(json.dumps(entries))


def animations(raw, hg, out):
    out.mkdir()
    entries = []
    for archive in (["a/1/0/6"] if hg else ["a/2/2/9", "a/2/3/0"]):
        for i, data in enumerate(members(raw, archive)):
            for match in re.finditer(rb"B(?:CA|TA|TP|VA|MA)0\xff\xfe", data):
                pos = match.start()
                size, = struct.unpack_from("<I", data, pos + 8)
                clip = data[pos:pos+size]
                if len(clip) < 68:
                    continue
                name = clip[52:68].split(b"\0")[0].decode("ascii", "replace")
                entries.append(dict(id=len(entries), category="animations", name=name,
                                    format=clip[:4].decode(), size=[size],
                                    sources=[dict(archive=archive, member=i, offset=pos)]))
    (out / "index.json").write_text(json.dumps(entries))


def generate(game, raw, out):
    hg = game == "heartgold"
    def kenon(*args):
        subprocess.run(["cargo", "run", "--quiet", "--locked", "--manifest-path", "kenon/Cargo.toml",
                        "-p", "kenon-core", "--bin", "kenon-map", "--", *args],
                       cwd=ROOT, env=dict(os.environ, DATA=str(raw)), check=True)
    kenon("nitro-assets", raw, out)
    if not hg:
        kenon("assets", out / "maps")
    for group in ("items", "trainers"):
        gallery(raw, hg, group, out / group)
    animations(raw, hg, out / "animations")
    names = {int(r["member"]):r["name"] for r in rows("sprites.tsv")}
    if not hg:
        with (HERE.parent / "sprites/bw.csv").open() as stream:
            names = {int(r["member_bw"]):r["name_bw"] for r in csv.DictReader(stream)
                     if r["member_bw"].isdigit()}
    records = []
    for index in sorted(out.rglob("index.json")):
        folder = index.parent.relative_to(out)
        for n, entry in enumerate(json.loads(index.read_text())):
            category = entry["category"]
            if category == "overworld":
                entry["label"] = names.get(entry["sources"][0]["member"], "")
            if str(folder) in ("maps/models", "maps/textures"):
                for src in entry["sources"]:
                    if str(folder) == "maps/models":
                        arc, member = src["pack"].split("-")
                        src.update(archive="a/" + "/".join(arc), member=int(member))
                    else:
                        src.update(archive="a/0/1/4", member=int(src["pack"][1:]))
            if str(folder) == "maps/models":
                category = "furniture" if category == "interiors" else "buildings"
            if str(folder) == "maps/textures":
                category = "textures"
            if hg and category in ("furniture", "buildings"):
                entry["kenon_candidate"] = (0xd000 if category == "furniture" else 0xc000) + entry["id"]
            if category != "animations":
                entry["image"] = str(folder / f"{n}.png")
            entry.update(group=category, number=n)
            records.append(entry)
    data = json.dumps(records, ensure_ascii=False)
    (out / "index.json").write_text(data)
    html = (HERE / "catalog.html").read_text().replace("GAME_TITLE", "HeartGold · JP" if hg else "Noir")
    (out / "index.html").write_text(html.replace("/*ROWS*/", data.replace("<", "\\u003c")))
    print(f"{game}: {len(records)} références")


if __name__ == "__main__":
    generate(sys.argv[1], Path(sys.argv[2]), Path(sys.argv[3]))
