/*
 * patches: src/game/ov010/map_replace.c MAP_REPLACE_FindFlyTargetIndex MAP_REPLACE_GetWarpFlagId MAP_REPLACE_ApplyWarpLocation
 * keeps declarations
 *
 * Native checkpoints are 1..17. Store a mod Center's zone in the same
 * saved u16, tagged so it cannot collide with a native checkpoint.
 *
 * symbols:
 *   d_02170FEC 0x02170FEC data
 *   MAP_REPLACE_WarpIdToIndex 0x0215A064 thumb ov010
 *   MAP_REPLACE_SetDirectLocation 0x0215A048 thumb ov010
 */
typedef unsigned short u16;
struct Location;
typedef struct {
    u16 flag, flags, zone;
    unsigned char x, z;
    u16 exterior;
    unsigned char padding[10];
} CenterEntry;
extern const CenterEntry d_02170FEC[];
extern int MAP_REPLACE_WarpIdToIndex(int);
extern void MAP_REPLACE_SetDirectLocation(void *, int, int, unsigned, u16);
extern int bw_center_destination(int zone);

int MAP_REPLACE_FindFlyTargetIndex(int zone)
{
    if (zone > 0 && zone <= 32767 && bw_center_destination(zone))
        return 0x8000 | zone;
    for (int i = 0; i < 17; ++i)
        if (d_02170FEC[i].zone == zone && (d_02170FEC[i].flags & 1))
            return i + 1;
    return 0;
}

u16 MAP_REPLACE_GetWarpFlagId(int id)
{
    if (id == 0x8000 && bw_center_destination(-1))
        return (u16)bw_center_destination(-1);
    int exterior = (id & 0x8000) ? bw_center_destination(id & 0x7fff) : 0;
    if (exterior) return (u16)exterior;
    return d_02170FEC[MAP_REPLACE_WarpIdToIndex(id)].exterior;
}

void MAP_REPLACE_ApplyWarpLocation(int id, struct Location *location)
{
    if (id == 0x8000 && bw_center_destination(0) && bw_center_destination(-1)) {
        MAP_REPLACE_SetDirectLocation(location, bw_center_destination(0), 0,
                                      bw_center_destination(-2), bw_center_destination(-3));
        return;
    }
    if (id > 0x8000 && bw_center_destination(id & 0x7fff)) {
        MAP_REPLACE_SetDirectLocation(location, id & 0x7fff, 0, 7, 12);
        return;
    }
    const CenterEntry *entry = &d_02170FEC[MAP_REPLACE_WarpIdToIndex(id)];
    MAP_REPLACE_SetDirectLocation(location, entry->zone, 0, entry->x, entry->z);
}
