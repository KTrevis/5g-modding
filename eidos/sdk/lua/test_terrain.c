/* Exercise the native actor bridge without game assets. The game supplies
 * entity lookup, sight and the field pointer in a regular build. */
#include "actors.h"
#include "overlay.h"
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
extern u32 eidos_tile_move_attr(int, int, u32);

extern BOOL FS_LoadOverlay(u32 target, u32 id);
extern BOOL FS_UnloadOverlay(u32 target, u32 id);
static int compiled(u32 id) { return id == 10; }
static void noop(const BwOverlayDesc *desc) { (void)desc; }
static const BwOverlayProvider provider = {compiled, noop, noop};
static int paused;
int ov010_FLDMMDL_CheckPossibleAcmd(struct Mmdl *m) { CHECK(m); return 1; }
int ov010_FLDMMDL_CheckMoveBitAcmd(struct Mmdl *m) { CHECK(m); return 0; }
int ov010_FLDMMDL_CheckMoveBitMovePause(struct Mmdl *m) { CHECK(m); return paused; }
void FLDMMDL_OnMoveBitMovePause(struct Mmdl *m) { CHECK(m); paused = 1; }
void ov010_FLDMMDL_OffMoveBitMovePause(struct Mmdl *m) { CHECK(m); paused = 0; }
u32 FLDMMDL_GetObjCode(const struct Mmdl *m) { CHECK(m); return 42; }
u32 FLDMMDL_GetEventId(const struct Mmdl *m) { CHECK(m); return 5; }

static void *event;
static int map_ready;
struct GameEvent *GAMESYSTEM_GetEvent(const struct GameSystem *s) { CHECK(s == gs); return event; }
int ov021_FIELDMAP_IsReady(struct FieldMap *map) { CHECK(map); return map_ready; }
struct FieldMap *GAMESYSTEM_GetFieldMap(struct GameSystem *s) { return s->field; }
void *GAME_DATA_GetOccupyInfo(const struct GameData *data) { return (void *)data; }
struct PlayerWork *GAME_DATA_GetMyPlayerWork(struct GameData *data) { return (void *)data; }
u16 GAME_DATA_GetPlayerZoneId(const struct PlayerWork *player) { CHECK(player); return zone; }
struct Mmdl *FLDMMDL_SysSearchObjId(struct MmdlSys *sys, u32 id) {
    CHECK(bw_overlay_is_loaded(10));
    return id == 12 || id == 0xffu ? (void *)sys : NULL;
}
u32 FLDMMDL_GetObjId(const struct Mmdl *m) { CHECK(m); return 12; }
int FLDMMDL_CheckStatusBit(const struct Mmdl *m, u32 bit) { CHECK(m && bit); return 0; }
u32 ov010_FLDMMDL_SysCheckStatusBit(struct MmdlSys *sys, u32 bit) { CHECK(sys && bit); return 0; }
s16 ov010_FLDMMDL_GetGridNowX(struct Mmdl *m) { CHECK(m); return 9; }
s16 ov010_FLDMMDL_GetGridNowY(struct Mmdl *m) { CHECK(m); return 1; }
s16 ov010_FLDMMDL_GetGridNowZ(struct Mmdl *m) { CHECK(m); return 4; }
u32 ov010_FLDMMDL_MOVE_HitCheckMoveCurrent(struct Mmdl *m, s16 x, s16 y, int z, u16 dir)
{
    CHECK(m && y == 1 && x == 9 && z == 4 && dir == 2);
    return 1 | 4 | (eidos_tile_blocked(x, z) ? 2 : 0);
}
u16 ov010_FLDMMDL_GetZoneId(struct Mmdl *m) { CHECK(m); return 391; }
u16 ov010_FLDMMDL_GetDirDisp(struct Mmdl *m) { CHECK(m); return 1; }
struct FieldEncount *ov021_FIELDMAP_GetEncount(struct FieldMap *map) { return (void *)map; }
int ov021_EVENT_TRAINER_EYE_GetPlayerDistance(struct Mmdl *m, u16 dir, int range, struct FieldEncount *enc)
{
    CHECK(m && enc == gs->field && dir < 4);
    return dir == 1 && range >= 3 && !eidos_tile_blocked(9, 4) ? 3 : -1;
}

