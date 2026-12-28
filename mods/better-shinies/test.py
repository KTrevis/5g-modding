"""Run from this directory with python3 test.py. Requires Node and the WASI SDK."""
import json
from pathlib import Path
import subprocess
import tempfile
import unittest

from build import QOL, ROOT, build, catalog


class CatalogTests(unittest.TestCase):
    def test_bad_rules(self):
        for value in ([], [0, 1], [650, 1], [1, 0], [1, 16], [1, True], "#abc", 9):
            with self.subTest(value=value), self.assertRaises(ValueError):
                catalog(json.dumps([{"species": 1, "name": "a", "colors": {"1": value}}]))
        rule = '{"species":1,"name":"a","colors":{"1":"#123456"}}'
        for text in ("[]", f"[{rule},{rule}]", rule.replace('"1":', '"0":'),
                     rule.replace('"1":', '"1":[2,1],"1":')):
            with self.subTest(text=text), self.assertRaises(ValueError):
                catalog(text if text.startswith("[") else f"[{text}]")

    def test_wasm(self):
        with tempfile.TemporaryDirectory() as folder:
            release = Path(folder) / "release.wasm"
            build((ROOT / "palettes.json").read_text(), release)
            self.assertEqual(release.read_bytes(), (QOL / "mod.wasm").read_bytes())
            # Every species copies the next one, including a cycle back to 1.
            full = Path(folder) / "full.wasm"
            build(json.dumps([
                {"species": i, "name": str(i),
                 "colors": {"1": [i % 649 + 1, 1], "15": "#FF8000"}}
                for i in range(1, 650)
            ]), full)
            subprocess.run(["node", ROOT / "test.mjs", release, full], check=True)


if __name__ == "__main__":
    unittest.main()
