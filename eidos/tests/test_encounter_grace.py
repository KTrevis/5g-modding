"""Wild encounter rates before and after the first partner, and the step roll."""
from pathlib import Path
import re
import subprocess
import tempfile
import unittest

EIDOS = Path(__file__).resolve().parents[1]
HARNESS = r"""
#include <assert.h>
typedef unsigned short u16;
typedef unsigned int u32;
struct FieldMap;
struct EncountStepWork;
struct GameData { u32 partySize; };
typedef struct { unsigned char rate[7]; } EncountData;
typedef struct {
    struct FieldMap *fieldMap;
    struct GameData *gameData;
    EncountData *encountData;
} FieldEncount;
const u32 *GAME_DATA_GetMyParty(const struct GameData *game) { return &game->partySize; }
u32 POKEPARTY_GetCount(const u32 *party) { return *party; }
//RATE
static u32 count, rolls[2];
static int grace, used;
u16 FIELDMAP_GetZoneId(struct FieldMap *map) { (void)map; return 455; }
u32 FIELD_ENCOUNT_RandRatePercent(void) { assert(used < 2); return rolls[used++]; }
static int roll(int pause, u32 steps, u32 rate, u32 a, u32 b);
//ROLL
static int roll(int pause, u32 steps, u32 rate, u32 a, u32 b)
{
    FieldEncount encount = {0};
    grace = pause; count = steps; rolls[0] = a; rolls[1] = b; used = 0;
    return FIELD_ENCOUNT_CheckEncountRoll(&encount, 0, rate);
}
u32 FIELD_ENCOUNT_GetStepCount(struct EncountStepWork *work) { (void)work; return count; }
int bw_encounter_grace(u16 zone) { assert(zone == 455); return grace; }

int main(void)
{
    struct GameData game = {0};
    EncountData data = {{10, 4, 8, 6, 0, 30, 20}};
    FieldEncount field = {0, &game, &data};
    for (int type = 0; type < 7; type++)
        assert(FIELD_ENCOUNT_GetEncountRate(&field, type, 3) == 0);
    game.partySize = 1;
    assert(FIELD_ENCOUNT_GetEncountRate(&field, 0, 3) == 13);
    assert(FIELD_ENCOUNT_GetEncountRate(&field, 1, -6) == 0);
    assert(FIELD_ENCOUNT_GetEncountRate(&field, 4, 3) == 0);
    assert(FIELD_ENCOUNT_GetEncountRate(&field, 0xff, 3) == 0);
    /* Black: nothing before a step, 2% on the first, then rate + 1 percent. */
    assert(!roll(0, 0, 100, 0, 0) && used == 0);
    assert(roll(0, 1, 50, 1, 0) && !roll(0, 1, 50, 2, 0));
    assert(roll(0, 2, 6, 6, 0) && !roll(0, 2, 6, 7, 0) && used == 1);
    /* A pause: one step in twenty reaches the same roll. */
    assert(!roll(8, 2, 100, 5, 0) && used == 1);
    assert(roll(8, 8, 6, 4, 6) && !roll(8, 8, 6, 4, 7));
    assert(roll(8, 1, 50, 4, 1) && !roll(8, 1, 50, 4, 2));
    /* Over after the eighth step. */
    assert(roll(8, 9, 6, 6, 0) && used == 1);
    return 0;
}
"""


class EncounterGrace(unittest.TestCase):
    def test_roll(self):
        source = (EIDOS / "stubs/ov/patch_ov021_field_encount.c").read_text()
        found = re.search(r"struct EncountStepWork;\nextern.*?^}\n", source, re.M | re.S)
        self.assertIsNotNone(found)
        rate = re.search(r"^int FIELD_ENCOUNT_GetEncountRate\(.*?^}\n", source, re.M | re.S)
        self.assertIsNotNone(rate)
        with tempfile.TemporaryDirectory() as tmp:
            subprocess.run(["cc", "-std=c99", "-Wall", "-Wextra", "-Werror", "-x", "c", "-", "-o", "roll"],
                           input=HARNESS.replace("//ROLL", found[0]).replace("//RATE", rate[0]),
                           cwd=tmp, text=True, check=True)
            subprocess.run([Path(tmp) / "roll"], check=True)


if __name__ == "__main__":
    unittest.main()
