/* Regional map resources and page selection, independent of the tracker. */
#include <stdio.h>
#include <string.h>
#include "ui.h"
#include "kit.h"
#include "port.h"
#include "regions.h"
#define MAP_W 256
#define MAP_H 168
#if defined(__GNUC__) || defined(__clang__)
#define TR_WEAK __attribute__((weak))
#else
#define TR_WEAK
#endif
extern u32 ZONEDATA_GetParentZoneId(u32 id) TR_WEAK;
extern const BwMapRegion *bw_map_regions(int *) TR_WEAK;
const BwMapRegion *ui_region_registry(int *count)
{
    *count = 0;
    return bw_map_regions ? bw_map_regions(count) : NULL;
}
int ui_region_available(void)
{
    int count;
    return ui_region_registry(&count) != NULL && count > 0;
}
/* Cache the mod's picture and index until the VFS changes. */
static struct { int zone, x, y; char name[64]; } markers[BW_REGION_MARKERS];
static int marker_count;

const UiImage *ui_region_load(const BwMapRegion *region)
{
    static u8 pixels[MAP_W * MAP_H * 4];
    static UiImage image = { MAP_W, MAP_H, pixels };
    static u32 generation;
    static char loaded[24];
    char path[1024], line[128], file[40];
    FILE *f;

    if (!region || region->native) return NULL;
    if (strcmp(loaded, region->key) || generation != bw_data_generation()) {
        generation = bw_data_generation();
        memcpy(loaded, region->key, sizeof loaded);
        marker_count = 0;
        snprintf(file, sizeof file, "%s.rgba", region->key);
        if (bw_data_path(path, sizeof path, file) || !(f = fopen(path, "rb"))) return NULL;
        size_t n = fread(pixels, 1, sizeof pixels, f);
        int exact = n == sizeof pixels && fgetc(f) == EOF;
        fclose(f);
        snprintf(file, sizeof file, "%s.txt", region->key);
        if (!exact || bw_data_path(path, sizeof path, file) || !(f = fopen(path, "rb"))) return NULL;
        while (fgets(line, sizeof line, f)) {
            if (marker_count == BW_REGION_MARKERS) {
                marker_count = 0;
                break;
            }
            int i = marker_count;
            if (sscanf(line, "%5d %3d %3d %63[^\r\n]", &markers[i].zone, &markers[i].x,
                       &markers[i].y, markers[i].name) == 4 && (unsigned)markers[i].zone < 65535 &&
                (unsigned)markers[i].x < MAP_W && (unsigned)markers[i].y < MAP_H) marker_count++;
        }
        fclose(f);
    }
    return marker_count ? &image : NULL;
}

static const char *region_place(int z, int *x, int *y)
{
    for (int i = 0; i < marker_count; ++i) {
        if (markers[i].zone == z) {
            if (x) *x = markers[i].x;
            if (y) *y = markers[i].y;
            return markers[i].name;
        }
    }
    return NULL;
}

const char *ui_region_here(int z, int *x, int *y)
{
    const char *name = region_place(z, x, y);
    if (!name && z >= 0 && ZONEDATA_GetParentZoneId)
        name = region_place((int)ZONEDATA_GetParentZoneId((u32)z), x, y);
    return name;
}

/* A page selection lasts only for this invocation of overlay 72. */
static int page = -1, pending_page = -1;
int ui_region_home(const BwMapRegion *maps, int count, int zone)
{
    return bw_region_index(maps, count, zone);
}

const char *ui_region_label(int fly)
{
    int count, available = 0;
    const BwMapRegion *maps = ui_region_registry(&count);
    if (count < 2 || page < 0 || page >= count) return NULL;
    if (!fly) return maps[page].label;
    if (!maps[page].travel) return NULL;
    for (int i = 0; i < count; ++i) available += maps[i].travel != 0;
    return available > 1 ? maps[page].label : NULL;
}

int ui_region_cycle(int zone, int direction, int fly)
{
    if (!direction) { page = pending_page = -1; return 0; }
    int count;
    const BwMapRegion *maps = ui_region_registry(&count);
    int home = ui_region_home(maps, count, zone);
    if (home < 0 || count < 2) return 0;
    int start = page < 0 ? home : page;
    for (int i = 1; i < count; ++i) {
        int next = (start + direction*i + count) % count;
        if (fly && (!maps[home].travel || !maps[next].travel)) continue;
        if (!maps[next].native && !ui_region_load(&maps[next])) continue;
        pending_page = next;
        return 1;
    }
    return 0;
}

