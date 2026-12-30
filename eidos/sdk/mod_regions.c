#include "mod_domains.h"
#include "mod_loader.h"
#include "bw_limits.h"
#include <stdlib.h>
#include <string.h>

#include "mod_state.h"
#include "region_assets.h"
#include "dex_data.h"

static BwRegionService *region_owner(void)
{
    for (u32 i = 0; i < BW_MOD_LOADER_MAX; ++i) {
        BwRegionService *m = bw_mod_regions_at(i);
        if (m && m->region_count) return m;
    }
    return NULL;
}

const BwMapRoamer *bw_map_roamers(int *count)
{
    BwRegionService *m = region_owner();
    *count = m ? m->roamer_count : 0;
    return m ? m->roamers : NULL;
}

const BwMapRegion *bw_map_regions(int *count)
{
    BwRegionService *m = region_owner();
    *count = m ? m->region_count : 0;
    return m ? m->regions : NULL;
}

/* Set by the mods as they load, so it also covers Continue, which runs before
 * a campaign publishes its maps. */
int bw_region_seasonless(int zone)
{
    for (u32 i = 0; i < BW_MOD_LOADER_MAX; ++i) {
        BwRegionService *m = bw_mod_regions_at(i);
        if (m && (unsigned)zone < 0x10000 && (m->seasonless[zone >> 3] >> (zone & 7)) & 1) return 1;
    }
    return 0;
}

/* The field zone owns the badge bank even while another page is open. */
static BwMapRegion *active_region(void)
{
    const BwModState *state = bw_mod_state_table();
    BwRegionService *m = region_owner();
    if (!m || !state || !state->zone) return NULL;
    int id = bw_region_index(m->regions, m->region_count, state->zone());
    return id < 0 ? NULL : &m->regions[id];
}
int bw_region_badges(int award)
{
    BwMapRegion *r = active_region();
    if (!r || r->badges == 0xffff) return -1;
    if ((unsigned)award < BW_REGION_BADGES) r->badges |= 1u << award;
    return r->badges;
}
const char *bw_current_region_key(void)
{
    BwMapRegion *r = active_region();
    return r ? r->key : NULL;
}
const char *bw_region_badge_key(void)
{
    BwMapRegion *r = active_region();
    return r && !r->native && r->badges != 0xffff ? r->key : NULL;
}
extern const char *ui_region_label(int) __attribute__((weak));
extern void ui_region_hint_tiles(u8 *, const char *) __attribute__((weak));
const char *bw_region_label(int fly)
{
    return ui_region_label && ui_region_hint_tiles ? ui_region_label(fly) : NULL;
}
void bw_region_hint_tiles(u8 *tiles, const char *label)
{
    if (ui_region_hint_tiles) ui_region_hint_tiles(tiles, label);
}
extern int ui_region_cycle(int, int, int) __attribute__((weak));
int bw_region_cycle(int zone, int direction, int fly)
{
    return ui_region_cycle && ui_region_cycle(zone, direction, fly);
}
extern int ui_region_landing(int, int, int *, int *) __attribute__((weak));
extern int ui_region_native_visit(int) __attribute__((weak));
int bw_region_native_visit(int zone)
{
    return ui_region_native_visit ? ui_region_native_visit(zone) : -1;
}
extern const u8 *ui_region_pixels(void) __attribute__((weak));
const u8 *bw_region_pixels(void)
{
    return ui_region_pixels ? ui_region_pixels() : NULL;
}

/* The same overlay handles the Town Map item and the party Fly command.
 * Keep the Lua picker as a fallback for mods without a regional map. */
extern int ui_region_rows(int, u16 (*)[27]) __attribute__((weak));
int bw_region_rows(int zone, u16 rows[][27])
{
    return ui_region_rows ? ui_region_rows(zone, rows) : 0;
}

extern int bw_lua_field_zone(void) __attribute__((weak));
int bw_region_landing(int zone, int *x, int *z)
{
    int origin = bw_lua_field_zone ? bw_lua_field_zone() : -1;
    return origin >= 0 && ui_region_landing && ui_region_landing(origin, zone, x, z);
}

#ifdef EIDOS_LUA
/* Probe with -1, queue the actual party slot when the menu closes. */
int bw_lua_custom_fly(int slot)
{
    if (slot < -1 || slot >= 6) return 0;
    int zone = bw_lua_field_zone();
    if (zone < 0) return 0;
    for (u32 i = 0; i < BW_MOD_LOADER_MAX; ++i) {
        BwRegionService *m = bw_mod_regions_at(i);
        if (!m || m->fly_zone_plus_one != zone + 1) continue;
        if (slot >= 0 && m->region_count && bw_region_rows(zone, NULL)) return 0;
        if (slot >= 0) m->fly_slot_plus_one = slot + 1;
        return 1;
    }
    return 0;
}

