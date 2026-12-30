"""Run with uv run --with pillow python -m unittest discover -s pokemaps."""

import tempfile
import unittest
from pathlib import Path

import cli
from PIL import Image


class AtlasTests(unittest.TestCase):
    def test_native_crop_across_tiles_and_missing_cell(self):
        plan = {"cols": 2, "rows": 2, "side": 4, "positions": [0, 1, 3]}
        with tempfile.TemporaryDirectory() as tmp:
            folder = Path(tmp)
            for name, color in [("0-0", "red"), ("1-0", "blue"), ("1-1", "yellow")]:
                Image.new("RGB", (4, 4), color).save(
                    folder / (name + ".webp"), lossless=True
                )
            image = cli.render(folder, plan, (3, 3, 6, 6), "white", False)
            self.assertEqual(image.size, (3, 3))
            self.assertEqual(image.getpixel((0, 0)), (255, 0, 0, 255))
            self.assertEqual(image.getpixel((1, 0)), (0, 0, 255, 255))
            self.assertEqual(image.getpixel((0, 1)), (255, 255, 255, 255))
            self.assertEqual(image.getpixel((1, 1)), (255, 255, 0, 255))

    def test_anchor_on_shared_edge(self):
        places = {"hall": {"x": 1.5, "y": 0.5, "label": "Hall", "levels": {}}}
        self.assertEqual(cli.entries(places, 8, (0, 0, 12, 8)), [])
        (room,) = cli.entries(places, 8, (12, 2, 20, 8))
        self.assertEqual(room["anchor"], [12, 4])
        self.assertEqual(room["offset"], [0, 2])

    def test_native_interior_not_padded_grid(self):
        plan = {
            "cols": 2,
            "rows": 2,
            "side": 512,
            "tileHeight": 256,
            "width": 710,
            "height": 404,
        }
        self.assertEqual(cli.bounds(None, plan), (0, 0, 710, 404))
        for value in ("0,0,711,404", "0,0,1,0", "-1,0,20,20", "0,1,2"):
            with self.assertRaises(ValueError):
                cli.bounds(value, plan)

    def test_large_plan_requires_overview(self):
        plan = {"cols": 30, "rows": 30, "side": 512, "positions": []}
        with self.assertRaises(ValueError):
            cli.render(None, plan, cli.bounds(None, plan), "transparent", False)
        preview = cli.render(None, plan, cli.bounds(None, plan), "transparent", True)
        self.assertEqual(preview.size, (1600, 1600))
