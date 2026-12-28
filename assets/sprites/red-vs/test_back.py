"""Check the packed cells against the source poses and their animation timeline."""
import unittest
import numpy as np
from PIL import Image

import build


class RivalBacks(unittest.TestCase):
    def test_cells(self):
        sheet = np.array(Image.open(build.HERE / "backs.png"))
        for y in (2, 164):
            frames = np.stack([sheet[y:y+160:2, x:x+160:2] for x in range(2, 812, 162)])
            poses, _ = build.encode(frames)
            texture, parts = build.pack_parts(
                [part for i, pose in enumerate(poses) for part in build.split_pose(pose, i)])
            self.assertEqual(len(parts), 20)
            for i, pose in enumerate(poses):
                restored = np.zeros_like(pose)
                for j, (px, py) in enumerate(build.PIVOTS[i]):
                    x, y0, w, h, s, t = parts[4*i+j]
                    left, top = px+x, py-y0
                    region = restored[top:top+h, left:left+w]
                    tile = texture[t:t+h, s:s+w]
                    np.copyto(region, tile, where=tile != 0)
                np.testing.assert_array_equal(restored, pose)

    def test_tracks(self):
        tracks = build.throw_tracks()
        self.assertEqual(len(tracks), 4)
        for layer, track in enumerate(tracks):
            self.assertEqual(sum(duration for _, duration in track), 100)
            self.assertEqual({key[0] for key, _ in track}, set(range(layer, 20, 4)))
            self.assertEqual(track[50][0][0], 8+layer)
            self.assertEqual(track[-1][0], track[-2][0])
        for layer in (0, 1, 3):
            self.assertGreater(len({key[1] for key, _ in tracks[layer]}), 5)


if __name__ == "__main__":
    unittest.main()
