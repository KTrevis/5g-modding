"""Audit the shipped Kanto map events and dialogue catalogs without a ROM."""
import json
from pathlib import Path
import re
import struct
import sys
import unittest

KANTO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(KANTO / "tools"))
from localize import read

# Keep the nurse, upstairs services and both shop counters on Black's scripts.
# The backpacker is the only civilian in the template. mods/regions/centers.lua
# handles him before local script 3 can display the White Forest message.
STAFF = {0: 10397, 1: 2101, 2: 10100, 3: 10105, 4: 2100, 5: 1, 6: 2}
UNOVA = re.compile(
    r"\b(?:Unova|Unima|Unys|Einall|Teselia|Team Plasma|Juniper|Cheren|Bianca|Ghetsis|"
    r"Nuvema|Accumula Town|Striaton|Nacrene|Castelia|Nimbasa|Driftveil|Mistralton|"
    r"Icirrus|Opelucid|Lacunosa|Undella|Anville|Black City|White Forest|Pinwheel Forest|"
    r"Aralia|Komor|Ghecis|Soffiolieve|Quattroventi|Levantopoli|Zefiropoli|Austropoli|"
    r"Sciroccopoli|Libecciopoli|Ponentopoli|Mistralopoli|Boreduopoli|Fortebrezza|"
    r"Spiraria|Roteolia|Città Nera|Foresta Bianca|Bosco Girandola)\b", re.I)


class DialogueTest(unittest.TestCase):
    def test_native_scripts(self):
        tables = json.loads((KANTO / "eidos_mod.json").read_text())["tables"]
        centers = {int(k) for row in tables for name, path in [row.split()]
                   if name.endswith("_centers") for k in read(KANTO / path) if int(k) > 0}
        headers = (KANTO / "a/0/1/2/0").read_bytes()
        seen = set()
        # Black owns the first 427 zone records. Each header links to its event file.
        for zone in range(427, len(headers) // 48):
            script, bank, events = struct.unpack_from("<H2xH10xH", headers, zone * 48 + 6)
            if events == 0xffff:
                continue
            data = (KANTO / f"a/1/2/5/{events}").read_bytes()
            start = 8 + 20 * data[4]
            for i in range(data[5]):
                npc, event = struct.unpack_from("<H8xH", data, start + 36 * i)
                with self.subTest(zone=zone, npc=npc, script=event):
                    if zone in centers:
                        seen.add(zone)
                        self.assertEqual((script, bank), (2, 3))
                        self.assertEqual(event, 3 if npc == 7 else STAFF.get(npc))
                    else:
                        self.assertEqual(event, 0, "Review inherited dialogue before enabling a native script")
        self.assertEqual(seen, centers)

    def test_pc_lines_follow_black(self):
        for path in (KANTO / "a/0/0/3").glob("314*.msg"):
            lines = read(path)
            self.assertEqual(list(map(int, lines)), list(range(41, 41 + len(lines))), path)
            for key, value in lines.items():
                self.assertNotRegex(value, UNOVA, f"{path.name}: {key}")

    def test_regional_references(self):
        for path in KANTO.glob("strings*.txt"):
            for key, value in read(path).items():
                if key in {"dex.unova.name", "dex.unova.title"}:
                    continue
                self.assertNotRegex(" ".join(value.replace(r"\n", " ").split()), UNOVA,
                                    f"{path.name}: {key}")


if __name__ == "__main__":
    unittest.main()
