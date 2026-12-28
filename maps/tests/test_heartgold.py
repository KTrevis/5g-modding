"""Audit the HGSS inputs without requiring a local ROM for the default tests."""
import csv
from hashlib import sha256
import json
import os
from pathlib import Path
import subprocess
import sys
import unittest
from tempfile import TemporaryDirectory
from unittest.mock import patch
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[2]
HG = ROOT / "scenario/heartgold"
MODELS = ROOT / "scenario/models/hgss"


class HeartGold(unittest.TestCase):
    def test_migrate_known_copies_only(self):
        from scenario.heartgold import cache

        with TemporaryDirectory() as tmp:
            root = Path(tmp).resolve()
            generated = root / "generated"
            generated.mkdir()
            names = ["legacy", "edited", "unrelated"]
            (generated / ".complete.json").write_text(json.dumps(names))
            old = sha256(b"old").hexdigest()
            (root / "legacy.sha256").write_text(f"{old}  legacy\n{old}  edited\n")
            for name in names:
                (generated / name).write_bytes(b"new")
                (root / name).write_bytes(b"custom" if name == "edited" else b"old")
            with patch.multiple(cache, ROOT=root, HERE=root, LOCAL=root):
                cache.install(generated)
                cache.install(generated)
                self.assertEqual((root / "legacy").read_bytes(), b"new")
                self.assertEqual((root / "edited").read_bytes(), b"custom")
                self.assertEqual((root / "unrelated").read_bytes(), b"old")
                report = root / "preserved.txt"
                self.assertEqual(report.read_text().splitlines(), ["edited", "unrelated"])
                (root / "edited").unlink()
                (root / "unrelated").unlink()
                cache.install(generated)
                self.assertFalse(report.exists())

    def test_inventory(self):
        with (HG / "models.tsv").open() as stream:
            rows = list(csv.DictReader(stream, delimiter="\t"))
        expected = {str(p.relative_to(MODELS)) for p in MODELS.glob("*/*.nsb*")
                    if p.parent.name != "cycling" and not p.name.startswith("door_pc_")}
        self.assertCountEqual([row["path"] for row in rows], expected)
        patches = set()
        with ZipFile(MODELS / "heartgold-jp.zip") as archive:
            index = {(item["source"], item["member"], item["offset"]): item["file"]
                     for item in json.loads(archive.read("index.json"))}
            for row in rows:
                with self.subTest(path=row["path"]):
                    key = row["archive"], int(row["member"]), int(row["offset"])
                    source = archive.read(index[key])
                    output = (MODELS / row["path"]).read_bytes()
                    self.assertEqual(len(source), int(row["size"]))
                    self.assertEqual(sha256(source).hexdigest(), row["source_sha256"])
                    self.assertEqual(sha256(output).hexdigest(), row["output_sha256"])
                    self.assertEqual(row["method"], "copy" if source == output else "bsdiff")
                    if source != output:
                        patches.add(Path(row["path"]).name + ".bsdiff")
        self.assertEqual(patches, {p.name for p in (HG / "patches").glob("*.bsdiff")})

    def test_official_sprites(self):
        with (HG / "sprites.tsv").open() as stream:
            sheets = [row["name"] for row in csv.DictReader(stream, delimiter="\t")]
        external = {"elite-four-agatha", "elite-four-lorelei"}
        sheets.append("bike")  # Embedded in a room model, not the NPC archive.
        self.assertCountEqual(sheets, [p.stem for p in (ROOT / "maps/plans").glob("*.png")
                                       if p.stem not in external])
        with (HG / "portraits.tsv").open() as stream:
            rows = list(csv.DictReader(stream, delimiter="\t"))
        for kind, members in [("battle", [56, 88, 152, 160, 168, 176, 184, 312, 424, 608, 624, 640, 728, 744, 752]),
                              ("vs", [2, 4, 6, 7, 8, 9, 10, 11, 12, 17, 18])]:
            self.assertCountEqual([int(r["target"]) for r in rows if r["kind"] == kind], members)
        for row in rows:
            self.assertEqual(len(row["indices"]), 16)
            self.assertEqual(len(row["palette_delta"].split(",")), 16)
            self.assertNotIn(row["name"], {"agatha", "lorelei"})

    def test_pack_hashes_match_published_maps(self):
        files = json.loads((ROOT / "mods/kanto/kenon-map.json").read_text())["files"]
        for line in (HG / "packs.sha256").read_text().splitlines():
            expected, name = line.split("  ")
            self.assertEqual(expected, files["mod/" + name], name)

    def test_local_player_outputs(self):
        cache = ROOT / "extract/heartgold/kanto/mods/kanto"
        if not (cache / "a/2/2/9").is_dir():
            self.skipTest("Run ./game-assets prepare with Black/White data")
        entries = {}
        for manifest in (HG / "packs.sha256", ROOT / "eidos/launcher/src-tauri/src/heartgold.sha256"):
            for line in manifest.read_text().splitlines():
                expected, name = line.split("  ")
                self.assertNotIn(name, entries)
                self.assertEqual(sha256((cache / name).read_bytes()).hexdigest(), expected, name)
                entries[name] = expected
        self.assertEqual(len(entries), 640)
        for asset in ("a/0/7/2/728", "a/0/7/2/729", "a/0/7/2/735", "sprites/rival-red.png",
                      "a/0/7/2/96", "a/0/7/2/97", "a/0/7/2/103", "a/1/8/0/5", "a/1/8/0/27",
                      "a/0/7/2/105", "a/0/7/2/111", "a/0/7/2/113", "a/0/7/2/119",
                      "sprites/rocket-ariana.png", "sprites/rocket-archer.png", "sprites/rocket-petrel.png"):
            self.assertIn(asset, entries)
        for external in ("a/0/4/9/779", "a/0/4/9/780"):
            self.assertNotIn(external, entries)
        if (ROOT / ".git").exists():
            tracked = subprocess.check_output(["git", "ls-files", "mods/kanto", "scenario/sprites/hgss",
                "kenon/core/src/bin/kenon-map/hgss"], cwd=ROOT, text=True).splitlines()
            self.assertFalse(set(tracked).intersection("mods/kanto/" + n for n in entries))
            self.assertFalse([n for n in tracked if "/hgss/" in n and n.endswith(".png")])

    def test_bike_placements(self):
        for plan, count in [("cerulean", 3), ("cerulean-bikes", 7)]:
            data = json.loads((ROOT / "maps/plans" / f"{plan}.json").read_text())
            bikes = [npc for npc in data["npcs"] if npc.get("sheet") == "bike.png"]
            self.assertEqual(len(bikes), count)
            self.assertEqual({npc["sprite"] for npc in bikes}, {196})

    @unittest.skipUnless(os.getenv("HEARTGOLD_JP"), "set HEARTGOLD_JP to a local IPKJ dump")
    def test_rebuild(self):
        subprocess.run([sys.executable, HG / "rebuild.py", os.environ["HEARTGOLD_JP"]], check=True)
