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
        seq = 2076
        for line in (archive / "sdat.txt").read_text().splitlines():
            fields = line.partition("#")[0].split()
            if not fields:
                continue
            kind, name, _, filename, *options = fields
            self.assertTrue((archive / filename).is_file(), filename)
            params = dict(option.split("=", 1) for option in options)
            if kind == "wavarc":
                waves[name] = Path(filename).stem.replace("_", "-")
            elif kind == "bank":
                banks[name] = waves[params["wavarc"]]
            elif kind == "seq":
                bank = banks[params["bank"]]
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
        self.assertEqual(tracks.pop(2104), "poke-flute")
        headers = (MOD / "a/0/1/2/0").read_bytes()
        # Oak's lab uses a native HeartGold sequence outside the MP3 index.
        lab = json.loads((ROOT / "maps/plans/oaks-lab.json").read_text())
        self.assertEqual(tracks.pop(lab["music"]), "oaks-lab")
        self.assertEqual(struct.unpack_from("<4H", headers, 48 * lab["zone"] + 12), (lab["music"],) * 4)
        zones = set()
        with (MUSIC / "maps.csv").open(newline="") as stream:
            for row in csv.DictReader(stream):
                plan = json.loads((ROOT / "maps/plans" / (row["map"] + ".json")).read_text())
                zone, seq = plan["zone"], plan["music"]
                self.assertNotIn(zone, zones)
                zones.add(zone)
                source = MUSIC / row["track"]
                self.assertTrue(source.is_file(), source)
                self.assertEqual(tracks[seq], source.stem, row["map"])
                self.assertEqual(struct.unpack_from("<4H", headers, 48 * zone + 12), (seq,) * 4)
        self.assertEqual(len(zones), 60)
        self.assertCountEqual(tracks.values(), [p.stem for p in MUSIC.glob("*/*.mp3")])
