"""Check the actual display lists shipped with Kanto, including block seams."""
from pathlib import Path
import subprocess
import unittest


class TexelDensity(unittest.TestCase):
    def test_published_land_blocks(self):
        root = Path(__file__).resolve().parents[2]
        result = subprocess.run(
            ["./scripts/maps/kenon-map", "stretch", "mods/kanto/a/0/0/8"],
            cwd=root, capture_output=True, text=True,
        )
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
