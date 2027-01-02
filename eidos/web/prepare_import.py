"""Build the local Play installer from native generators and conversion recipes."""
from hashlib import sha256
import os
import io
import json
from pathlib import Path
import re
import runpy
import struct
import subprocess
import sys
import zipfile

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT / "updates"), str(ROOT / "assets/heartgold")]
import cache

if __name__ == "__main__" and sys.prefix == sys.base_prefix:
    sys.exit(subprocess.call([cache.python(), __file__, *sys.argv[1:]]))

import bsdiff4.core
from PIL import Image
import generators
import rom_patch

OUT = ROOT / "build-web/import"
OUT.mkdir(exist_ok=True, parents=True)


def artwork(name, data):
    if name.endswith(".png"):
        return Image.open(io.BytesIO(data)).convert("RGBA").tobytes()
    # Same primitive layout as updates/core/src/art.rs.
    size, = struct.unpack_from("<I", data, 12)
    model = json.loads(data[20:20+size])
    def view(index, stride):
        acc = model["accessors"][index]
        buf = model["bufferViews"][acc["bufferView"]]
        start = 28 + size + buf.get("byteOffset", 0) + acc.get("byteOffset", 0)
        return data[start:start+stride*acc["count"]]
    result = bytearray()
    for part in model["meshes"][0]["primitives"]:
        xyz = view(part["attributes"]["POSITION"], 12)
        rgb = view(part["attributes"]["COLOR_0"], 12)
        indices = view(part["indices"], 2)
        result.extend(struct.pack("<III", len(xyz)//12, len(indices)//2, part["material"]))
        for i in range(0, len(xyz), 12):
            result.extend(xyz[i:i+12] + rgb[i:i+12])
        result.extend(indices)
    return bytes(result)


def web_recipe(out, path=None):
    archive = io.BytesIO() if path is None else path
    if path is None:
        rom_patch.compile_patch(archive)
    with zipfile.ZipFile(archive) as z:
        recipe = json.loads(z.read("index.json"))
        entries = json.loads(z.read("files.json"))
        for group in recipe["sources"]:
            (out/group).write_bytes(z.read(group))

    # The worktree uses only the referenced overworld sheets of the HGSS library.
    raw = ROOT/"extract/heartgold/raw"
    sheets = sorted(name.removeprefix("mods/kanto/") for name in
                    json.loads((ROOT/"extract/installed.json").read_bytes())
                    if name.startswith("mods/kanto/hgss/overworld/"))
    if sheets:
        source = next(e for e in entries if e["path"] == "a/0/8/1")
        recipe["sources"]["overworld"] = [source["id"]]
        buffer = bytearray()
        for name in sheets:
            data = (ROOT/"extract/heartgold/kanto/mods/kanto"/name).read_bytes()
            recipe["files"][name] = ["overworld", len(buffer), len(data), sha256(data).hexdigest()]
            buffer.extend(data)
        ctrl, diff, extra = bsdiff4.core.diff((raw/source["path"]).read_bytes(), bytes(buffer))
        (out/"overworld").write_bytes(struct.pack("<II", len(ctrl), len(diff)) + ctrl + diff + extra)
    return recipe, entries


def build():
    tools = runpy.run_path(str(ROOT / "eidos/tools/fetch_wasm.py"))
    sdk = tools["locate"](tools["cache_dir"](None), tools["host_key"]())["WASI_SDK_PREFIX"]
    subprocess.run([Path(sdk)/"bin/clang", "-O2", "-mexec-model=reactor", "-Iinstall", "-Isdk",
                    "web/import.c", "install/ndsrom.c", "install/family.c", "install/blz.c", "install/sha1.c",
                    "-o", OUT/"extract.wasm"], cwd=ROOT/"eidos", check=True)
    package = generators.package_files(json.loads((ROOT/"updates/roms.json").read_bytes()))
    with zipfile.ZipFile(io.BytesIO(next(iter(package.values())))) as bundle:
        jobs = json.loads(bundle.read("recipes.json"))
        for name in bundle.namelist():
            if name.endswith(".wasm"):
                (OUT/name).write_bytes(bundle.read(name))
            elif name.endswith((".glb", ".png")):
                (OUT/name).write_bytes(artwork(name, bundle.read(name)))

    if inputs := os.environ.get("KANTO_INPUTS"):
        inputs = Path(inputs)
        recipe, entries = json.loads((inputs/"web.json").read_bytes())
        for group in recipe["sources"]:
            (OUT/group).write_bytes((inputs/group).read_bytes())
    else:
        recipe, entries = web_recipe(OUT)
    required = {i for ids in recipe["sources"].values() for i in ids}
    paths = {i[4:] for job in jobs for i in job["inputs"] if i.startswith("raw/")}
    sequel = {}
    for path in sorted({i for job in jobs for i in job["inputs"] if i.startswith("rom/")}):
        match = re.fullmatch(r"rom/black2/([0-9]+)", path)
        if not match:
            raise ValueError(f"Unsupported cartridge input: {path}")
        sequel[path[4:]] = int(match[1])
    recipe.update(sequelInputs=sequel, jobs=jobs, count=len(entries), inputs=[
        [e["id"], e["path"], e["sha256"]] for e in entries
        if e["id"] in required or e["path"] in paths])
    names = ({"extract.wasm", "convert.wasm"} | set(recipe["sources"]) |
             {j["module"]+".wasm" for j in jobs} |
             {i[4:] for job in jobs for i in job["inputs"] if i.startswith("art/")})
    recipe["resources"] = {name: sha256((OUT/name).read_bytes()).hexdigest() for name in sorted(names)}
    recipe["version"] = sha256(json.dumps(recipe, sort_keys=True).encode()).hexdigest()
    (OUT/"manifest.json").write_text(json.dumps(recipe, separators=(",", ":")))


if __name__ == "__main__":
    if len(sys.argv) == 3 and sys.argv[1] == "--export":
        dest = Path(sys.argv[2])
        (dest/"web.json").write_text(json.dumps(web_recipe(dest, dest/"recipe.zip")))
    else:
        build()
