"""Check the scenes of a mod's professor without starting Eidos."""
from pathlib import Path
import re
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]
MOD = ROOT / "mods/kanto"
GAME_LINES = 33

# The rows a scenario ends with: its jump, then the ones an answer of No reaches.
DRIVER = r"""
#include <stdio.h>
#include "new_game_professor.h"
#include "trainer_class.h"

static const char *folder;
int bw_data_path(char *out, size_t size, const char *name)
{
    return snprintf(out, size, "%s/%s", folder, name) >= (int)size;
}
int bw_trainer_class_valid(u32 id) { return id > 0 && id < 126; }

int main(int argc, char **argv)
{
    static const int counts[11] = { 3, 10, 1, 19, 7, 11, 5, 13, 4, 18, 4 };
    BwIntroRow game[20] = {{ 0 }};
    folder = argv[argc - 1];
    bw_professor_begin();
    printf("%u %u %u\n", bw_professor_class(), bw_professor_friend(), bw_professor_rival());
    for (u32 n = 0; n < 11; n++) {
        for (int i = 0; i < 20; i++) {
            game[i].tag = i < counts[n] ? 30 : 0;       /* lines 6 to 25 */
            game[i].data[0] = 6 + i;
        }
        game[counts[n] - 1].tag = 1;
        game[counts[n] - 1].data[0] = 5;
        const BwIntroRow *rows = bw_professor_rows(n, game);
        printf("%d", rows == game);
        for (int i = 0; i < (n == 9 ? 20 : counts[n]); i++)
            printf(" %u:%u:%u:%u", rows[i].tag, rows[i].data[0], rows[i].data[1], rows[i].tail);
        printf("\n");
    }
    bw_professor_end();
    return bw_professor_class() != 0 || bw_professor_rows(0, game) != game;
}
"""


class ProfessorTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        temp = tempfile.TemporaryDirectory()
        cls.addClassCleanup(temp.cleanup)
        cls.folder = Path(temp.name)
        cls.driver = cls.folder / "driver"
        subprocess.run(["cc", "-std=c99", "-Wall", "-Wextra", "-Werror", "-I", ROOT / "eidos/sdk",
                        "-I", ROOT / "eidos/include", ROOT / "eidos/sdk/new_game_professor.c",
                        "-x", "c", "-", "-o", cls.driver], input=DRIVER, text=True, check=True)
        cls.config = (MOD / "new-game-professor.txt").read_text()

    def read(self, config):
        (self.folder / "new-game-professor.txt").write_text(config)
        run = subprocess.run([self.driver, self.folder], text=True, capture_output=True, check=True)
        head, *rows = run.stdout.splitlines()
        return head, [[tuple(map(int, cell.split(":"))) for cell in row.split()[1:]] for row in rows], rows

    def test_scenes(self):
        head, scenes, raw = self.read(self.config)
        self.assertEqual(head, "118 122 117")
        self.assertTrue(all(row.startswith("0") for row in raw))
        for scene in scenes:
            # The jump to the next scene survives, wherever it stands.
            self.assertEqual(scene[-1][:2], (1, 5))
            self.assertNotIn(0, [row[0] for row in scene])
        # Red, then Blue, then the player. They leave together.
        band = [row for row in scenes[9] if row[0] in (29, 45, 46)]
        self.assertEqual(band, [(29, 0, 0, 0), (45, 0, 0, 0), (29, 2, 1, 0), (29, 3, 1, 0), (29, 4, 1, 0),
                                (29, 2, 0, 1), (29, 3, 0, 1), (29, 4, 0, 0), (46, 0, 0, 0), (29, 0, 1, 0)])

    def test_every_line_exists_after_the_games(self):
        _, scenes, _ = self.read(self.config)
        lines = {int(n) for n in re.findall(r"^(\d+) = ", (MOD / "a/0/0/2/44.msg").read_text(), re.M)}
        self.assertGreaterEqual(min(lines), GAME_LINES)
        # The game's intro never says its lines 14 and 15, nor Yes and No as speech.
        spoken = {row[1] for scene in scenes for row in scene if row[0] == 21}
        self.assertEqual(spoken - lines, {GAME_LINES + 14 - 6, GAME_LINES + 15 - 6})

    def test_invalid_files_keep_the_games_intro(self):
        for config in ("", "professor = 118\n", self.config + "extra = 1\n",
                       self.config.replace("122", "500"), self.config.replace("lines = 33", "lines = 6")):
            with self.subTest(config=config):
                head, _, raw = self.read(config)
                self.assertEqual(head, "0 0 0")
                self.assertTrue(all(row.startswith("1") for row in raw))


if __name__ == "__main__":
    unittest.main()