static int valid_region_key(const char *key)
{
    return *key && memchr(key, 0, 24) && strspn(key, "abcdefghijklmnopqrstuvwxyz0123456789_-") == strlen(key);
}

static int valid_regions(const BwMapRegion *maps, int count)
{
    for (int i = 0; i < count; ++i) {
        const BwMapRegion *r = &maps[i];
        if (r->zone_count > BW_REGION_ZONES || r->native > 1 || r->count > BW_REGION_TOWNS ||
            r->point_count > BW_REGION_MARKERS || r->key[23] || r->label[23] || !valid_region_key(r->key)) return 0;
        for (int j = 0; j < r->point_count; ++j) {
            const BwMapPoint *p = &r->points[j];
            if (p->style > 2 || p->destination > r->count ||
                (p->destination && r->towns[p->destination-1][0] != p->zone)) return 0;
        }
    }
    return 1;
}

int bw_service_regions(BwRegionService *m, int id, BwLuaRequest *r, char *bytes)
{
    switch (id) {
    case LUA_SEASONLESS: {
        u64 size = r->args[0];
        if (!bytes || size > LUA_TEXT_CAP || size % 2) return 0;
        for (u64 i = 0; i < size; i += 2) {
            u16 zone;
            memcpy(&zone, bytes + i, 2);
            m->seasonless[zone >> 3] |= 1u << (zone & 7);
        }
        r->result = 1;
        return 1;
    }
    case LUA_CUSTOM_FLY: {
        int zone = bw_lua_field_zone();
        if (zone < 0 || (u64)r->args[0] > 1) return 0;
        m->fly_zone_plus_one = r->args[0] ? zone + 1 : 0;
        m->fly_slot_plus_one = 0;
        r->result = 1;
        return 1;
    }
    case LUA_TAKE_FLY:
        r->result = m->fly_slot_plus_one && m->fly_zone_plus_one == bw_lua_field_zone() + 1
            ? m->fly_slot_plus_one : 0;
        m->fly_slot_plus_one = 0;
        return 1;
    case LUA_REGION_STATE: {
        if ((u64)r->args[0] >= (u64)m->region_count) return 0;
        BwMapRegion *region = &m->regions[r->args[0]];
        if (r->args[1] >= 0)
            for (int j = 0; j < region->count; ++j) region->towns[j][3] = (r->args[1] >> j) & 1;
        r->result = region->badges;
        return 1;
    }
    case LUA_MAP_ROAMERS: {
        u64 size = r->args[0];
        if (!bytes || size > sizeof m->roamers || size % sizeof(BwMapRoamer)) return 0;
        BwMapRoamer next[BW_MAP_ROAMERS];
        memcpy(next, bytes, size);
        int count = size / sizeof *next;
        for (int i = 0; i < count; ++i)
            if (!next[i].species || next[i].zone == 0xffff) return 0;
        memcpy(m->roamers, next, size);
        m->roamer_count = count;
        return 1;
    }
    case LUA_MAP_MARKERS: {
        const char *key = (const char *)r->args;
        if (!bytes || !valid_region_key(key)) return 0;
        const BwMapLabel *labels;
        int count = bw_region_labels(key, &labels);
        for (int i = 0; i < count; ++i)
            memcpy(bytes + i*sizeof(BwMarkerPosition), &labels[i].pos, sizeof(BwMarkerPosition));
        r->result = count * sizeof(BwMarkerPosition);
        return 1;
    }
    case LUA_MAP_REGIONS: {
        u64 size = r->args[0], catalogs = r->args[1];
        if (size > LUA_STORAGE_LIMIT || catalogs > LUA_TEXT_CAP || catalogs > size) return 0;
        size -= catalogs;
        if (size % sizeof(BwMapRegion) || size / sizeof(BwMapRegion) > BW_REGION_MAX) return 0;
        /* An empty snapshot detaches the old badge banks on save switch.
         * Commit a replacement only after both maps and catalogs validate. */
        BwMapRegion *next = NULL;
        int count = size / sizeof(BwMapRegion);
        if (count) {
            if (!bytes || !bw_lua_field_ready()) return 0;
            next = malloc(size);
            if (!next) return 0;
            memcpy(next, bytes, size);
        } else if (catalogs) return 0;
        if (!valid_regions(next, count) || !bw_dex_set_regions(catalogs ? bytes + size : NULL, catalogs)) {
            free(next);
            return 0;
        }
        free(m->regions);
        m->regions = next;
        m->region_count = count;
        if (!count) m->roamer_count = 0;
        r->result = 1;
        return 1;
    }
    case LUA_DEX_REGIONS:
        r->result = bw_lua_field_ready() && (u64)r->args[0] <= LUA_TEXT_CAP &&
                    bw_dex_set_regions(bytes, (u32)r->args[0]);
        return 1;
    default: return 0;
    }
}
#endif
