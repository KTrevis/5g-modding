"""Publish three local signed revisions for the Rust generator integration test."""
import io
import json
from pathlib import Path
import shutil
import sys
import struct
import roms
from unittest.mock import patch
import zipfile

import generators
import release


def outputs(bundle):
    # Exercise every local conversion group using only the embedded descriptors.
    with zipfile.ZipFile(bundle) as z:
        with zipfile.ZipFile(io.BytesIO(z.read("recipe.zip"))) as base:
            files = json.loads(base.read("index.json"))["files"]
        with zipfile.ZipFile(io.BytesIO(z.read("hgss.zip"))) as library:
            groups = json.loads(library.read("library.json"))
    selected = {}
    for family in {row[0] for row in files.values()} - {"casino"}:
        name = next(n for n, row in files.items() if row[0] == family and n.startswith(("a/", "wb_sound_data.sdat/")))
        selected[name] = files[name][-1]
    for group in groups:
        name, _, _, digest = group["files"][0]
        selected[name] = digest
    return selected


def publish(home, mode, bundle):
    key = release.signing_key(home)
    (home / "pub").write_bytes(key.public_key().public_bytes_raw())
    folder = home / "src"
    shutil.copytree(generators.HERE, folder, dirs_exist_ok=True)
    (folder / "outputs.json").write_text(json.dumps(outputs(bundle)))
    holes = folder / "holes.c"
    if mode == "updated":
        holes.write_text(holes.read_text().replace("icon[(v*24+u)*4+3]=255", "icon[(v*24+u)*4+3]=128"))
    elif mode == "broken":
        holes.write_text('#include "input.h"\nint generate(const u8 *p,u32 n,u8 *o,u32 c){__builtin_trap();}\n')
    # Exercise the tree bank from the local extraction until the sequel import test.
    jobs = json.loads((folder / "recipes.json").read_bytes())
    if mode != "sequel":
        bank = jobs["champion_bank"]["inputs"]
        bank[bank.index("rom/black2/361")] = "black/floccesy"
        shutil.copyfile(generators.ROOT / "extract/black2/raw/361", home / "extract/floccesy")
        jobs = {k: v for k, v in jobs.items() if not any(i.startswith("rom/") for i in v.get("inputs", []))}
    (folder / "recipes.json").write_text(json.dumps(jobs))
    required = json.loads(roms.CONFIG.read_bytes()) if mode == "sequel" else []
    if mode == "rom":
        data = bytearray(1024)
        data[12:16] = b"TEST"
        struct.pack_into("<II", data, 72, 512, 8)
        struct.pack_into("<II", data, 512, 700, 705)
        data[700:705] = b"local"
        path = home / "demo.nds"
        path.write_bytes(data)
        required.append(roms.describe(path, "demo", "Demo"))
        jobs = json.loads((folder / "recipes.json").read_bytes())
        jobs["demo"] = dict(module="demo", inputs=["rom/demo/0"], output="kanto.demo", limit=5)
        (folder / "recipes.json").write_text(json.dumps(jobs))
        (folder / "demo.c").write_text('''#include "input.h"
int generate(const u8 *p,u32 n,u8 *out,u32 cap) {
    u32 len;
    const u8 *file=take(&p,p+n,&len);
    if (!file || len!=cap) return 0;
    for(u32 i=0;i<len;i++) out[i]=file[len-i-1];
    return cap;
}
''')
    config = home / "roms.json"
    config.write_text(json.dumps(required))
    with patch.object(generators, "HERE", folder), patch.object(roms, "CONFIG", config):
        release.build(None, home / "public", key)


if __name__ == "__main__":
    publish(Path(sys.argv[1]), sys.argv[2], Path(sys.argv[3]))
