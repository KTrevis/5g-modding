/* Regional map resources and page selection, independent of the tracker. */
#include <string.h>
#include "ui.h"
#include "kit.h"
#include "port.h"
#include "regions.h"
#include "region_assets.h"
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
/* Cache the mod's picture and index until the VFS changes. */
static const BwMapLabel *markers;
static int marker_count;

const UiImage *ui_region_load(const BwMapRegion *region)
{
    static u8 pixels[MAP_W * MAP_H * 4];
    static UiImage image = { MAP_W, MAP_H, pixels };
    static u32 generation;
    static char loaded[24];
    static int valid;

    if (!region || region->native) return NULL;
    if (strcmp(loaded, region->key) || generation != bw_data_generation()) {
        generation = bw_data_generation();
        memcpy(loaded, region->key, sizeof loaded);
        valid = bw_region_load_asset(region->key, "rgba", pixels, sizeof pixels);
    }
    marker_count = valid ? bw_region_labels(region->key, &markers) : 0;
    if (!marker_count || marker_count != region->point_count) return NULL;
    for (int i = 0; i < marker_count; ++i)
        if (markers[i].pos.zone != region->points[i].zone) return NULL;
    return &image;
}

static int region_place(int zone)
{
    for (int i = 0; i < marker_count; ++i)
        if (markers[i].pos.zone == zone) return i;
    return -1;
}

static int current_place(int zone)
{
    int i = region_place(zone);
    if (i < 0 && zone >= 0 && ZONEDATA_GetParentZoneId)
        i = region_place((int)ZONEDATA_GetParentZoneId((u32)zone));
    return i;
}

static const char *map_label(const BwMapRegion *region, int i, int *x, int *y, int *small)
{
    if (i < 0 || i >= region->point_count) return NULL;
    *x = markers[i].pos.x;
    *y = markers[i].pos.y;
    *small = region->points[i].style == 1;
    return markers[i].name;
}

const char *ui_region_here(const BwMapRegion *region, int zone, int *x, int *y, int *small)
{
    return map_label(region, current_place(zone), x, y, small);
}

/* A page selection lasts only for this invocation of overlay 72. */
static int page = -1, pending_page = -1, origin_page = -1;

static int fly_page(const BwMapRegion *maps, int home, int target)
{
    return home == target || (maps[home].fly_mask & (1u << target));
}

const char *ui_region_label(int fly)
{
    int count;
    const BwMapRegion *maps = ui_region_registry(&count);
    if (count < 2 || page < 0 || page >= count) return NULL;
    if (!fly) return maps[page].label;
    if (origin_page < 0 || origin_page >= count) return NULL;
    for (int i = 0; i < count; ++i)
        if (i != origin_page && fly_page(maps, origin_page, i)) return maps[page].label;
    return NULL;
}

int ui_region_cycle(int zone, int direction, int fly)
{
    if (!direction) { page = pending_page = origin_page = -1; return 0; }
    int count;
    const BwMapRegion *maps = ui_region_registry(&count);
    int home = bw_region_index(maps, count, zone);
    if (home < 0 || count < 2) return 0;
    int start = page < 0 ? home : page;
    for (int i = 1; i < count; ++i) {
        int next = (start + direction*i + count) % count;
        if (fly && !fly_page(maps, home, next)) continue;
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
    int home = bw_region_index(maps, count, origin);
    if (home < 0) return 0;
    for (int i = 0; i < count; ++i) {
        if (maps[i].native || !fly_page(maps, home, i)) continue;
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

/* Overlay 72 consumes 27 halfwords per place. The regional table is separate
 * from the cartridge rows. Regions supplies both priority orders. */
int ui_region_rows(int zone, u16 rows[][27])
{
    int total;
    const BwMapRegion *maps = ui_region_registry(&total);
    int home = bw_region_index(maps, total, zone);
    int selected = rows && pending_page >= 0 ? pending_page : home;
    if (rows) {
        page = selected;
        origin_page = home;
        pending_page = -1;
    }
    if (selected < 0 || selected >= total || !ui_region_load(&maps[selected])) return 0;
    const BwMapRegion *region = &maps[selected];
    int current = selected == home ? current_place(zone) : -1;
    for (int i = 0; i < region->count; ++i)
        if (region_place(region->towns[i][0]) < 0) return 0;
    if (!rows) return 1;
    u16 order[BW_REGION_MARKERS], ranks[BW_REGION_MARKERS];
    int count = 0;
    for (int i = 0; i < marker_count; ++i) {
        const BwMapPoint *p = &region->points[i];
        ranks[i] = i == current ? p->focused_rank : p->rank;
        if (!ranks[i]) continue;
        int j = count++;
        while (j > 0 && ranks[order[j-1]] > ranks[i]) {
            order[j] = order[j-1];
            --j;
        }
        order[j] = i;
    }
    int descriptions = bw_data_exists("a/0/0/2/185.msg"), n = 0;
    for (int j = 0; j < count && n < BW_REGION_POINTS; ++j) {
        int i = order[j];
        const BwMapPoint *point = &region->points[i];
        int id = point->zone, x = markers[i].pos.x, y = markers[i].pos.y;
        /* The focused marker may occupy an existing pixel. */
        int k = 0;
        while (k < n && (rows[k][4] != x || rows[k][5] != y)) ++k;
        if (k < n) continue;
        u16 *row = rows[n++];
        memset(row, 0xff, 27 * sizeof(u16));
        row[0] = id; row[1] = 1;
        row[2] = row[4] = row[6] = row[8] = x;
        row[3] = row[5] = y;
        row[7] = y-3; row[9] = y+3;
        row[10] = point->size;
        row[11] = point->style;
        row[12] = row[13] = row[14] = 0;
        if (point->destination) {
            const u16 *town = region->towns[point->destination-1];
            row[12] = town[3] && i != current;
            row[13] = town[1]; row[14] = town[2];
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
const char *ui_region_near(const BwMapRegion *region, int *x, int *y, int *small)
{
    int best = 0, hit = -1;
    for (int i = 0; i < region->point_count; ++i) {
        int dx = markers[i].pos.x - *x, dy = markers[i].pos.y - *y;
        int d = dx*dx + dy*dy, radius = region->points[i].radius;
        if (d < radius*radius && (hit < 0 || d < best)) { best = d; hit = i; }
    }
    return map_label(region, hit, x, y, small);
}
