"""Feed a published snapshot to the DS row builder and the tracker."""
from pathlib import Path
import subprocess
import tempfile
import unittest

EIDOS = Path(__file__).resolve().parents[1]
HARNESS = r"""
#include <assert.h>
#include <stdlib.h>
#include "regions.c"
#include "vfs.h"

static BwMapRegion region = {
    .key="isles", .label="Isles", .zone_count=4, .zones={100,101,102,103},
    .count=1, .towns={{103,17,18,1}},
    .point_count=4, .points={
        {100,3,2,0,1,4,5}, {101,4,2,0,2,4,6}, {102,0,2,0,2,4,6}, {103,1,1,1,0,8,7},
    },
};

static u32 generation = 1;
static int index_reads;
int bw_data_path(char *path, size_t n, const char *file)
{
    if (!strcmp(file, "isles.txt")) ++index_reads;
    return snprintf(path, n, "%s", file) >= (int)n;
}
u32 bw_data_generation(void) { return generation; }
/* These archive paths are independent of the standalone map assets. */
const char *bw_region_badge_key(void) { abort(); }
int eidos_ui_active(void) { abort(); }
u8 *bw_vfs_archive_copy(const char *rel, u32 *size)
{
    (void)rel; (void)size; abort();
}
u32 bw_vfs_adopt(const char *rel, u8 *img, u32 size, u32 refs)
{
    (void)rel; (void)img; (void)size; (void)refs; abort();
}
int bw_narc_member(const u8 *img, u32 size, u32 index, const u8 **data, u32 *len)
{
    (void)img; (void)size; (void)index; (void)data; (void)len; abort();
}
int bw_data_exists(const char *file) { (void)file; return 0; }
const BwMapRegion *bw_map_regions(int *n) { *n = 1; return &region; }
u32 ZONEDATA_GetParentZoneId(u32 zone) { return zone; }

int main(void)
{
    u16 rows[BW_REGION_POINTS][27];
    const BwMapLabel *labels;
    assert(bw_region_labels("isles", &labels) == 4 && labels[0].pos.zone == 100);
    assert(ui_region_rows(101, NULL) == 1);
    assert(ui_region_rows(102, rows) == 3);
    assert(rows[0][0] == 103 && rows[0][10] == 8 && rows[0][11] == 0);
    assert(rows[0][12] == 1 && rows[0][13] == 17 && rows[0][14] == 18);
    assert(rows[1][0] == 102 && rows[2][0] == 100 && rows[2][11] == 1);
    assert(ui_region_rows(103, rows) == 3 && !rows[0][12]);
    assert(rows[1][0] == 100 && rows[2][0] == 101);
    int x = 14, y = 10, small = 0;
    assert(!strcmp(ui_region_near(&region, &x, &y, &small), "Chemin") && x == 10 && small);
    x = 15;
    assert(!ui_region_near(&region, &x, &y, &small));
    assert(!strcmp(ui_region_here(&region, 103, &x, &y, &small), "Route Town") && !small);
    assert(ui_region_landing(100, 103, &x, &y) && x == 17 && y == 18);
    region.towns[0][3] = 0;
    assert(!ui_region_landing(100, 103, &x, &y));
    assert(ui_region_rows(100, rows) == 3 && !rows[0][12]);
    assert(index_reads == 1);
    assert(bw_region_labels("missing", &labels) == 0);
    assert(ui_region_rows(101, NULL) == 1 && index_reads == 2);
    ++generation;
    assert(ui_region_rows(101, NULL) == 1 && index_reads == 3);
    region.points[3].zone = 199;
    assert(!ui_region_rows(100, NULL));
}
"""


class RegionMarkers(unittest.TestCase):
    def test_tracker_and_ds_rows(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "isles.rgba").write_bytes(bytes(256 * 168 * 4))
            (root / "isles.txt").write_text(
                "100 10 10 Chemin\n101 30 30 Cave\n102 30 30 Cave B1\n103 50 50 Route Town\n")
            subprocess.run(["cc", "-std=c99", "-Wall", "-Wextra", "-Werror",
                            "-I", EIDOS / "sdk", "-I", EIDOS / "engine/ui",
                            "-I", EIDOS / "engine/platform", "-x", "c", "-",
                            EIDOS / "sdk/region_assets.c", "-o", "rows"],
                           input=HARNESS, cwd=root, text=True, check=True)
            subprocess.run([root / "rows"], cwd=root, check=True)


if __name__ == "__main__":
    unittest.main()
