"""Keep Kanto's soundtrack index, plans and published zone headers in sync."""
import csv
import json
from pathlib import Path
import struct
import unittest

ROOT = Path(__file__).resolve().parents[2]
MUSIC = ROOT / "scenario/music"
MOD = ROOT / "mods/kanto"


class Music(unittest.TestCase):
    def test_theme_resumes_after_pause(self):
        # Pausing releases the channel. The backward jump must replay the
        # tied note, without repeating the tie command (which releases it).
        seq = (MOD / "wb_sound_data.sdat/pallet_town.sseq").read_bytes()
        start, = struct.unpack_from("<I", seq, 24)
        events = seq[start:]
        self.assertEqual(events[10:12], b"\xc8\x01")  # tie on
        self.assertEqual(events[12:14], bytes([60, 127]))
        self.assertTrue(0 < events[14] <= 12)  # at most 1/8 s at 120 BPM
        self.assertEqual(events[15], 0x94)
        self.assertEqual(int.from_bytes(events[16:19], "little"), 12)

    def test_map_tracks(self):
        archive = MOD / "wb_sound_data.sdat"
        waves, banks, tracks = {}, {}, {}
        with (MUSIC / "hgss.csv").open() as stream:
            catalog = {row["hgss"]: row for row in csv.DictReader(stream)}
        self.assertEqual(set(map(int, catalog)), set(range(1000, 1362)))
        for key, row in catalog.items():
            for kind, ids in (("sseq", [key]), ("sbnk", [row["bank"]]),
                              ("swar", row["waves"].split())):
                for index in ids:
                    file = archive / "hgss" / f"{index}.{kind}"
                    self.assertEqual(file.read_bytes()[:4], kind.upper().encode(), file)
        seq = 2076
        for line in (archive / "sdat.txt").read_text().splitlines():
            fields = line.partition("#")[0].split()
            if not fields:
                continue
            kind, name, _, filename, *options = fields
            self.assertTrue((archive / filename).is_file(), filename)
            params = dict(option.split("=", 1) for option in options)
            if kind == "wavarc":
                waves[name] = filename
            elif kind == "bank":
                banks[name] = (filename, [waves[w] for w in params["wavarc"].split(",")])
            elif kind == "seq":
                bankfile, refs = banks[params["bank"]]
                if name.startswith("HG_"):
                    key = name[3:]
                    row = catalog[key]
                    self.assertEqual(filename, f"hgss/{key}.sseq")
                    self.assertEqual(bankfile, "oaks-lab.sbnk" if row["bank"] == "700"
                                     else f"hgss/{row['bank']}.sbnk")
                    self.assertEqual(refs, ["oaks-lab.swar" if w == "700" else f"hgss/{w}.swar"
                                            for w in row["waves"].split()])
                    self.assertEqual(params["volume"], row["volume"])
                    self.assertEqual(params["player"], "0")
                    tracks[seq] = key
                    seq += 1
                    continue
                bank = Path(refs[0]).stem.replace("_", "-")
                if params["player"] == "0":
                    if seq <= 2093:
                        self.assertEqual(filename, "pallet_town.sseq")
                    tracks[seq] = bank
                elif seq == 2110:
                    self.assertEqual((name, bank, params["player"]), ("PARTY_RESTORED", "party-restored", "4"))
                else:
                    self.assertIn(int(params["player"]), range(1, 6))
                    self.assertEqual(bank, "johto-reels" if seq in (2097,2098) else "johto-slots")
                seq += 1

        # The casino plays its own field tracks from the supplied Japanese SDAT.
        self.assertEqual(tracks.pop(2102), "johto-game")
        self.assertEqual(tracks.pop(2103), "johto-slots")
        self.assertEqual(tracks.pop(2104), "1102")
        headers = (MOD / "a/0/1/2/0").read_bytes()
        self.assertEqual(tracks.pop(2111), "oaks-lab")
        legacy = [tracks.pop(i) for i in range(2076, 2094)]
        self.assertCountEqual(legacy, [p.stem for p in MUSIC.glob("*/*.mp3")])
        for name, key in (("johto-game", "1069"), ("oaks-lab", "1103")):
            self.assertEqual((archive / f"{name}.sseq").read_bytes(),
                             (archive / "hgss" / f"{key}.sseq").read_bytes())
        self.assertEqual((archive / "oaks-lab.sbnk").read_bytes(),
                         (archive / "hgss/700.sbnk").read_bytes())
        self.assertEqual((archive / "oaks-lab.swar").read_bytes(),
                         (archive / "hgss/700.swar").read_bytes())
        tracks.update({2102: "1069", 2111: "1103"})
        zones = set()
        used = set()
        with (MUSIC / "maps.csv").open(newline="") as stream:
            for row in csv.DictReader(stream):
                plan = json.loads((ROOT / "maps/plans" / (row["map"] + ".json")).read_text())
                zone, seq = plan["zone"], plan["music"]
                self.assertNotIn(zone, zones)
                zones.add(zone)
                used.add(seq)
                self.assertEqual(tracks[seq], row["hgss"], row["map"])
                self.assertEqual(struct.unpack_from("<4H", headers, 48 * zone + 12), (seq,) * 4)
        plans = (json.loads(p.read_text()) for p in (ROOT / "maps/plans").glob("*.json"))
        self.assertEqual(zones, {plan["zone"] for plan in plans if "music" in plan})
        # encounter_music.lua starts these on approach, outside map headers.
        self.assertEqual([tracks.pop(i) for i in range(2153, 2157)],
                         ["1113", "1114", "1115", "1112"])
        self.assertEqual(used, set(tracks))