int ui_region_native_visit(int zone)
{
    int count;
    const BwMapRegion *maps = ui_region_registry(&count);
    if (!count) return -1; /* Unmodified game. */
    int owner = bw_region_index(maps, count, zone);
    if (owner < 0 || !maps[owner].native) return 0;
    const BwMapRegion *region = &maps[owner];
    for (int j = 0; j < region->count; ++j)
        if (region->towns[j][0] == zone) return region->towns[j][3];
    return -1;
}

int ui_region_landing(int origin, int zone, int *x, int *z)
{
    int count;
    const BwMapRegion *maps = ui_region_registry(&count);
    int home = ui_region_home(maps, count, origin);
    if (home < 0) return 0;
    for (int i = 0; i < count; ++i) {
        if (maps[i].native) continue;
        if (i != home && (!maps[i].travel || !maps[home].travel)) continue;
        for (int j = 0; j < maps[i].count; ++j) {
            const u16 *row = maps[i].towns[j];
            if (row[0] != zone || !row[3]) continue;
            *x = row[1]; *z = row[2];
            return 1;
        }
    }
    return 0;
}

const UiImage *ui_region_map(void)
{
    int count;
    const BwMapRegion *maps = ui_region_registry(&count);
    return page >= 0 && page < count ? ui_region_load(&maps[page]) : NULL;
}

/* Overlay 72 consumes 27 halfwords per place. The regional table is separate from the 61 Unova rows.
 * Prioritize destinations, then the current zone, then unique landmarks. */
int ui_region_rows(int zone, u16 rows[][27])
{
    int x, y, n = 0;
    int total;
    const BwMapRegion *maps = ui_region_registry(&total);
    int home = ui_region_home(maps, total, zone);
    int selected = rows && pending_page >= 0 ? pending_page : home;
    if (rows) {
        page = selected;
        pending_page = -1;
    }
    if (selected < 0 || selected >= total || !ui_region_load(&maps[selected])) return 0;
    const u16 (*towns)[4] = maps[selected].towns;
    int count = maps[selected].count;
    if (selected != home) zone = -1;
    else if (!region_place(zone, &x, &y) && ZONEDATA_GetParentZoneId)
        zone = ZONEDATA_GetParentZoneId(zone);
    for (int i = 0; i < count; ++i)
        if (!region_place(towns[i][0], NULL, NULL)) return 0;
    if (!rows) return 1;
    /* Mods append descriptions at the zone IDs in the native Town Map
     * bank. The original 107 entries still belong to Unova. */
    int descriptions = bw_data_exists("a/0/0/2/185.msg");
    for (int i = 0; i <= count+marker_count && n < BW_REGION_POINTS; ++i) {
        int id = i < count ? towns[i][0] : i == count ? zone : markers[i-count-1].zone;
        const char *name = region_place(id, &x, &y);
        if (!name) continue;
        int seen = 0;
        for (int j = 0; j < n; ++j)
            if (rows[j][4] == x && rows[j][5] == y) seen = 1;
        if (seen) continue;
        u16 *row = rows[n++];
        memset(row, 0xff, 27 * sizeof(u16));
        row[0] = id; row[1] = 1;
        row[2] = row[4] = row[6] = row[8] = x;
        row[3] = row[5] = y;
        row[7] = y-3; row[9] = y+3;
        row[10] = i < count ? 8 : 4;
        row[11] = !strncmp(name, "Route ", 6) ? 1 : 2;
        row[12] = row[13] = row[14] = 0;
        if (i < count) {
            row[11] = 0;
            row[12] = towns[i][3] && id != zone;
            row[13] = towns[i][1]; row[14] = towns[i][2];
        }
        if (descriptions && id >= 107) row[17] = id;
        row[24] = 0; row[25] = x-8; row[26] = y-8;
    }
    return n;
}

const u8 *ui_region_pixels(void)
{
    const UiImage *image = ui_region_map();
    return image ? image->rgba : NULL;
}

/* The same map index serves the tracker, Town Map item and Fly. */
const char *ui_region_near(int *x, int *y)
{
    int best = 64, hit = -1;
    for (int i = 0; i < marker_count; ++i) {
        int dx = markers[i].x - *x, dy = markers[i].y - *y;
        int d = dx*dx + dy*dy;
        if (d < best) { best = d; hit = i; }
    }
    if (hit < 0) return NULL;
    *x = markers[hit].x;
    *y = markers[hit].y;
    return markers[hit].name;
}
