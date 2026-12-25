"""Read local DS glyphs and animated poses. No game files are modified."""

import json
import sys
from pathlib import Path

from PIL import Image, ImageColor

sys.path.insert(0, "../mods/better-shinies")
from ds_font import glyph
from preview import open_archive, palette, rig

out = Path("public/local")

for key, line in enumerate(
    [
        "Do you remember your first adventure?",
        "Kanto, rebuilt in Gen V.",
        "Eight Badges. One League.",
        "Shinies reimagined.",
        "Original Shiny",
        "Kanto 5G",
        "Pikachu",
        "Scyther",
        "Arcanine",
        "Dragonite",
        "Gengar",
        "Think you've seen it all?",
        "Pokémon",
        "KANTO",
        "5G",
        "Your journey begins again.",
        "Safari Zone",
        "Sevii Islands",
        "Trainer Tower",
        "Vs. Seeker",
        "Articuno",
        "Pewter City",
        "Route 3",
        "Mt. Moon",
        "Route 25",
        "Celadon City",
        "Cinnabar Island",
        "It started in Pallet Town.",
        "Would you pick the same partner?",
        "Battle in 3D.",
        "Try your luck at the Game Corner.",
        "30 Safari Balls. Make them count.",
        "Follow the ice crystals.",
        "Take on Team Rocket.",
        "",  # Unused slot retained for stable title IDs.
        "Explore the Sevii Islands.",
        "Brock", "Misty", "Lt. Surge", "Erika", "Koga", "Sabrina", "Blaine", "Giovanni",
        "Boulder Badge", "Cascade Badge", "Thunder Badge", "Rainbow Badge",
        "Soul Badge", "Marsh Badge", "Volcano Badge", "Earth Badge",
        "2027",
        "Built on the work of Project Holon",
        "Elite Four - Lorelei",
        "Elite Four - Bruno",
        "Elite Four - Agatha",
        "Elite Four - Lance",
        "discord.gg/JbwcPaezHH",
        "REMADE IN",
        "GEN 5",
    ]
):
    if not line:
        continue
    im = Image.new("RGBA", (512, 16))
    x = 0
    for c in line:
        g, y = glyph(c)
        im.paste(g, (x, y))
        x += g.width + 1
    im.crop((0, 0, x, 16)).save(out / f"t{key}.png")
archive = open_archive()
rules = {
    r["species"]: r["colors"]
    for r in json.load(open("../mods/better-shinies/palettes.json"))
}
for i in [25, 123, 59, 149, 94]:
    tiles, cells, nodes, anim, *_ = rig.load_rig_block(archive, i * 20, 9)
    w, h, poses = rig.compose_pose_multi(
        rig.parse_ncgr(tiles),
        rig.parse_ncer(cells),
        rig.parse_nmcr(nodes).rest_pose(),
        rig.parse_nanr(anim),
        range(0, 120, 4),
    )
    for variant in [0, 1]:
        pal = palette(archive, i * 20 + 19)
        if variant:
            for n, c in rules[i].items():
                pal[int(n)] = c
        colors = [(*ImageColor.getrgb(c), 255 if n else 0) for n, c in enumerate(pal)]
        sheet = Image.new("RGBA", (w * 6, h * 5))
        for j, pose in enumerate(poses):
            frame = Image.new("RGBA", (w, h))
            frame.putdata([colors[v] for v in pose])
            sheet.paste(frame, (j % 6 * w, j // 6 * h))
        sheet.save(out / f"{i}-{variant}.png")
    print(i, w, h)
