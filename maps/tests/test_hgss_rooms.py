"""Indoor furniture and communication rooms share the same DS resource banks."""
import json
import unittest
from pathlib import Path
from zipfile import ZipFile

from maps.hgss_land import narc

ROOT = Path(__file__).resolve().parents[2]
MODELS = ROOT / "assets/models/hgss"


class InteriorCatalog(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.plans = {p.stem: json.loads(p.read_text()) for p in (ROOT / "maps/plans").glob("*.json")}

    def test_room_models_match_archived_members(self):
        props = narc("a/1/4/8")
        members = {o["model"] - 0xD000 for a in self.plans.values()
                   for o in a.get("props", []) if 0xD000 <= o["model"] < 0xE000}
        with ZipFile(MODELS / "heartgold-jp.zip") as archive:
            names = {int(Path(p).stem.split("_")[0]): p for p in archive.namelist()
                     if p.startswith("room/") and p.endswith(".nsbmd")}
            for member in members:
                with self.subTest(member=member):
                    # Kenon can read props directly from the HGSS archive.
                    model = props[member]
                    extracted = MODELS / "room" / f"{member}.nsbmd"
                    if extracted.exists():
                        self.assertEqual(extracted.read_bytes(), model)
                    self.assertEqual(model, archive.read(names[member]))

    def test_interior_assets_match_archived_members(self):
        with ZipFile(MODELS / "heartgold-jp.zip") as archive:
            for filename, member in [
                ("elevator/372.nsbmd", "land/372_m_elevator01_00_.nsbmd"),
                ("elevator/44.nsbtx", "a/0/4/4/44.nsbtx"),
                *((f"elevator/{clip}", f"a/1/0/6/{clip}") for clip in
                  ("200.nsbtp", "201.nsbtp", "224.nsbta", "225.nsbta")),
                *((f"vermilion/{clip}", f"a/1/0/6/{clip}") for clip in
                  ("192.nsbta", "193.nsbtp", "194.nsbca", "195.nsbta", "196.nsbtp", "197.nsbca")),
                ("league/241.nsbmd", "land/241_m_leag01_00_00c.nsbmd"),
                ("league/26.nsbtx", "a/0/4/4/26.nsbtx"),
                ("league/41.nsbtx", "a/0/4/4/41.nsbtx"),
                *((f"league/{290+i}.nsbmd", f"land/{290+i}_m_gof0{i}_00_00c.nsbmd") for i in range(1, 5)),
                ("league/65.nsbtx", "a/0/4/4/65.nsbtx"),
                ("league/295.nsbmd", "land/295_m_champ01_00_00c.nsbmd"),
                ("celadon/316.nsbmd", "land/316_m_gym1201_00_00c.nsbmd"),
                ("celadon/374.nsbmd", "land/374_m_gym1201_00_01c.nsbmd"),
                ("celadon/52.nsbtx", "a/0/4/4/52.nsbtx"),
                ("celadon/199.nsbta", "a/1/0/6/199.nsbta"),
                ("name-rater/280.nsbmd", "land/280_m_name01_00_00c.nsbmd"),
                ("name-rater/27.nsbtx", "a/0/4/4/27.nsbtx"),
                ("name-rater/42.nsbtx", "a/0/4/4/42.nsbtx"),
                ("name-rater/88.nsbta", "a/1/0/6/88.nsbta"),
                ("silph/303.nsbmd", "land/303_m_sylph01_00_00c.nsbmd"),
                ("silph/39.nsbtx", "a/0/4/4/39.nsbtx"),
                ("silph/181.nsbca", "a/1/0/6/181.nsbca"),
                ("pewter/318.nsbmd", "land/318_m_gym1401_00_00c.nsbmd"),
                ("saffron/314.nsbmd", "land/314_m_gym1001_00_00c.nsbmd"),
                ("saffron/50.nsbtx", "a/0/4/4/50.nsbtx"),
                ("saffron/206.nsbta", "a/1/0/6/206.nsbta"),
                ("pewter/54.nsbtx", "a/0/4/4/54.nsbtx"),
            ]:
                self.assertEqual((MODELS / filename).read_bytes(), archive.read(member))

    def test_link_rooms_retain_black_furniture_and_finishes(self):
        by_zone = {a["zone"]: a for a in self.plans.values()}
        for center in by_zone.values():
            if not center.get("pokemon_center"):
                continue
            with self.subTest(zone=center["zone"]):
                stairs, = [w for w in center["warps"] if w["kind"] != "exit"]
                link = by_zone[stairs["to"][0]]
                self.assertEqual(link["warps"][stairs["to"][1]]["to"][0], center["zone"])
                self.assertFalse(any(o["model"] >= 0xD000 for o in link["props"]))
                for key in ("floor", "wall", "carpet"):
                    self.assertFalse(link["room"].get(key, "").startswith("hg_i_"))

    def test_club_and_diner_have_different_furniture(self):
        def furniture(name):
            return {(o["model"], tuple(o["bounds"])) for o in self.plans[name]["props"]}
        self.assertNotEqual(furniture("celadon-restaurant"), furniture("saffron-club"))
