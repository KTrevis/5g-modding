/*
 * patches: src/game/ov010/move_pokemon.c MOVE_POKEMON_StartSkillOnTarget
 * keeps declarations
 *
 * symbols:
 *   GAME_EVENT_GetWork 0x020124E8 thumb
 *   GAME_BEACON_SEARCH_SetCountValue 0x02165534 thumb ov010
 *   FLD_WIPE_3DOBJ_CreateMapChangeEvent 0x021C8268 thumb ov021
 *
 * Fly uses the zone's default spawn in Unova. A regional destination can
 * land at a Center instead. Leave the game's wipe event and camera intact.
 */
#include "arm9/zonedata_types.h"
struct GameEvent;
struct GameSystem;
struct FieldMap;
typedef struct { u16 slot, pad; u32 zone; } FlyTarget;
typedef struct {
    u32 pad[2];
    struct GameSystem *system;
    struct FieldMap *map, *copy;
} FlyContext;
typedef struct {
    struct GameSystem *system;
    const VecFx32 *target;
    u32 zone;
    Location start;
} FlyWork;
extern void GAME_BEACON_SEARCH_SetCountValue(int);
extern struct GameEvent *FLD_WIPE_3DOBJ_CreateMapChangeEvent(struct GameSystem *, struct FieldMap *, int);
extern void *GAME_EVENT_GetWork(struct GameEvent *);
extern int bw_region_landing(int zone, int *x, int *z);

struct GameEvent *MOVE_POKEMON_StartSkillOnTarget(const FlyTarget *target, const FlyContext *ctx, int unused)
{
    (void)unused;
    GAME_BEACON_SEARCH_SetCountValue(0x13);
    struct GameEvent *event = FLD_WIPE_3DOBJ_CreateMapChangeEvent(ctx->system, ctx->copy, target->zone);
    int x, z;
    if (event && bw_region_landing(target->zone, &x, &z)) {
        FlyWork *work = GAME_EVENT_GetWork(event);
        work->start.pos.vec.x = (u32)x << 16;
        work->start.pos.vec.z = (u32)z << 16;
        work->start.dir = 1;
    }
    return event;
}
