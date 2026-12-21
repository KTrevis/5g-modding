"""Pack the V1 GLB meshes for the regional badge renderer (little endian)."""
import json
import struct
from pathlib import Path

ROOT = Path(__file__).resolve().parent
NAMES = "Boulder Cascade Thunder Rainbow Soul Marsh Volcano Earth".split()


def srgb(c):
    return round(255 * (12.92*c if c <= .0031308 else 1.055*c**(1/2.4)-.055))


def mesh(path):
    raw = path.read_bytes()
    length, = struct.unpack_from("<I", raw, 12)
    model = json.loads(raw[20:20+length])

    def read(index, fmt, component):
        a = model["accessors"][index]
        view = model["bufferViews"][a["bufferView"]]
        stride = struct.calcsize(fmt)
        if a["componentType"] != component or view.get("byteStride", stride) != stride:
            raise ValueError(path)
        start = 28 + length + view.get("byteOffset", 0) + a.get("byteOffset", 0)
        return list(struct.iter_unpack(fmt, raw[start:start+a["count"]*stride]))

    faces = bytearray()
    for part in model["meshes"][0]["primitives"]:
        positions = read(part["attributes"]["POSITION"], "<3f", 5126)
        colors = read(part["attributes"]["COLOR_0"], "<3f", 5126)
        indices = read(part["indices"], "<H", 5123)
        for i in range(0, len(indices), 3):
            a, b, c = (idx for idx, in indices[i:i+3])
            if not colors[a] == colors[b] == colors[c]:
                raise ValueError("Expected flat V1 face colors")
            coords = [round(x*12000) for j in (a,b,c) for x in positions[j]]
            faces.extend(struct.pack("<9h4B", *coords, *map(srgb, colors[a]), part["material"]))
    return faces


def badge_case(path):
    """Quantize the supplied DS sprite to one 4bpp palette and 32 tiles."""
    import subprocess
    rgba = subprocess.check_output(["ffmpeg", "-v", "error", "-i", path, "-f",
                                    "rawvideo", "-pix_fmt", "rgba", "-"])
    if len(rgba) != 32*64*4:
        raise ValueError(path)
    pixels = list(struct.iter_unpack("4B", rgba))
    groups = [[p[:3] for p in pixels if p[3] >= 128]]

    def span(group):
        return max((max(values)-min(values), i) for i, values in enumerate(zip(*group)))

    while len(groups) < 15:
        group = max(groups, key=lambda g: span(g)[0]*len(g)**.5)
        width, axis = span(group)
        if not width:
            break
        groups.remove(group)
        group.sort(key=lambda c: c[axis])
        mid = len(group)//2
        groups.extend((group[:mid], group[mid:]))
    colors = [tuple(round(sum(ch)/len(g)) for ch in zip(*g)) for g in groups]
    palette = bytearray(32)
    for i, color in enumerate(colors, 1):
        struct.pack_into("<H", palette, 2*i, sum((v>>3)<<(5*k) for k,v in enumerate(color)))

    def nearest(pixel):
        if pixel[3] < 128:
            return 0
        return 1 + min(range(len(colors)), key=lambda j:
                       sum((a-b)**2 for a,b in zip(pixel, colors[j])))

    indices = list(map(nearest, pixels))
    tiles = bytearray()
    for ty in range(0, 64, 8):
        for tx in range(0, 32, 8):
            for y in range(ty, ty+8):
                for x in range(tx, tx+8, 2):
                    i = 32*y+x
                    tiles.append(indices[i] | indices[i+1]<<4)
    return tiles, palette


def leader_faces():
    """Use the same VS busts as the eight Kanto battles, in badge order."""
    import sys
    sys.path.insert(0, str(ROOT.parent/"aletheia/tools/assets"))
    from narc import decompress_lz11
    archive = ROOT.parent/"mods/kanto/a/1/8/0"
    textures, palettes = bytearray(), bytearray()
    for member, center in [(4,64), (6,48), (8,78), (9,55),
                           (7,84), (11,70), (12,50), (10,65)]:
        tiles = decompress_lz11((archive/str(member)).read_bytes())[48:]
        palette = (archive/str(member+22)).read_bytes()[40:72]
        if len(tiles) < 4096 or len(palette) != 32:
            raise ValueError(f"Invalid VS portrait {member}")
        # Both card layouts use this 48x48 face inside a 64x64 texture.
        def sample(x, y):
            if not (8 <= x < 56 and 8 <= y < 56):
                return 0
            x, y = center + x - 32, y - 8 + (10 if member == 10 else 0)
            offset = 32*(16*(y//8)+x//8)+4*(y%8)+(x%8)//2
            return (tiles[offset] >> (4*(x%2))) & 15
        textures.extend(sample(x,y) | sample(x+1,y)<<4 for y in range(64) for x in range(0,64,2))
        palettes.extend(struct.pack("<H", 0x18a2) + palette[2:])
    return textures + palettes


if __name__ == "__main__":
    meshes = [mesh(ROOT/"badges"/"kanto"/(name+".glb")) for name in NAMES]
    header = struct.pack("<4s8I", b"BDG1", *(len(m)//22 for m in meshes))
    (ROOT.parent/"mods/kanto/kanto.badges").write_bytes(header + b"".join(meshes))
    tiles, palettes = zip(*(badge_case(ROOT/"badges"/"kanto"/(name+".png")) for name in NAMES))
    (ROOT.parent/"mods/kanto/kanto.badgecase").write_bytes(b"".join(tiles + palettes))
    (ROOT.parent/"mods/kanto/kanto.leaders").write_bytes(leader_faces())
