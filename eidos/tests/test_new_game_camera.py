"""Check the real track reader and camera math without starting Eidos."""
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]
MOD = ROOT / "mods/cinematics"

READER = r"""
#include "new_game_camera.h"

int main(void)
{
    static CameraTrack track;
    int p[6];
    if (scanf("%d%d%d%d%d%d ", p, p+1, p+2, p+3, p+4, p+5) != 6 ||
        !read_camera_track(stdin, &track))
        return 1;
    printf("%u %u %u %u\n", track.count, track.fade_in, track.fade_out, track.hide_player);
    for (unsigned i = 0; i < track.count; ++i) {
        const CameraSample *sample = &track.samples[i];
        printf("%d %d %.17g\n", coordinate(0, p, sample), coordinate(0, p + 1, sample),
               sample->zoom);
    }
    return 0;
}
"""


class CameraTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        temp = tempfile.TemporaryDirectory()
        cls.addClassCleanup(temp.cleanup)
        cls.reader = Path(temp.name) / "reader"
        subprocess.run(["cc", "-std=c99", "-Wall", "-Wextra", "-Werror",
                        "-I", ROOT / "eidos/demo", "-x", "c", "-", "-o", cls.reader],
                       input=READER, text=True, check=True)
        geometry = (ROOT / "mods/kanto/new-game-flyover.txt").read_text().split()
        cls.anchors = list(map(int, geometry[2:]))

    def read(self, track):
        data = " ".join(map(str, self.anchors)) + "\n" + track
        return subprocess.run([self.reader], input=data, text=True, capture_output=True)

    def test_existing_camera(self):
        subprocess.run([sys.executable, MOD / "build_track.py", "--check"], check=True)
        result = self.read((MOD / "new-game-camera.txt").read_text())
        self.assertEqual(result.returncode, 0)
        header, *rows = result.stdout.splitlines()
        self.assertEqual(header, "301 1 1 1")
        self.assertEqual(len(rows), 301)
        for i, row in enumerate(rows):
            t = i / 300
            t = t * t * (3 - 2 * t)
            s = 1 - t
            x, z, zoom = row.split()
            for value, (a, b, c) in zip((x, z), (self.anchors[::2], self.anchors[1::2])):
                old = 32768 + int(65536 * (s*s*a + 2*s*t*b + t*t*c))
                self.assertEqual(int(value), old, i)
            self.assertEqual(float(zoom), 1.24 - 0.46*t, i)

    def test_custom_track(self):
        result = self.read("CAM1 2 0 1 0\n1 0 0 1\n0 0 1 2\n")
        self.assertEqual(result.returncode, 0)
        header, start, end = result.stdout.splitlines()
        self.assertEqual(header, "2 0 1 0")
        self.assertEqual(int(start.split()[0]), 32768 + 65536*self.anchors[0])
        self.assertEqual(int(end.split()[0]), 32768 + 65536*self.anchors[4])

    def test_invalid_track(self):
        valid = "CAM1 2 1 1 1\n1 0 0 1\n0 0 1 1\n"
        for track in ("", valid[:-3], valid + "extra", valid.replace("CAM1", "CAM2"),
                      valid.replace(" 2 ", " 99999 "), valid.replace("2 1", "2 3"),
                      *(valid.replace("0 0 1 1", row) for row in
                        ["0 0 0 1", "-1 2 0 1", "nan 0 1 1", "0 0 1 inf", "0 0 1 0"])):
            with self.subTest(track=track):
                self.assertEqual(self.read(track).returncode, 1)


if __name__ == "__main__":
    unittest.main()
