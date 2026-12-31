import importlib.util
import json
from pathlib import Path
import tempfile
import unittest

from maps.audit_void import exposures, inspect_image, outdoor, reachable, sample


class EdgeTests(unittest.TestCase):
    def test_all_outdoor_maps_have_a_backdrop(self):
        root = Path(__file__).resolve().parents[2]
        plans = (json.loads(path.read_text()) for path in (root / "maps/plans").glob("*.json"))
        outside = {p["zone"] for p in plans if outdoor(p)}
        table = root / "mods/kanto/field_margins.txt"
        configured = set()
        for line in table.read_text().splitlines():
            row = line.partition("#")[0].strip()
            if row:
                zone, code = map(int, row.split("="))
                self.assertIn(code, range(1, 7))
                self.assertNotIn(zone, configured)
                configured.add(zone)
        self.assertEqual(configured, outside)

    def test_skip_retired_piers_and_caves(self):
        self.assertFalse(outdoor(dict(zone=819, rows=[["grass"]])))
        self.assertFalse(outdoor(dict(zone=970, hgss_land={}, rows=[["cave_floor"]])))
        self.assertTrue(outdoor(dict(zone=977, hgss_land={}, rows=[["snow"]])))

    def test_missing_corner_between_two_neighbors(self):
        blocks = {(1, 1), (2, 1), (1, 0)}
        self.assertEqual(dict(exposures(62, 33, blocks)), {"NE": 60})
        blocks.add((2, 0))
        self.assertEqual(list(exposures(62, 33, blocks)), [])

    def test_blocked_pocket(self):
        self.assertEqual(reachable({(0, 0), (1, 0), (2, 1)}, [(0, 0)]), {(0, 0), (1, 0)})

    def test_keep_separate_land_and_water_views(self):
        def point(x, surf):
            return dict(zone=1, x=x, z=10, matrix_x=x, matrix_z=10, surf=surf, edges={"E": x})
        self.assertEqual(list(sample([point(26, False), point(27, False), point(30, True)])),
                         [point(27, False), point(30, True)])


@unittest.skipUnless(importlib.util.find_spec("PIL"), "Pillow required for screenshot tests")
class ScreenshotTests(unittest.TestCase):
    def test_field_and_transition(self):
        from PIL import Image
        with tempfile.TemporaryDirectory() as work:
            path = Path(work) / "field.png"
            field = Image.new("RGB", (400, 180), "green")
            field.paste((66, 24, 148), (150, 70, 200, 120))
            field.save(path)
            self.assertEqual(inspect_image(path), 0)
            field.paste((45, 25, 118), (360, 0, 400, 180))
            field.save(path)
            self.assertEqual(inspect_image(path), 10)
            field.paste((35, 10, 100), (360, 0, 400, 180))
            field.save(path)
            self.assertEqual(inspect_image(path), 10)
            field.paste("black", (170, 45, 230, 95))
            field.save(path)
            self.assertEqual(inspect_image(path), 10)
            field.paste("black", (0, 0, 100, 180))
            field.save(path)
            self.assertIsNone(inspect_image(path))
