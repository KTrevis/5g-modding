"""Offline checks for the HGSS audio layer. Run after ./scripts/assets/game-assets prepare."""
from collections import Counter
from pathlib import Path
import unittest

import audio_library as audio


RAW = Path(__file__).resolve().parents[2] / "extract/heartgold/raw"


class TestAudioLibrary(unittest.TestCase):
    def test_complete_references(self):
        members = list(audio.iter_ranges(RAW))
        self.assertEqual(len(members), 4199)
        files = {path for path, _, _, _ in members}
        self.assertEqual(len(files), len(members))
        metadata = audio.metadata(RAW)
        text = metadata[f"{audio.DIRECTORY}/sdat.txt"].decode("ascii")
        entries = {}
        used = set()
        for row in text.splitlines():
            kind, name, eq, path, *settings = row.split()
            self.assertEqual(eq, "=")
            self.assertNotIn(name, entries)
            used.add(f"{audio.DIRECTORY}/{path}")
            options = dict(field.split("=") for field in settings)
            if kind == "seq":
                self.assertEqual(entries[options["bank"]][0], "bank")
                self.assertIn(int(options["player"]), range(6))
            if kind == "bank":
                for wave in options["wavarc"].split(","):
                    self.assertEqual(entries[wave][0], "wavarc")
            entries[name] = (kind, path, options)
        self.assertEqual(used, files)
        self.assertEqual(Counter(row[0] for row in entries.values()),
                         {"seq": 2201, "bank": 1078, "wavarc": 1078})
        self.assertEqual(entries["SEQ_1001"][2]["player"], "0")
        self.assertEqual(entries["SEQ_1500"][2]["player"], "2")
        self.assertNotEqual(entries["PBR_SEQ_1500"][1], entries["SEQ_1500"][1])
        for i in range(1000, 1362):
            self.assertIn(f"SEQ_{i}", entries)

    def test_truncated_archive(self):
        with self.assertRaises(ValueError):
            list(audio._members((RAW / audio.ARCHIVES[0][1]).read_bytes()[:512]))


if __name__ == "__main__":
    unittest.main()