struct FieldCamera { int point[3]; };
static struct FieldCamera camera = {{5 * 65536 + 32768, 42, 4 * 65536 + 32768}};
static int moving;
extern void eidos_lua_camera_target(struct FieldCamera *cam, int *target);
struct FieldCamera *ov021_FIELDMAP_GetCamera(struct FieldMap *map) { CHECK(map); return &camera; }
u32 ov021_FIELD_CAMERA_GetMode(struct FieldCamera *cam) { CHECK(cam == &camera); return 0; }
int ov021_FIELD_CAMERA_IsMoving(struct FieldCamera *cam) { CHECK(cam == &camera); return moving; }
const int *ov021_FIELD_CAMERA_GetTraceTarget(struct FieldCamera *cam) { return cam->point; }
void ov021_FIELD_CAMERA_GetTargetRaw(struct FieldCamera *cam, int *out)
{
    for (int i = 0; i < 3; i++) out[i] = cam->point[i];
}

static void test_camera(void)
{
    BwLuaRequest pan = {.args={ACTOR_CAMERA, 1, 2}, .position={9, 0, 6}};
    BwLuaRequest read = {.args={ACTOR_CAMERA}};
    BwLuaRequest release = {.args={ACTOR_CAMERA, 2}};
    moving = 1;
    CHECK(bw_lua_actor(0, &pan) && pan.result == ACTOR_BUSY);
    moving = 0;
    CHECK(bw_lua_actor(0, &pan) && pan.result == ACTOR_OK);
    CHECK(bw_lua_actor(1, &pan) && pan.result == ACTOR_BUSY);
    CHECK(bw_lua_actor(1, &release) && release.result == ACTOR_BUSY);
    eidos_lua_camera_target(&camera, camera.point);
    CHECK(bw_lua_actor(0, &read) && read.result == ACTOR_OK && read.args[1] && read.args[2] == 1);
    CHECK(read.position[0] == 7 && read.position[2] == 5 && camera.point[1] == 42);
    CHECK((u16)read.position[1] == ((camera.point[0] >> 8 & 0xff) << 8 | (camera.point[2] >> 8 & 0xff)));
    eidos_lua_camera_target(&camera, camera.point);
    CHECK(camera.point[0] == 9 * 65536 + 32768 && camera.point[2] == 6 * 65536 + 32768);
    CHECK(bw_lua_actor(0, &release) && release.result == ACTOR_OK);
    pan.args[2] = 0;
    CHECK(bw_lua_actor(1, &pan) && pan.result == ACTOR_OK);
    bw_lua_actors_clear(1);
    int target[3] = {1,2,3};
    eidos_lua_camera_target(&camera, target);
    CHECK(target[0] == 1 && target[2] == 3);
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

/* Zone callbacks populate the map while the door animation still runs. A
 * script or a battle in the same zone keeps the field busy. */
static void test_arrival(void)
{
    BwLuaRequest list = {.args={ACTOR_NEXT}};
    bw_mod_state_frame();
    event = gs;
    map_ready = 1;
    bw_mod_state_frame();
    CHECK(bw_lua_actor(0, &list) && list.result == ACTOR_BUSY);
    CHECK(barrier(0, 9, 1) == ACTOR_BUSY);
    zone++;
    map_ready = 0;
    CHECK(barrier(0, 9, 1) == ACTOR_BUSY);
    map_ready = 1;
    bw_mod_state_frame();
    CHECK(barrier(0, 9, 1) == ACTOR_OK && barrier(0, 9, 0) == ACTOR_OK);
    CHECK(sight(12, 3, 1) == ACTOR_BUSY);
    event = NULL;
    bw_mod_state_frame();
    event = gs;
    CHECK(barrier(0, 9, 1) == ACTOR_BUSY);
    event = NULL;
    zone--;
    bw_mod_state_frame();
}

/* The Wi-Fi Club unloads field code while the save still owns a pool. */
static void test_field_unload(void)
{
    BwLuaRequest lease = {.args={ACTOR_NATIVE, 12}};
    CHECK(bw_lua_actor(0, &lease) && lease.result == ACTOR_OK && paused);
    BwLuaRequest read = {.args={ACTOR_READ, lease.args[1]}};
    event = gs;
    CHECK(FS_UnloadOverlay(0, 10));
    CHECK(bw_lua_actor(0, &read) && read.result == ACTOR_STALE);
    CHECK(paused);
    CHECK(FS_LoadOverlay(0, 10));
    event = NULL;
    paused = 0;
    CHECK(bw_lua_actor(0, &read) && read.result == ACTOR_STALE);
    lease = (BwLuaRequest){.args={ACTOR_NATIVE, 12}};
    CHECK(bw_lua_actor(0, &lease) && lease.result == ACTOR_OK);
    bw_lua_actors_clear(0);
    CHECK(!paused);
}

int main(void)
{
    bw_overlay_set_provider(&provider);
    CHECK(FS_LoadOverlay(0, 10));
    bw_dsref__GameSystemGlobal = &gs;
    bw_mod_state_set_game_data(gs);
    CHECK(barrier(0, 9, 1) == ACTOR_BUSY);
    gs->field = gs;
    test_camera();
    test_arrival();
    test_field_unload();
    BwLuaRequest facing = {.args={ACTOR_FACING}};
    CHECK(bw_lua_actor(0, &facing) && facing.result == ACTOR_OK && facing.args[1] == 1);
    CHECK(sight(12, 3, 4) == ACTOR_OK);
    CHECK(sight(12, 2, 4) == ACTOR_BLOCKED);
    CHECK(sight(12, 3, 0) == ACTOR_BLOCKED);
    CHECK(sight(13, 3, 1) == ACTOR_STALE);
    CHECK(barrier(0, 9, 1) == ACTOR_OK && barrier(1, 9, 1) == ACTOR_OK);
    CHECK(sight(12, 3, 1) == ACTOR_BLOCKED);
    CHECK(barrier(1, 9, 0) == ACTOR_OK && eidos_tile_blocked(9, 4));
    BwLuaRequest probe = {.args={ACTOR_COLLISION, 2}, .position={9, 0, 4}};
    CHECK(bw_lua_actor(0, &probe) && probe.result == ACTOR_OK && probe.args[1] == 6);
    probe.position[0] = 16;
    probe.args[1] = 2;
    CHECK(bw_lua_actor(0, &probe) && probe.result == ACTOR_BUSY);
    CHECK(!eidos_tile_blocked(9, 5));
    CHECK(barrier(1, 9, 2) == ACTOR_OK && eidos_tile_move_attr(9, 4, 0x30004) == 0x30004);
    CHECK(barrier(0, 9, 0) == ACTOR_OK && !eidos_tile_blocked(9, 4));
    CHECK(eidos_tile_move_attr(9, 4, 0x30004) == 0x20004);
    CHECK(eidos_tile_move_attr(9, 4, 0xffffffffu) == 0xffffffffu);
    CHECK(eidos_tile_move_attr(9, 4, 0x100ff) == 0x100ff);
    CHECK(eidos_tile_move_attr(9, 5, 0x10004) == 0x10004);
    CHECK(barrier(1, 9, 1) == ACTOR_OK && eidos_tile_blocked(9, 4));
    CHECK(barrier(1, 9, 0) == ACTOR_OK && eidos_tile_move_attr(9, 4, 0x10004) == 0x10004);
    CHECK(barrier(0, 9, 1) == ACTOR_OK);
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
