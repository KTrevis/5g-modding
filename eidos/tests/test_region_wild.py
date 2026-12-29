"""Where each species lives, from the encounter tables, rods and region file."""
from pathlib import Path
import struct
import subprocess
import tempfile
import unittest

EIDOS = Path(__file__).resolve().parents[1]
HARNESS = r"""
#include <assert.h>
#include <stdlib.h>
#include <string.h>
#include "region_wild.h"
#include "logo_cutin.h"
#include "port.h"

static BwMapRegion region = {.key="isles", .zone_count=5, .zones={100,101,102,103,104}};
static u32 generation = 1;
static int reads;
u32 bw_data_generation(void) { return generation; }
int bw_data_path(char *path, size_t n, const char *file)
{
    return snprintf(path, n, "%s", file) >= (int)n;
}
/* 100 has a table, 101 only a rod, 102 borrows 100's marker, 104 its parent's. */
u32 ZONEDATA_GetEncountId(u32 zone) { return zone == 100 ? 0 : zone == 102 ? 1 : zone == 104 ? 2 : 0xffff; }
u32 ZONEDATA_GetParentZoneId(u32 zone) { return zone == 104 ? 103 : zone; }
int bw_fishing_is_rod(u32 item) { return item == 665; }
int bw_fishing_member(u16 rod, u16 zone) { return rod == 665 && zone == 101 ? 3 : -1; }
int bw_arc_open(BwArcFile *arc, const char *rel)
{
    assert(!strcmp(rel, "a/1/2/6"));
    arc->count = 4;
    ++reads;
    return 0;
}
void bw_arc_close(BwArcFile *arc) { (void)arc; }
long bw_arc_read_member(BwArcFile *arc, u32 member, void *dst, u32 size)
{
    char name[8];
    (void)arc;
    snprintf(name, sizeof name, "%u", (unsigned)member);
    FILE *f = fopen(name, "rb");
    assert(f);
    long n = (long)fread(dst, 1, size, f);
    fclose(f);
    return n;
}
/* region_assets.c's archive paths are not used here. */
const char *bw_region_badge_key(void) { abort(); }
int eidos_ui_active(void) { abort(); }
u8 *bw_badge_cutin_archive(const char *rel, u32 *size) { (void)rel; (void)size; abort(); }
u8 *bw_logo_cutin_archive(const char *rel, u32 *size) { (void)rel; (void)size; abort(); }
u8 *bw_vfs_archive_copy(const char *rel, u32 *size) { (void)rel; (void)size; abort(); }
u32 bw_vfs_adopt(const char *rel, u8 *img, u32 size, u32 refs)
{
    (void)rel; (void)img; (void)size; (void)refs; abort();
}
int bw_narc_member(const u8 *img, u32 size, u32 index, const u8 **data, u32 *len)
{
    (void)img; (void)size; (void)index; (void)data; (void)len; abort();
}

static int at(u32 species) { return bw_region_wild(&region, species)[0]; }

int main(void)
{
    const BwMapLabel *labels;
    assert(at(16) == 1);            /* walking at 100 */
    assert(at(17) == 1);            /* a form of 17 in the last season */
    assert(at(60) == 0);            /* a kind with no rate is never met */
    assert(at(129) == 2);           /* the rod's fish at 101 */
    assert(at(19) == 0);            /* the rod's table holds no walking Pokemon */
    assert(at(41) == 1);            /* 102 shows at 100's marker */
    assert(at(74) == 4);            /* 104 shows at its parent's */
    assert(at(92) == 2 && at(93) == 2);     /* scripted at 101 */
    assert(at(150) == 0 && at(0) == 0);
    assert(!bw_region_wild(&region, 2048));
    assert(reads == 1);
    ++generation;
    assert(at(16) == 1 && reads == 2);
    int n = bw_region_labels("isles", &labels);
    assert(n == 3 && bw_region_marker(labels, n, 102) == 0 && bw_region_marker(labels, n, 777) == -1);
    const BwAreaShape *shape = bw_region_shapes();
    assert(shape[0].kind == BW_AREA_ROAD && shape[0].points == 3 && shape[0].at[2][0] == 5 && shape[0].at[2][1] == 6);
    assert(shape[1].kind == BW_AREA_TOWN && shape[2].kind == BW_AREA_SPOT);
    BwMapRegion missing = {.key="missing"};
    assert(!bw_region_wild(&missing, 16));
    return 0;
}
"""
KINDS = {"grass": (0, 0), "surf": (3, 36), "fish": (5, 46)}


def table(**kinds):
    data = bytearray(232)
    for name, (rate, species) in kinds.items():
        kind, slot = KINDS[name]
        data[kind] = rate
        struct.pack_into("<H", data, 8 + 4 * slot, species)
    return bytes(data)


class RegionWild(unittest.TestCase):
    def test_places(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "isles.txt").write_text("100 10 10 Path\n101 30 30 Lake\n103 50 50 Cave\n")
            (root / "isles_wild.txt").write_text("# comment\n102 100\n101 101 92 93\n")
            (root / "isles_area.txt").write_text("# comment\n100 1 2 3 4 5 6\n101\n999 1 1 2 2\n")
            plain = table(grass=(20, 16), surf=(0, 60))
            (root / "0").write_bytes(plain * 3 + table(grass=(20, 17 | 1 << 11)))
            (root / "1").write_bytes(table(grass=(10, 41)))
            (root / "2").write_bytes(table(grass=(10, 74)))
            (root / "3").write_bytes(table(grass=(10, 19), fish=(30, 129)))
            subprocess.run(["cc", "-std=c99", "-Wall", "-Wextra", "-Werror", "-I", EIDOS / "sdk",
                            "-x", "c", "-", EIDOS / "sdk/region_wild.c", EIDOS / "sdk/region_assets.c",
                            "-o", "wild"], input=HARNESS, cwd=root, text=True, check=True)
            subprocess.run([root / "wild"], cwd=root, check=True)


if __name__ == "__main__":
    unittest.main()
