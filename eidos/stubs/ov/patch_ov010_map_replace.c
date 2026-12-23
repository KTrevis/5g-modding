/*
 * patches: src/game/ov010/map_replace.c MAP_REPLACE_FindFlyTargetIndex MAP_REPLACE_GetWarpFlagId MAP_REPLACE_ApplyWarpLocation
 * keeps declarations
 *
 * Native checkpoints are 1..17. Mods assign stable IDs with bit 15 set
 * in the same saved u16. Each ID selects an exported destination.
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
extern int bw_checkpoint_id(int zone);
extern int bw_checkpoint_read(int id, int *zone, int *town, int *x, int *z);

int MAP_REPLACE_FindFlyTargetIndex(int zone)
{
    int checkpoint = zone > 0 ? bw_checkpoint_id(zone) : 0;
    if (checkpoint) return checkpoint;
    for (int i = 0; i < 17; ++i)
        if (d_02170FEC[i].zone == zone && (d_02170FEC[i].flags & 1))
            return i + 1;
    return 0;
}

u16 MAP_REPLACE_GetWarpFlagId(int id)
{
    int exterior;
    if (bw_checkpoint_read(id, 0, &exterior, 0, 0)) return (u16)exterior;
    return d_02170FEC[MAP_REPLACE_WarpIdToIndex(id)].exterior;
}

void MAP_REPLACE_ApplyWarpLocation(int id, struct Location *location)
{
    int zone, x, z;
    if (bw_checkpoint_read(id, &zone, 0, &x, &z)) {
        MAP_REPLACE_SetDirectLocation(location, zone, 0, x, z);
        return;
    }
    const CenterEntry *entry = &d_02170FEC[MAP_REPLACE_WarpIdToIndex(id)];
    MAP_REPLACE_SetDirectLocation(location, entry->zone, 0, entry->x, entry->z);
}
