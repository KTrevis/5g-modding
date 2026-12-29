"""Smoke-test an actual Kanto macOS app or Linux AppImage with three local cartridge images."""

import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]


def smoke(app, black, gold, black2):
    binary = app.resolve()
    if app.suffix != ".AppImage":
        binary /= "Contents/MacOS/eidos"
        subprocess.run(["codesign", "--verify", "--deep", "--strict", app], check=True)
    with tempfile.TemporaryDirectory(prefix="Eidos test ") as temp:
        root = Path(temp) / "Kanto"
        env = dict(os.environ, EIDOS_KANTO_DIR=str(root), EIDOS_HOME=temp, EIDOS_NO_BUILT_DATA="1",
                   EIDOS_WINDOW_HIDDEN="1", SDL_MAC_BACKGROUND_APP="1")
        env.pop("KANTO_BLACK_ROM", None)
        env.pop("HEARTGOLD_JP", None)
        env.pop("KANTO_ROM_BLACK2", None)

        def start(**roms):
            result = subprocess.run(
                [binary, "--window", "--layout", "one", "--volume", "0", "--frames", "650"],
                env={**env, **roms}, cwd=temp, capture_output=True, timeout=180,
            )
            logs = result.stdout + result.stderr
            if result.returncode or b"ran after 650 frames" not in logs or b"/.mods/kanto" not in logs:
                raise RuntimeError(logs.decode(errors="replace")[-2000:])

        with black.open("rb") as rom:
            rom.seek(12)
            code = rom.read(4).decode("ascii")
        assert code[:3] in ("IRB", "IRA") and code[3:] in ("O", "F", "D", "I", "S")
        start(KANTO_BLACK_ROM=str(black.resolve()), HEARTGOLD_JP=str(gold.resolve()),
              KANTO_ROM_BLACK2=str(black2.resolve()))
        assert json.loads((root / "extract/eidos_manifest.json").read_bytes())["gamecode"] == code
        assert (root / "extract/data/a").is_dir()
        files = {}
        for manifest in (ROOT / "assets/heartgold/packs.sha256",
                         ROOT / "eidos/launcher/src-tauri/src/heartgold.sha256"):
            for line in manifest.read_text().splitlines():
                digest, name = line.split("  ")
                path = root / ".mods/kanto" / name
                assert hashlib.sha256(path.read_bytes()).hexdigest() == digest, name
                files[path] = path.stat().st_mtime_ns
        jobs = json.loads((ROOT / "updates/generators/recipes.json").read_bytes())
        for job in jobs.values():
            if job["module"] in ("pwt", "snorlax"):
                assert hashlib.sha256((root / "tools/generated" / job["output"]).read_bytes()).hexdigest() == job["sha256"]
        library = root / "heartgold/ipkj-v1"
        index = json.loads((library / "files.json").read_bytes())
        assert len(index) == 511
        for item in index:
            path = library / item["path"]
            assert hashlib.sha256(path.read_bytes()).hexdigest() == item["sha256"]
        converted = library / "HGSS"
        assert (converted / "wb_sound_data.sdat/sdat.txt").is_file()
        assert len(json.loads((converted / "hgss/3d/index.json").read_bytes())) == 4132
        sprite = converted / "hgss/overworld/165.png"
        original = sprite.read_bytes()
        assert not list(root.rglob("*.nds"))
        print(f"{code} imported, {len(files)} HeartGold files verified")
        start()
        assert all(path.stat().st_mtime_ns == stamp for path, stamp in files.items())
        print("Restart without ROMs OK")
        target = root / ".mods/kanto/kanto.leaders"
        expected = target.read_bytes()
        target.unlink()
        sprite.unlink()
        start()
        assert target.read_bytes() == expected
        assert sprite.read_bytes() == original
        print("Repair from the HeartGold library without ROMs OK")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("app", type=Path)
    parser.add_argument("black", type=Path)
    parser.add_argument("gold", type=Path)
    parser.add_argument("black2", type=Path)
    smoke(**vars(parser.parse_args()))
