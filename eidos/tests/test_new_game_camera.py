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
        printf("%d %d %.17g %u %u\n", coordinate(0, p, sample), coordinate(0, p + 1, sample),
               sample->zoom, camera_yaw(0, sample), camera_pitch(8192, sample));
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

    def test_opening_shots(self):
        subprocess.run([sys.executable, MOD / "build_track.py", "--check"], check=True)
        result = self.read((MOD / "new-game-camera.txt").read_text())
        self.assertEqual(result.returncode, 0)
        header, *rows = result.stdout.splitlines()
        self.assertEqual(header.split()[1:], ["1", "1", "1"])
        self.assertEqual(int(header.split()[0]), len(rows))
        poses = [tuple(map(float, row.split())) for row in rows]
        # The last shot ends on the third anchor with the usual field angle.
        x, z, zoom, yaw, pitch = poses[-1]
        self.assertEqual((x, z), tuple(32768 + 65536*n for n in self.anchors[4:]))
        self.assertEqual((zoom, yaw, pitch), (0.78, 0, 8192))
        # Within a shot the camera glides. Only the cuts jump.
        cuts = 0
        for before, after in zip(poses, poses[1:]):
            turn = abs((after[3] - before[3] + 32768) % 65536 - 32768)
            move = max(abs(after[0] - before[0]), abs(after[1] - before[1]))
            cuts += turn > 182 or move > 65536 / 4
        self.assertEqual(cuts, 3)

    def test_custom_track(self):
        result = self.read("CAM1 2 0 1 0\n1 0 0 1\n0 0 1 2\n")
        self.assertEqual(result.returncode, 0)
        header, start, end = result.stdout.splitlines()
        self.assertEqual(header, "2 0 1 0")
        self.assertEqual(int(start.split()[0]), 32768 + 65536*self.anchors[0])
        self.assertEqual(int(end.split()[0]), 32768 + 65536*self.anchors[4])
        self.assertEqual(start.split()[3:], ["0", "8192"])  # CAM1 has no angles.

    def test_angles(self):
        result = self.read("CAM2 3 0 0 0\n1 0 0 1 90 0\n1 0 0 1 -90 -90\n1 0 0 1 0 90\n")
        self.assertEqual(result.returncode, 0)
        rows = [row.split()[3:] for row in result.stdout.splitlines()[1:]]
        self.assertEqual(rows, [["16384", "8192"], ["49152", "1024"], ["0", "15360"]])

    def test_invalid_track(self):
        valid = "CAM1 2 1 1 1\n1 0 0 1\n0 0 1 1\n"
        for track in ("", valid[:-3], valid + "extra", valid.replace("CAM1", "CAM2"), valid.replace("CAM1", "CAM3"),
                      "CAM2 2 0 0 0\n1 0 0 1 0 0\n1 0 0 1 181 0\n",
                      "CAM2 2 0 0 0\n1 0 0 1 0 0\n1 0 0 1 0 -91\n",
                      valid.replace(" 2 ", " 99999 "), valid.replace("2 1", "2 3"),
                      *(valid.replace("0 0 1 1", row) for row in
                        ["0 0 0 1", "-1 2 0 1", "nan 0 1 1", "0 0 1 inf", "0 0 1 0"])):
            with self.subTest(track=track):
                self.assertEqual(self.read(track).returncode, 1)


if __name__ == "__main__":
    unittest.main()
