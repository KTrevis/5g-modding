/* Exercise the native actor bridge without game assets. The game supplies
 * entity lookup, sight and the field pointer in a regular build. */
#include "actors.h"
#include "mod_avatar.h"
#include "mod_state.h"
#include <stdio.h>
#include <stdlib.h>

#define CHECK(x) do { if (!(x)) { fprintf(stderr, "line %d: %s\n", __LINE__, #x); exit(1); } } while (0)

struct GameSystem { u8 pad[0x20]; void *field; };
struct GameEvent;
struct FieldMap;
struct FieldEncount;
struct GameData;
struct PlayerWork;
struct Mmdl;
struct MmdlSys;
static u16 zone = 391;
static struct GameSystem system_stub;
static struct GameSystem *gs = &system_stub;
extern void *bw_dsref__GameSystemGlobal;
extern int eidos_tile_blocked(int, int);

struct GameEvent *GAMESYSTEM_GetEvent(const struct GameSystem *s) { CHECK(s == gs); return NULL; }
struct FieldMap *GAMESYSTEM_GetFieldMap(struct GameSystem *s) { return s->field; }
void *GAME_DATA_GetOccupyInfo(const struct GameData *data) { return (void *)data; }
struct PlayerWork *GAME_DATA_GetMyPlayerWork(struct GameData *data) { return (void *)data; }
u16 GAME_DATA_GetPlayerZoneId(const struct PlayerWork *player) { CHECK(player); return zone; }
struct Mmdl *FLDMMDL_SysSearchObjId(struct MmdlSys *sys, u32 id) { return id == 12 ? (void *)sys : NULL; }
u32 FLDMMDL_GetObjId(const struct Mmdl *m) { CHECK(m); return 12; }
int FLDMMDL_CheckStatusBit(const struct Mmdl *m, u32 bit) { CHECK(m && bit); return 0; }
u32 ov010_FLDMMDL_SysCheckStatusBit(struct MmdlSys *sys, u32 bit) { CHECK(sys && bit); return 0; }
s16 ov010_FLDMMDL_GetGridNowX(struct Mmdl *m) { CHECK(m); return 9; }
u16 ov010_FLDMMDL_GetZoneId(struct Mmdl *m) { CHECK(m); return 391; }
u16 ov010_FLDMMDL_GetDirDisp(struct Mmdl *m) { CHECK(m); return 1; }
struct FieldEncount *ov021_FIELDMAP_GetEncount(struct FieldMap *map) { return (void *)map; }
int ov021_EVENT_TRAINER_EYE_GetPlayerDistance(struct Mmdl *m, u16 dir, int range, struct FieldEncount *enc)
{
    CHECK(m && enc == gs->field && dir < 4);
    return dir == 1 && range >= 3 && !eidos_tile_blocked(9, 4) ? 3 : -1;
}

static int barrier(u32 owner, s16 x, int closed)
{
    BwLuaRequest r = {.args={ACTOR_BARRIER, closed}, .position={x, 0, 4}};
    CHECK(bw_lua_actor(owner, &r));
    return (int)r.result;
}

static int sight(int object, int range, int dir)
{
    BwLuaRequest r = {.args={ACTOR_SIGHT, object, range, dir}};
    CHECK(bw_lua_actor(0, &r));
    if (r.result == ACTOR_OK) CHECK(r.args[1] == 3);
    return (int)r.result;
}

int main(void)
{
    bw_dsref__GameSystemGlobal = &gs;
    bw_mod_state_set_game_data(gs);
    CHECK(barrier(0, 9, 1) == ACTOR_BUSY);
    gs->field = gs;
    CHECK(sight(12, 3, 4) == ACTOR_OK);
    CHECK(sight(12, 2, 4) == ACTOR_BLOCKED);
    CHECK(sight(12, 3, 0) == ACTOR_BLOCKED);
    CHECK(sight(13, 3, 1) == ACTOR_STALE);
    CHECK(barrier(0, 9, 1) == ACTOR_OK && barrier(1, 9, 1) == ACTOR_OK);
    CHECK(sight(12, 3, 1) == ACTOR_BLOCKED);
    CHECK(barrier(1, 9, 0) == ACTOR_OK && eidos_tile_blocked(9, 4));
    CHECK(!eidos_tile_blocked(9, 5));
    zone++;
    CHECK(!eidos_tile_blocked(9, 4) && sight(12, 3, 1) == ACTOR_STALE);
    zone--;
    CHECK(eidos_tile_blocked(9, 4));
    for (int i = 0; i < 256; i++) CHECK(barrier(0, (s16)i, 1) == ACTOR_OK);
    CHECK(barrier(1, 9, 1) == ACTOR_FULL);
    bw_lua_actors_clear(0);
    CHECK(!eidos_tile_blocked(9, 4) && barrier(1, 9, 1) == ACTOR_OK);
    bw_mod_avatar_reset();
    CHECK(!eidos_tile_blocked(9, 4));
    return 0;
}
