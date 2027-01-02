/* Exercise the native actor bridge without game assets. The game supplies
 * entity lookup, sight and the field pointer in a regular build. */
#include "actors.h"
#include "game.h"
#include "mod_context.h"
#include "mod_domains.h"
#include "overlay.h"
#include "mod_avatar.h"
#include "mod_state.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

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
static int compiled(u32 id) { return id == 10 || id == 21 || id == 93; }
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
void GAMESYSTEM_SetEvent(struct GameSystem *s, struct GameEvent *ev) { CHECK(s == gs); event = ev; }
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
    BwLuaRequest lookup = {.args={ACTOR_LOOKUP, 12}};
    BwLuaRequest acquire = {.args={ACTOR_NATIVE, 12}};
    CHECK(bw_lua_actor(0, &lookup) && lookup.result == ACTOR_BUSY);
    CHECK(bw_lua_actor(0, &acquire) && acquire.result == ACTOR_BUSY);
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

/* Two props of one map. A rebuilt field puts both back at their origin. */
struct FieldG3dMapper;
struct BuildModelMan;
struct Placement { u32 model; int x, y, z; u16 facing; };
struct BuildModelEntry { void *object; int saved; u16 index, visible; struct Placement *instance; };
static const struct Placement origins[2] = {{1, 6*65536, 0, 8*65536, 0}, {1, 6*65536, 0, 10*65536, 0}};
static struct Placement placed[2];
static struct BuildModelEntry prop_entries[2] = {{0, 0, 0, 1, &placed[0]}, {0, 0, 1, 1, &placed[1]}};
struct FieldG3dMapper *ov021_FIELDMAP_GetG3dMapper(struct FieldMap *map) { return (void *)map; }
struct BuildModelMan *ov021_FIELD_G3D_MAPPER_GetBuildModel(struct FieldG3dMapper *mapper) { return (void *)mapper; }
void ov021_FIELD_BUILDMODEL_GetEntryWorldPos(struct BuildModelEntry *entry, void *out)
{
    memcpy(out, &entry->instance->x, 3 * sizeof(int));
}
struct BuildModelEntry **ov021_FIELD_BUILDMODEL_CollectEntriesInRect(
    struct BuildModelMan *man, const int *rect, int kind, int *count)
{
    static struct BuildModelEntry *list[2];
    CHECK(man && !kind);
    *count = 0;
    for (int i = 0; i < 2; i++)
        if (placed[i].z >= rect[0] && placed[i].z <= rect[1] && placed[i].x >= rect[2] && placed[i].x <= rect[3])
            list[(*count)++] = &prop_entries[i];
    return list;
}
u32 GFL_HEAP_Free(void *list) { CHECK(list); return 0; }

static int move(int z, int to)
{
    BwLuaRequest r = {.args={ACTOR_MOVE_PROP, 6*256, z*256}, .position={6, 0, (s16)to}};
    CHECK(bw_lua_actor(0, &r));
    return (int)r.result;
}

/* A battle closes the field, then opens it again from the map files. */
static void rebuild(void)
{
    event = gs;
    gs->field = NULL;
    bw_mod_avatar_frame();
    memcpy(placed, origins, sizeof placed);
    gs->field = gs;
    map_ready = 0;
    bw_mod_avatar_frame();
    CHECK(!memcmp(placed, origins, sizeof placed));
    map_ready = 1;
    bw_mod_avatar_frame();
    event = NULL;
}

static void test_props(void)
{
    map_ready = 1;
    memcpy(placed, origins, sizeof placed);
    CHECK(move(8, 40) == ACTOR_OK && move(8, 40) == ACTOR_BLOCKED);
    bw_mod_avatar_frame();
    rebuild();
    CHECK(placed[0].z == 40*65536 && placed[1].z == 10*65536);
    /* The second prop takes the first one's origin. Each keeps its own place. */
    CHECK(move(10, 8) == ACTOR_OK);
    rebuild();
    CHECK(placed[0].z == 40*65536 && placed[1].z == 8*65536);
    /* Back at the origin, in two moves. */
    CHECK(move(8, 20) == ACTOR_OK && move(20, 10) == ACTOR_OK && move(40, 8) == ACTOR_OK);
    rebuild();
    CHECK(!memcmp(placed, origins, sizeof placed));
    /* Another zone, a warp and an unloaded mod start from the original map. */
    CHECK(move(8, 40) == ACTOR_OK);
    zone++;
    rebuild();
    zone--;
    rebuild();
    CHECK(!memcmp(placed, origins, sizeof placed));
    CHECK(move(8, 40) == ACTOR_OK);
    bw_lua_props_forget();
    rebuild();
    CHECK(!memcmp(placed, origins, sizeof placed));
    CHECK(move(8, 40) == ACTOR_OK);
    bw_lua_actors_clear(0);
    rebuild();
    CHECK(!memcmp(placed, origins, sizeof placed));
}

static void test_whiteout_return(void)
{
    /* Simulate the field returning without a battle.end notification. */
    CHECK(FS_LoadOverlay(0, 93));
    bw_mod_state_set_battle(&system_stub);
    bw_mod_state_set_battle_static(1);
    bw_mod_battle_context.active = 1;
    bw_mod_state_set_field_player(gs);
    map_ready = 1;
    bw_mod_state_frame();
    CHECK(!bw_lua_field_ready() && bw_mod_state_battle_static());

    CHECK(FS_UnloadOverlay(0, 93));
    CHECK(FS_LoadOverlay(0, 21));
    zone = 463;
    event = gs;
    bw_mod_state_frame();
    CHECK(!bw_lua_field_ready() && bw_mod_state_battle_static());
    event = NULL;
    map_ready = 0;
    bw_mod_state_frame();
    CHECK(!bw_lua_field_ready() && bw_mod_state_battle_static());

    map_ready = 1;
    bw_mod_state_frame();
    CHECK(bw_lua_field_ready() && bw_lua_field_zone() == 463);
    CHECK(!bw_mod_battle_context.active && !bw_mod_state_battle_static());

    const u16 destinations[] = {458, 464};
    for (unsigned i = 0; i < 2; ++i) {
        zone = destinations[i];
        event = gs;
        bw_mod_state_frame();
        CHECK(!bw_lua_field_ready());
        event = NULL;
        bw_mod_state_frame();
        CHECK(bw_lua_field_ready() && bw_lua_field_zone() == zone);
    }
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
    test_props();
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
    test_whiteout_return();
    return 0;
}
