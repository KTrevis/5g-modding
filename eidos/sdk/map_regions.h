#pragma once
/* Little-endian wire record shared by Lua, the loader and the Town Map. */
#include "region_limits.h"
#define BW_MAP_ROAMERS 16
typedef struct { u16 zone, species; } BwMapRoamer;

typedef struct {
    u16 zone, rank, focused_rank;
    u8 destination, style, size, radius;
} BwMapPoint;

typedef struct {
    char key[24], label[24];
    u16 fly_mask, count; /* eligible pages by index, supplied by the campaign */
    u16 towns[BW_REGION_TOWNS][4]; /* zone, landing x/z, visited */
    u16 zone_count, badges; /* 0xffff delegates badges to the cartridge */
    u16 zones[BW_REGION_ZONES];
    u16 native; /* cartridge map, landing cells and portraits */
    u16 point_count;
    BwMapPoint points[BW_REGION_MARKERS]; /* map index order, destination is one-based or zero */
} BwMapRegion;
_Static_assert(BW_REGION_MAX <= 16, "Fly page mask capacity");
_Static_assert(sizeof(BwMapRegion) == 60 + 8*BW_REGION_TOWNS + 2*BW_REGION_ZONES + 10*BW_REGION_MARKERS, "map record layout");

static inline int bw_region_index(const BwMapRegion *maps, int count, int zone)
{
    for (int i = 0; i < count; ++i) {
        const BwMapRegion *r = maps+i;
        int lo = 0, hi = r->zone_count;
        while (lo < hi) {
            int mid = (lo + hi) / 2;
            if (r->zones[mid] < zone) lo = mid + 1;
            else hi = mid;
        }
        if (lo < r->zone_count && r->zones[lo] == zone) return i;
    }
    return -1;
}
