/* Where each species lives in a region, for the Pokedex's AREA map.
 *
 * The encounter tables in force decide: every zone's own table (a/1/2/6), the
 * members a campaign gives its extra rods, and <region>_wild.txt for what no
 * table says. A line of that file is a zone, the zone of its marker in the
 * region's map index, then any species a script rolls there. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "types.h"
#include "mod_table.h"
#include "port.h"
#include "region_wild.h"

#if defined(__GNUC__) || defined(__clang__)
#define RW_WEAK __attribute__((weak))
#else
#define RW_WEAK
#endif
extern u32 ZONEDATA_GetEncountId(u32 id) RW_WEAK;
extern u32 ZONEDATA_GetParentZoneId(u32 id) RW_WEAK;

enum {
    TABLE = 8 + 56 * 4,         /* one season: seven rates, then 56 slots */
    SEASONS = 4,
    KINDS = 7,
    FISHING = 5,                /* the first of the two fishing kinds */
    SPECIES = 2048,             /* a slot's low 11 bits, the form above them */
    RODS = 8,
    LAST_ITEM = 2047
};

typedef struct { u16 zone, place; } Alias;

static u8 g_live[SPECIES][BW_REGION_MARKERS / 8];
static Alias g_alias[BW_REGION_ZONES];
static int g_aliases;
static BwAreaShape g_shape[BW_REGION_MARKERS];

static int place_of(const BwMapLabel *labels, int count, u32 zone)
{
    for (int i = 0; i < count; ++i)
        if (labels[i].pos.zone == zone) return i;
    return -1;
}

/* A zone's marker: its own, the one the file gives it, or its parent's. */
int bw_region_marker(const BwMapLabel *labels, int count, u32 zone)
{
    int at = place_of(labels, count, zone);
    for (int i = 0; at < 0 && i < g_aliases; ++i)
        if (g_alias[i].zone == zone) at = place_of(labels, count, g_alias[i].place);
    if (at < 0 && ZONEDATA_GetParentZoneId)
        at = place_of(labels, count, ZONEDATA_GetParentZoneId(zone));
    return at;
}

static void lives(u32 species, int marker)
{
    if (species && species < SPECIES && marker >= 0)
        g_live[species][marker >> 3] |= (u8)(1u << (marker & 7));
}

static void read_table(BwArcFile *arc, u32 member, int first_kind, int marker)
{
    static const u8 slots[KINDS] = {12, 12, 12, 5, 5, 5, 5};
    u8 data[TABLE * SEASONS];
    if (marker < 0 || member >= arc->count) return;
    long size = bw_arc_read_member(arc, member, data, sizeof data);
    for (long season = 0; season + TABLE <= size; season += TABLE) {
        const u8 *rate = data + season, *slot = rate + 8;
        for (int kind = 0; kind < KINDS; ++kind) {
            for (int i = 0; i < slots[kind]; ++i, slot += 4)
                if (kind >= first_kind && rate[kind]) lives(bw_rd16(slot) & (SPECIES - 1), marker);
        }
    }
}

static void read_file(const char *key, const BwMapLabel *labels, int count, int species)
{
    char path[1024], file[48], line[512];
    if (snprintf(file, sizeof file, "%s_wild.txt", key) >= (int)sizeof file ||
        bw_data_path(path, sizeof path, file)) return;
    FILE *f = fopen(path, "rb");
    if (!f) return;
    while (fgets(line, sizeof line, f)) {
        char *at = line, *end;
        unsigned long zone = strtoul(at, &end, 10), place;
        if (end == at || zone >= 65535) continue;
        place = strtoul(at = end, &end, 10);
        if (end == at || place >= 65535) continue;
        if (!species) {
            if (g_aliases < BW_REGION_ZONES) g_alias[g_aliases++] = (Alias){(u16)zone, (u16)place};
            continue;
        }
        int marker = place_of(labels, count, (u32)place);
        for (;;) {
            unsigned long id = strtoul(at = end, &end, 10);
            if (end == at) break;
            if (id < SPECIES) lives((u32)id, marker);
        }
    }
    fclose(f);
}

/* The markers at one spot (a town, its harbour, its cave) share its shape. */
static void read_shapes(const char *key, const BwMapLabel *labels, int count)
{
    char path[1024], file[48], line[512];
    memset(g_shape, 0, sizeof g_shape);
    if (snprintf(file, sizeof file, "%s_area.txt", key) >= (int)sizeof file ||
        bw_data_path(path, sizeof path, file)) return;
    FILE *f = fopen(path, "rb");
    if (!f) return;
    while (fgets(line, sizeof line, f)) {
        BwAreaShape shape = {.kind = BW_AREA_TOWN};
        char *at = line, *end;
        unsigned long zone = strtoul(at, &end, 10);
        int marker = end == at ? -1 : place_of(labels, count, (u32)zone);
        if (marker < 0) continue;
        while (shape.points < BW_AREA_POINTS) {
            unsigned long x = strtoul(at = end, &end, 10), y;
            if (end == at) break;
            y = strtoul(at = end, &end, 10);
            if (end == at || x > 255 || y > 167) break;
            shape.at[shape.points][0] = (u8)x;
            shape.at[shape.points++][1] = (u8)y;
        }
        if (shape.points > 1) shape.kind = BW_AREA_ROAD;
        for (int i = 0; i < count; ++i)
            if (labels[i].pos.x == labels[marker].pos.x && labels[i].pos.y == labels[marker].pos.y)
                g_shape[i] = shape;
    }
    fclose(f);
}

const BwAreaShape *bw_region_shapes(void) { return g_shape; }

const u8 *bw_region_wild(const BwMapRegion *region, u32 species)
{
    static char loaded[24];
    static u32 generation;
    const BwMapLabel *labels;
    if (!region || species >= SPECIES) return NULL;
    int count = bw_region_labels(region->key, &labels);
    if (!count) return NULL;
    if (strcmp(loaded, region->key) || generation != bw_data_generation()) {
        u16 rods[RODS];
        int nrods = 0;
        BwArcFile arc;
        memset(g_live, 0, sizeof g_live);
        g_aliases = 0;
        memcpy(loaded, region->key, sizeof loaded);
        generation = bw_data_generation();
        read_file(region->key, labels, count, 0);
        read_file(region->key, labels, count, 1);
        read_shapes(region->key, labels, count);
        for (u32 item = 1; item <= LAST_ITEM && nrods < RODS; ++item)
            if (bw_fishing_is_rod(item)) rods[nrods++] = (u16)item;
        if (ZONEDATA_GetEncountId && bw_arc_open(&arc, "a/1/2/6") == 0) {
            for (int i = 0; i < region->zone_count; ++i) {
                u16 zone = region->zones[i];
                int marker = bw_region_marker(labels, count, zone);
                u32 table = ZONEDATA_GetEncountId(zone);
                if (table != 0xffff) read_table(&arc, table, 0, marker);
                for (int j = 0; j < nrods; ++j) {
                    int member = bw_fishing_member(rods[j], zone);
                    if (member >= 0) read_table(&arc, (u32)member, FISHING, marker);
                }
            }
            bw_arc_close(&arc);
        }
    }
    return g_live[species];
}
