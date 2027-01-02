/* Included by mod_avatar.c. Keep game pointers on the game side of the
 * wasm bridge. A lease belongs to one loader slot and one field lifetime. */
#include "actors.h"
extern void *bw_mod_state_quiet_field(void);
extern void *bw_mod_state_arriving_field(void);
extern void *bw_mod_state_ready_field(void);
extern void *bw_mod_state_game_data(void);
extern u32 ov010_FLDMMDL_SysCheckStatusBit(struct MmdlSys *, u32) BW_PORT_WEAK;
extern s16 ov010_FLDMMDL_GetGridNowX(struct Mmdl *) BW_PORT_WEAK;
extern s16 ov010_FLDMMDL_GetGridNowY(struct Mmdl *) BW_PORT_WEAK;
extern s16 ov010_FLDMMDL_GetGridNowZ(struct Mmdl *) BW_PORT_WEAK;
extern u16 ov010_FLDMMDL_GetZoneId(struct Mmdl *) BW_PORT_WEAK;
extern u16 ov010_FLDMMDL_GetDirDisp(struct Mmdl *) BW_PORT_WEAK;
extern u16 ov010_FLDMMDL_GetAcmdCode(struct Mmdl *) BW_PORT_WEAK;
extern int ov010_FLDMMDL_CheckMoveBitAcmd(struct Mmdl *) BW_PORT_WEAK;
extern int ov010_FLDMMDL_CheckMoveBitMovePause(struct Mmdl *) BW_PORT_WEAK;
extern int ov010_FLDMMDL_CheckPossibleAcmd(struct Mmdl *) BW_PORT_WEAK;
extern void ov010_FLDMMDL_OffMoveBitMovePause(struct Mmdl *) BW_PORT_WEAK;
extern void ov010_FLDMMDL_SetStatusBitFellowHit(struct Mmdl *, int) BW_PORT_WEAK;
extern void ov010_FLDMMDL_InitGridPosition(struct Mmdl *, u32, u32, u32, u16) BW_PORT_WEAK;
extern int ov010_FLDMMDL_EndAcmd(struct Mmdl *) BW_PORT_WEAK;
extern u32 ov010_FLDMMDL_MOVE_HitCheckMoveCurrent(struct Mmdl *, s16, s16, int, u16) BW_PORT_WEAK;

extern void ov010_FLDMMDL_SetDrawStatus(struct Mmdl *, u16) BW_PORT_WEAK;
extern void ov010_FLDMMDL_SetDrawOffsetOutside(struct Mmdl *, const struct BwPortVecFx32 *) BW_PORT_WEAK;
extern void ov010_FLDMMDL_SetMoveBit(struct Mmdl *, u32) BW_PORT_WEAK;

typedef struct {
    struct Mmdl *record;
    u32 owner, token, avatar, object, sprite, event;
    u16 zone, command, live_zone;
    u32 next_zone; /* One plus the permitted destination, zero for zone-local actors. */
    int moving, scene, linger, decoration;
    s16 home_x, home_z; /* Where the mod placed it. */
    s16 target_x, target_z;
    struct BuildModelNode *door;
    s16 door_x, door_z;
    int leaving_door;
} LuaActor;

enum { ACTOR_CAP = 32, FIELD_PAUSED = 0x20, RAIL_MOVEMENT = 0x2000 };
static LuaActor actors[ACTOR_CAP];
static u32 next_token;

struct GameSystem;
struct FieldMap;
struct FieldEncount;
extern struct FieldMap *GAMESYSTEM_GetFieldMap(struct GameSystem *) BW_PORT_WEAK;
extern struct FieldEncount *ov021_FIELDMAP_GetEncount(struct FieldMap *) BW_PORT_WEAK;
extern int ov021_EVENT_TRAINER_EYE_GetPlayerDistance(struct Mmdl *, u16, int, struct FieldEncount *) BW_PORT_WEAK;

struct FieldCamera;
extern struct FieldCamera *ov021_FIELDMAP_GetCamera(struct FieldMap *) BW_PORT_WEAK;
extern u32 ov021_FIELD_CAMERA_GetMode(struct FieldCamera *) BW_PORT_WEAK;
extern int ov021_FIELD_CAMERA_IsMoving(struct FieldCamera *) BW_PORT_WEAK;
extern const int *ov021_FIELD_CAMERA_GetTraceTarget(struct FieldCamera *) BW_PORT_WEAK;
extern void ov021_FIELD_CAMERA_GetTargetRaw(struct FieldCamera *, int *) BW_PORT_WEAK;

/* Offset the target for rendering only. Never change the native trace pointer.
 * Keep an opaque identity for matching, never dereference a cached camera. */
static struct {
    struct FieldCamera *camera;
    u32 owner;
    u16 zone, frames, elapsed;
    int x, z, from_x, from_z;
} focus;

static int camera_lerp(int start, int end)
{
    if (focus.elapsed >= focus.frames) return end;
    return (int)(start + ((s64)end - start) * focus.elapsed / focus.frames);
}

void eidos_lua_camera_target(struct FieldCamera *camera, int *target)
{
    if (!focus.camera || focus.camera != camera || focus.zone != current_zone()) return;
    if (focus.elapsed < focus.frames) ++focus.elapsed;
    target[0] = camera_lerp(focus.from_x, focus.x);
    target[2] = camera_lerp(focus.from_z, focus.z);
}

static int camera_request(u32 owner, struct GameSystem *gs, BwLuaRequest *r)
{
    if (r->args[1] == 2) {
        if (focus.camera && focus.owner != owner) return ACTOR_BUSY;
        focus.camera = NULL;
        return ACTOR_OK;
    }
    if (!gs || !GAMESYSTEM_GetFieldMap || !ov021_FIELDMAP_GetCamera ||
        !ov021_FIELD_CAMERA_GetTargetRaw) return ACTOR_BUSY;
    struct FieldMap *map = GAMESYSTEM_GetFieldMap(gs);
    struct FieldCamera *camera = map ? ov021_FIELDMAP_GetCamera(map) : NULL;
    if (!camera) return ACTOR_BUSY;
    if (focus.camera != camera || focus.zone != current_zone()) focus.camera = NULL;
    int pos[3];
    ov021_FIELD_CAMERA_GetTargetRaw(camera, pos);
    if (!r->args[1]) {
        r->position[0] = (s16)(pos[0] >> 16);
        r->position[2] = (s16)(pos[2] >> 16);
        /* The unused height carries both fractions, in 1/256 tile. */
        r->position[1] = (s16)((pos[0] >> 8 & 0xff) << 8 | (pos[2] >> 8 & 0xff));
        r->args[1] = focus.camera && focus.owner == owner;
        r->args[2] = focus.camera ? focus.frames - focus.elapsed : 0;
        return ACTOR_OK;
    }
    if (r->args[1] != 1 || r->position[0] < 0 || r->position[2] < 0 ||
        (u64)r->args[2] > 65535 || (focus.camera && focus.owner != owner) ||
        !ov021_FIELD_CAMERA_GetMode || ov021_FIELD_CAMERA_GetMode(camera) != 0 ||
        !ov021_FIELD_CAMERA_GetTraceTarget || !ov021_FIELD_CAMERA_GetTraceTarget(camera) ||
        !ov021_FIELD_CAMERA_IsMoving || ov021_FIELD_CAMERA_IsMoving(camera)) return ACTOR_BUSY;
    focus.camera = camera;
    focus.owner = owner;
    focus.zone = current_zone();
    focus.frames = (u16)r->args[2];
    focus.elapsed = 0;
    focus.from_x = pos[0];
    focus.from_z = pos[2];
    focus.x = r->position[0] * 65536 + 32768;
    focus.z = r->position[2] * 65536 + 32768;
    return ACTOR_OK;
}

/* Overlay the hit test without editing the map archive. A solid request
 * always wins over a different mod's request to open the same cell. */
enum { TILE_DEFAULT, TILE_SOLID, TILE_OPEN };
typedef struct { u32 owner; u16 zone; s16 x, z; u8 mode; } LuaBarrier;
static LuaBarrier barriers[256];
static unsigned barrier_count;

static int set_barrier(u32 owner, u16 zone, s16 x, s16 z, int mode)
{
    for (unsigned i = 0; i < barrier_count; i++) {
        LuaBarrier *p = &barriers[i];
        if (p->owner == owner && p->zone == zone && p->x == x && p->z == z) {
            if (mode == TILE_DEFAULT) *p = barriers[--barrier_count];
            else p->mode = (u8)mode;
            return ACTOR_OK;
        }
    }
    if (mode == TILE_DEFAULT) return ACTOR_OK;
    if (barrier_count == sizeof barriers / sizeof barriers[0]) return ACTOR_FULL;
    barriers[barrier_count++] = (LuaBarrier){owner, zone, x, z, (u8)mode};
    return ACTOR_OK;
}

/* Called from FLDMMDL_MOVE_HitCheckMove. Avoid entering Lua during collision
 * probes and keep the no-barrier path independent of the current field. */
static int tile_mode(int x, int z)
{
    int mode = TILE_DEFAULT;
    for (unsigned i = 0; i < barrier_count; i++) {
        const LuaBarrier *p = &barriers[i];
        if (p->x != x || p->z != z || p->zone != current_zone()) continue;
        if (p->mode == TILE_SOLID) return TILE_SOLID;
        mode = p->mode;
    }
    return mode;
}

int eidos_tile_blocked(int x, int z)
{
    return tile_mode(x, z) == TILE_SOLID;
}

/* Clear only MAP_ATTR_FLAG_BLOCKED on an existing surface. Missing ground,
 * height discontinuities, directional rules and actor collisions still apply. */
u32 eidos_tile_move_attr(int x, int z, u32 attr)
{
    if ((attr & 0x10000u) && attr != 0xffffffffu && (u16)attr != 0xff &&
        tile_mode(x, z) == TILE_OPEN) return attr & ~0x10000u;
    return attr;
}

static int same_record(LuaActor *a)
{
    struct MmdlSys *sys = pool();
    return sys && FLDMMDL_SysSearchObjId(sys, a->object) == a->record &&
           ov010_FLDMMDL_GetZoneId(a->record) == a->zone &&
           FLDMMDL_GetObjCode(a->record) == a->sprite &&
           FLDMMDL_GetEventId(a->record) == a->event;
}

static int owns_command(LuaActor *a)
{
    return a->moving && ov010_FLDMMDL_CheckMoveBitAcmd(a->record) &&
           ov010_FLDMMDL_GetAcmdCode(a->record) == a->command;
}

/* Use the ground entrance's per-instance animation, not the shared model
 * animation (other houses may use the same door). */
struct FieldG3dMapper;
struct BuildModelMan;
extern struct FieldG3dMapper *ov021_FIELDMAP_GetG3dMapper(struct FieldMap *) BW_PORT_WEAK;
extern struct BuildModelMan *ov021_FIELD_G3D_MAPPER_GetBuildModel(struct FieldG3dMapper *) BW_PORT_WEAK;
/* Live placements, as in ov021/field_buildmodel.c. Never retain one across
 * frames: streaming a new chunk invalidates its instance. */
struct BuildModelEntry {
    void *object;
    int savedWord;
    u16 index, visible;
    struct LuaPlacement { u32 model; int x, y, z; u16 facing; } *instance;
};
extern void ov021_FIELD_BUILDMODEL_GetEntryWorldPos(struct BuildModelEntry *, void *) BW_PORT_WEAK;
extern struct BuildModelEntry **ov021_FIELD_BUILDMODEL_CollectEntriesInRect(
    struct BuildModelMan *, const int *, int, int *) BW_PORT_WEAK;
extern struct BuildModelNode *ov021_FIELD_BUILDMODEL_CreateNodeFromEntry(
    struct BuildModelMan *, struct BuildModelEntry *) BW_PORT_WEAK;
extern u32 GFL_HEAP_Free(void *) BW_PORT_WEAK;
extern void ov021_FIELD_BUILDMODEL_DeleteNode(struct BuildModelNode *) BW_PORT_WEAK;
extern void ov021_FIELD_BUILDMODEL_PlayNodeSlot(struct BuildModelNode *, int, int) BW_PORT_WEAK;
extern int ov021_FIELD_BUILDMODEL_GetNodeCurrentKindTableEntry(struct BuildModelNode *, u16 *) BW_PORT_WEAK;
extern void GFL_USE_PlaySeDefaultVolume(u32) BW_PORT_WEAK;
extern void ov010_FLDMMDL_SetStatusBitVanish(struct Mmdl *, int) BW_PORT_WEAK;

/* The props a mod moved in the current zone. A battle or a full-screen menu
 * rebuilds the field from the map files, which puts each prop back at its
 * origin. The zone callback does not run again, so move them here. */
enum { PROP_CAP = 128, PROP_TRIES = 60 };
typedef struct {
    u32 owner;
    u16 zone, tries; /* Frames left to find the prop in the rebuilt field. */
    int from[3], x, z;
} LuaProp;
static LuaProp props[PROP_CAP];
static unsigned prop_count;
static struct BuildModelMan *prop_field;

static struct BuildModelMan *build_models(struct GameSystem *gs)
{
    if (!gs || !GAMESYSTEM_GetFieldMap || !ov021_FIELDMAP_GetG3dMapper ||
        !ov021_FIELD_G3D_MAPPER_GetBuildModel || !ov021_FIELD_BUILDMODEL_CollectEntriesInRect ||
        !ov021_FIELD_BUILDMODEL_GetEntryWorldPos || !GFL_HEAP_Free) return NULL;
    struct FieldMap *map = GAMESYSTEM_GetFieldMap(gs);
    struct FieldG3dMapper *mapper = map ? ov021_FIELDMAP_GetG3dMapper(map) : NULL;
    return mapper ? ov021_FIELD_G3D_MAPPER_GetBuildModel(mapper) : NULL;
}

/* Stacked props can share a pivot. Match the map's local elevation, when
 * given, within half a 1/256-tile step and reject ambiguous requests. */
static int find_prop(struct BuildModelMan *man, int x, int z, const int *y, struct BuildModelEntry **found)
{
    /* Allow half a 1/256-tile step for rounding the original map position. */
    int rect[4] = {z-128, z+128, x-128, x+128};
    int count = 0;
    struct BuildModelEntry **entries = ov021_FIELD_BUILDMODEL_CollectEntriesInRect(man, rect, 0, &count);
    if (!entries) return ACTOR_BUSY;
    struct BuildModelEntry *entry = NULL;
    for (int i = 0; i < count; ++i) {
        struct LuaPlacement *p = entries[i]->instance;
        if (y && (!p || p->y < *y - 128 || p->y > *y + 128)) continue;
        if (entry) {
            entry = NULL;
            break;
        }
        entry = entries[i];
    }
    GFL_HEAP_Free(entries);
    if (!entry || !entry->visible || !entry->instance) return ACTOR_BLOCKED;
    *found = entry;
    return ACTOR_OK;
}

/* Returns the world position the prop had. */
static void place_prop(struct BuildModelEntry *entry, int x, int z, int pos[3])
{
    ov021_FIELD_BUILDMODEL_GetEntryWorldPos(entry, pos);
    entry->instance->x += x - pos[0];
    entry->instance->z += z - pos[2];
}

static void remember_prop(u32 owner, const int from[3], int x, int z)
{
    LuaProp *p = props, *end = props + prop_count;
    while (p < end && (p->zone != current_zone() || p->x != from[0] || p->z != from[2] ||
                       p->from[1] != from[1])) p++;
    if (p == end) {
        if (prop_count == PROP_CAP) return;
        prop_count++;
        *p = (LuaProp){.zone=current_zone(), .from={from[0], from[1], from[2]}};
    }
    p->owner = owner;
    p->x = x;
    p->z = z;
    if (x == p->from[0] && z == p->from[2]) *p = props[--prop_count];
}

static void props_frame(void);

static int move_prop(u32 owner, struct GameSystem *gs, BwLuaRequest *r)
{
    struct BuildModelMan *man = build_models(gs);
    if (!man) return ACTOR_BUSY;
    props_frame();
    if ((u32)r->args[1] > 32767*256 || (u32)r->args[2] > 32767*256 ||
        r->position[0] < 0 || r->position[2] < 0) return ACTOR_BLOCKED;
    int height = (u32)r->args[3] >> 16;
    int y = (height - 32768) * 256;
    struct BuildModelEntry *entry;
    int status = find_prop(man, r->args[1]*256, r->args[2]*256, height ? &y : NULL, &entry);
    if (status != ACTOR_OK) return status;
    int pos[3];
    int x = r->position[0]*65536 + (r->args[3] & 255)*256;
    int z = r->position[2]*65536 + ((r->args[3] >> 8) & 255)*256;
    place_prop(entry, x, z, pos);
    remember_prop(owner, (int[]){pos[0], entry->instance->y, pos[2]}, x, z);
    return ACTOR_OK;
}

/* A warp the mod asks for runs the zone callback again, on the original map. */
void bw_lua_props_forget(void)
{
    prop_count = 0;
}

static void props_frame(void)
{
    struct BuildModelEntry *found[PROP_CAP] = {0};
    struct BuildModelMan *man = build_models(bw_mod_state_ready_field());
    int rebuilt = man != prop_field;
    prop_field = man;
    for (unsigned i = prop_count; i-- > 0;) {
        LuaProp *p = &props[i];
        if (p->zone != current_zone()) {
            *p = props[--prop_count];
            found[i] = found[prop_count];
            continue;
        }
        if (rebuilt) p->tries = PROP_TRIES;
        if (!man || !p->tries) continue;
        p->tries--;
        if (find_prop(man, p->from[0], p->from[2], &p->from[1], &found[i]) == ACTOR_OK) p->tries = 0;
    }
    /* Find them all first: a prop can stand at the origin of another. */
    for (unsigned i = 0; i < prop_count; i++) {
        int pos[3];
        if (found[i]) place_prop(found[i], props[i].x, props[i].z, pos);
    }
}

static void play_actor_door(LuaActor *a, int slot)
{
    ov021_FIELD_BUILDMODEL_PlayNodeSlot(a->door, slot, 0);
    u16 sound;
    if (GFL_USE_PlaySeDefaultVolume && ov021_FIELD_BUILDMODEL_GetNodeCurrentKindTableEntry &&
        ov021_FIELD_BUILDMODEL_GetNodeCurrentKindTableEntry(a->door, &sound))
        GFL_USE_PlaySeDefaultVolume(sound);
}

static int open_actor_door(LuaActor *a, struct GameSystem *gs)
{
    if (!a->avatar || a->door || !ov010_FLDMMDL_SetStatusBitVanish || !GAMESYSTEM_GetFieldMap ||
        !ov021_FIELDMAP_GetG3dMapper || !ov021_FIELD_G3D_MAPPER_GetBuildModel ||
        !ov021_FIELD_BUILDMODEL_CollectEntriesInRect || !GFL_HEAP_Free ||
        !ov021_FIELD_BUILDMODEL_CreateNodeFromEntry ||
        !ov021_FIELD_BUILDMODEL_DeleteNode || !ov021_FIELD_BUILDMODEL_PlayNodeSlot)
        return ACTOR_BUSY;
    struct FieldMap *map = GAMESYSTEM_GetFieldMap(gs);
    struct FieldG3dMapper *mapper = map ? ov021_FIELDMAP_GetG3dMapper(map) : NULL;
    struct BuildModelMan *man = mapper ? ov021_FIELD_G3D_MAPPER_GetBuildModel(mapper) : NULL;
    if (!man) return ACTOR_BUSY;
    if (ov010_FLDMMDL_GetDirDisp(a->record) != 0) return ACTOR_BLOCKED;
    a->door_x = ov010_FLDMMDL_GetGridNowX(a->record);
    a->door_z = ov010_FLDMMDL_GetGridNowZ(a->record) - 1;
    if (a->door_x < 0 || a->door_z < 0) return ACTOR_BLOCKED;
    /* Match FIELD_BUILDMODEL_MakeSearchRect: the animation origin can
     * sit well inside the building. Reject empty and ambiguous results. */
    if (a->door_x > 32765 || a->door_z > 32764) return ACTOR_BLOCKED;
    int x = a->door_x * 65536 + 32768, z = a->door_z * 65536 + 32768;
    int rect[4] = {z - 0x30000, z + 0x30000, x - 0x20000, x + 0x20000};
    int count = 0;
    struct BuildModelEntry **entries = ov021_FIELD_BUILDMODEL_CollectEntriesInRect(man, rect, 1, &count);
    if (!entries) return ACTOR_BUSY;
    if (count == 1) a->door = ov021_FIELD_BUILDMODEL_CreateNodeFromEntry(man, entries[0]);
    GFL_HEAP_Free(entries);
    if (!a->door) return ACTOR_BLOCKED;
    play_actor_door(a, 0);
    return ACTOR_OK;
}

static void release_actor(LuaActor *a)
{
    struct Mmdl *m = a->record;
    if (same_record(a)) {
        if (a->door) ov021_FIELD_BUILDMODEL_DeleteNode(a->door);
        if (a->avatar) bw_mod_avatar_delete(a->avatar);
        else {
            /* Never clear an animation installed by a field script. */
            if (owns_command(a) && !ov010_FLDMMDL_EndAcmd(m))
                ov010_FLDMMDL_InitGridPosition(m, ov010_FLDMMDL_GetGridNowX(m),
                    ov010_FLDMMDL_GetGridNowY(m), ov010_FLDMMDL_GetGridNowZ(m),
                    ov010_FLDMMDL_GetDirDisp(m));
            if (!ov010_FLDMMDL_SysCheckStatusBit(pool(), FIELD_PAUSED))
                ov010_FLDMMDL_OffMoveBitMovePause(m);
        }
    } else if (a->avatar && avatar_of(a->avatar)) {
        forget(avatar_of(a->avatar));
    }
    *a = (LuaActor){0};
}

static void clear_guests(u32 owner);

void bw_lua_actors_clear(u32 owner)
{
    if (owner == ~0u || focus.owner == owner) focus.camera = NULL;
    for (unsigned i = barrier_count; i-- > 0;)
        if (owner == ~0u || barriers[i].owner == owner)
            barriers[i] = barriers[--barrier_count];
    for (unsigned i = prop_count; i-- > 0;)
        if (owner == ~0u || props[i].owner == owner) props[i] = props[--prop_count];
    for (LuaActor *a = actors; a < actors + ACTOR_CAP; a++)
        if (a->record && (owner == ~0u || a->owner == owner)) release_actor(a);
    clear_guests(owner);
}

/* Guests: the placed actors of the zones in view, the counterpart of
 * sdk/zone_people.c for the characters a mod adds. The mod names the ones
 * near the player (ACTOR_GUEST). A guest has no lease, so nobody can talk to
 * it or move it. Entering its zone turns it into the actor again, and an
 * actor whose zone the player leaves on foot becomes one. */
enum {
    GUEST_CAP = 24, GUEST_ROOM = 24, GUEST_STALE = 60, GUEST_FADE = 30,
    GUEST_LEAVES = 0x10000, SPAWN_NEXT_ZONE = 0x1ffff, SPAWN_LINGER = 0x20000, SPAWN_ROAMS = 0x40000
};
typedef struct {
    u32 avatar, owner, sprite, seen;
    u16 zone;
    s16 x, z;
} LuaGuest;
static LuaGuest guests[GUEST_CAP];
static u32 guest_clock, guest_open;
static void *guest_field;

extern int eidos_ui_enabled(void) BW_PORT_WEAK;
extern int eidos_scene_tile_shown(int x, int z, int height) BW_PORT_WEAK;
extern void *GAME_DATA_GetMapMatrix(const void *) BW_PORT_WEAK;
extern int ov010_MAP_MATRIX_GetZoneIdByPos(const void *, int, int) BW_PORT_WEAK;
extern int ov010_MAP_MATRIX_IsInRangeByPos(const void *, int, int) BW_PORT_WEAK;
extern void ov010_FLDMMDL_GetPos(const struct Mmdl *, int *) BW_PORT_WEAK;

static int blocked(struct Mmdl *m, s16 x, s16 z, u16 dir);

static int guests_on(void)
{
    return eidos_ui_enabled && eidos_ui_enabled() && eidos_scene_tile_shown &&
           GAME_DATA_GetMapMatrix && ov010_MAP_MATRIX_GetZoneIdByPos &&
           ov010_MAP_MATRIX_IsInRangeByPos && ov010_FLDMMDL_GetPos;
}

static struct Mmdl *guest_record(LuaGuest *g)
{
    BwModAvatar *avatar = g->avatar ? avatar_of(g->avatar) : NULL;
    return avatar ? avatar_record(avatar) : NULL;
}

static void drop_guest(LuaGuest *g)
{
    if (g->avatar) bw_mod_avatar_delete(g->avatar);
    *g = (LuaGuest){0};
}

static int guest_shown(LuaGuest *g)
{
    struct Mmdl *m = guest_record(g);
    int pos[3];
    if (!m || !guests_on()) return 0;
    ov010_FLDMMDL_GetPos(m, pos);
    return eidos_scene_tile_shown(ov010_FLDMMDL_GetGridNowX(m), ov010_FLDMMDL_GetGridNowZ(m), pos[1]);
}

static LuaGuest *find_guest(u32 owner, u16 zone, u32 sprite, s16 x, s16 z)
{
    for (LuaGuest *g = guests; g < guests + GUEST_CAP; g++)
        if (g->avatar && g->owner == owner && g->zone == zone && g->sprite == sprite &&
            g->x == x && g->z == z) return g;
    return NULL;
}

static LuaGuest *free_guest(void)
{
    for (LuaGuest *g = guests; g < guests + GUEST_CAP; g++) if (!g->avatar) return g;
    return NULL;
}

/* The zone's own actors come first. */
static int evict_guest(void)
{
    LuaGuest *found = NULL;
    for (LuaGuest *g = guests; g < guests + GUEST_CAP; g++) {
        if (!g->avatar) continue;
        found = g;
        if (!guest_shown(g)) break;
    }
    if (found) drop_guest(found);
    return found != NULL;
}

/* The actor stays where it is, in the middle of a step too. */
static int keep_as_guest(LuaActor *a)
{
    LuaGuest *g;
    if (!a->avatar || !a->linger || a->door || a->live_zone != a->zone || !guests_on() ||
        !same_record(a) || !(g = free_guest())) return 0;
    *g = (LuaGuest){a->avatar, a->owner, a->sprite, guest_clock, a->zone, a->home_x, a->home_z};
    *a = (LuaActor){0};
    return 1;
}

static void clear_guests(u32 owner)
{
    for (LuaGuest *g = guests; g < guests + GUEST_CAP; g++)
        if (g->avatar && (owner == ~0u || g->owner == owner)) drop_guest(g);
}

static int add_guest(u32 owner, BwLuaRequest *r, int fading)
{
    u32 sprite = (u32)r->args[1], zone = (u32)r->args[3] & 0xffff;
    s16 x = r->position[0], z = r->position[2];
    LuaGuest *g = find_guest(owner, (u16)zone, sprite, x, z);
    if (r->args[3] & GUEST_LEAVES) {
        if (g) drop_guest(g);
        return ACTOR_OK;
    }
    if (g) {
        g->seen = guest_clock;
        return ACTOR_OK;
    }
    struct Mmdl *player = FLDMMDL_SysSearchObjId(pool(), BW_MOD_AVATAR_OBJ_ID_PLAYER);
    const void *matrix = guests_on() ? GAME_DATA_GetMapMatrix(g_game_data) : NULL;
    int cx = x * 65536 + 32768, cz = z * 65536 + 32768, pos[3];
    if (!player || !matrix || zone == current_zone() || x < 0 || z < 0 ||
        ov010_MAP_MATRIX_IsInRangeByPos(matrix, cx, cz) != 1 ||
        ov010_MAP_MATRIX_GetZoneIdByPos(matrix, cx, cz) != (int)zone) return ACTOR_STALE;
    ov010_FLDMMDL_GetPos(player, pos);
    if (!fading && eidos_scene_tile_shown(x, z, pos[1])) return ACTOR_BUSY; /* Never pop in. */
    if (!(g = free_guest()) || pool_free(pool()) <= GUEST_ROOM) return ACTOR_FULL;
    u32 handle = create_in_zone(sprite, x, z, (u8)r->args[2], (u16)zone);
    if (!handle) return ACTOR_FULL;
    BwModAvatar *avatar = avatar_of(handle);
    struct Mmdl *m = avatar_record(avatar);
    if (!m) { forget(avatar); return ACTOR_STALE; }
    avatar->scripted = 1;
    ov010_FLDMMDL_InitGridPosition(m, x, ov010_FLDMMDL_GetGridNowY(m), z, (u16)r->args[2]);
    ov010_FLDMMDL_SetStatusBitFellowHit(m, 1);
    /* Also refused while that part of the map is not loaded. */
    if (blocked(m, x, z, (u16)r->args[2])) {
        bw_mod_avatar_delete(handle);
        return ACTOR_BLOCKED;
    }
    *g = (LuaGuest){handle, owner, sprite, guest_clock, (u16)zone, x, z};
    return ACTOR_OK;
}

static void guests_frame(void)
{
    struct GameSystem *gs = bw_mod_state_quiet_field();
    if (!gs) return; /* A battle or an event: the mod cannot name them. */
    void *field = GAMESYSTEM_GetFieldMap ? GAMESYSTEM_GetFieldMap(gs) : NULL;
    ++guest_clock;
    if (field != guest_field) { guest_field = field; guest_open = guest_clock; }
    for (LuaGuest *g = guests; g < guests + GUEST_CAP; g++) {
        if (!g->avatar) continue;
        if (!guest_record(g)) drop_guest(g);
        else if (!guests_on() || (guest_clock - g->seen > GUEST_STALE &&
                 (g->zone == current_zone() || !guest_shown(g)))) drop_guest(g);
    }
}

static int native_object(struct Mmdl *m)
{
    u32 id = FLDMMDL_GetObjId(m);
    return id < BW_MOD_AVATAR_OBJ_ID_BASE && id != BW_MOD_AVATAR_OBJ_ID_PLAYER &&
           ov010_FLDMMDL_GetZoneId(m) == current_zone() &&
           !FLDMMDL_CheckStatusBit(m, RAIL_MOVEMENT);
}

static int blocked(struct Mmdl *m, s16 x, s16 z, u16 dir)
{
    if (x < 0 || z < 0) return 1;
    for (LuaActor *a = actors; a < actors + ACTOR_CAP; a++)
        if (a->record != m && a->moving && a->target_x == x && a->target_z == z)
            return 1;
    /* Bit 0 is the AI's roaming radius. Keep terrain, height, object and
     * map boundary checks when the mod explicitly directs a character. */
    return (ov010_FLDMMDL_MOVE_HitCheckMoveCurrent(m, x, ov010_FLDMMDL_GetGridNowY(m),
                                                   z, dir) & ~1u) != 0;
}

static int actor_sight(struct GameSystem *gs, struct Mmdl *m, BwLuaRequest *r)
{
    if (!gs || !GAMESYSTEM_GetFieldMap || !ov021_FIELDMAP_GetEncount ||
        !ov021_EVENT_TRAINER_EYE_GetPlayerDistance) return ACTOR_BUSY;
    struct FieldMap *map = GAMESYSTEM_GetFieldMap(gs);
    u16 facing = r->args[3] == 4 ? ov010_FLDMMDL_GetDirDisp(m) : (u16)r->args[3];
    int range = (int)r->args[2];
    if (!map || facing > 3 || range < 1 || range > 255) return ACTOR_BUSY;
    struct FieldEncount *encount = ov021_FIELDMAP_GetEncount(map);
    int distance = ov021_EVENT_TRAINER_EYE_GetPlayerDistance(m, facing, range, encount);
    if (distance < 1) return ACTOR_BLOCKED;
    r->args[1] = distance;
    return ACTOR_OK;
}

/* demo/new_game.c, only in builds with the new-game flyover. */
extern void *eidos_flyover_field(void) __attribute__((weak));

/* What a zone callback may do before the entrance fade and door animation
 * end: populate and dress the map. Movement, native actors, sight and the
 * camera wait until the player has control. */
static int arrival_op(int op)
{
    return op == ACTOR_DECORATION || op == ACTOR_SPAWN || op == ACTOR_NEXT || op == ACTOR_READ || op == ACTOR_FACE ||
           op == ACTOR_DESPAWN || op == ACTOR_BARRIER || op == ACTOR_MOVE_PROP ||
           op == ACTOR_GUEST;
}

static int actor_request(u32 owner, BwLuaRequest *r)
{
    int op = (int)r->args[0];
    u32 key = (u32)r->args[1];
    u16 dir = (u16)r->args[2];
    s16 x = r->position[0], z = r->position[2];
    LuaActor *a = NULL;
    struct Mmdl *m = NULL;
    struct MmdlSys *sys = pool();
    void *gs = sys ? bw_mod_state_quiet_field() : NULL;
    if (sys && !gs && eidos_flyover_field) gs = eidos_flyover_field();
    if (sys && !gs && arrival_op(op)) gs = bw_mod_state_arriving_field();
    int ready = gs != NULL;
    int quiet = ready && !ov010_FLDMMDL_SysCheckStatusBit(sys, FIELD_PAUSED);
    int scene = op == ACTOR_SCENE;
    if (scene) op = ACTOR_NATIVE;
    int decoration = op == ACTOR_DECORATION;
    if (decoration && (!ov010_FLDMMDL_SetDrawOffsetOutside || !ov010_FLDMMDL_SetMoveBit))
        return ACTOR_BLOCKED;
    int create = decoration || op == ACTOR_NATIVE || op == ACTOR_SPAWN;
    /* Map entry can keep movement paused after the field event ends.
     * Removing an idle native object needs no movement lease or resume. */
    if (op == ACTOR_MOVE_PROP) return move_prop(owner, gs, r);
    if (op == ACTOR_CAMERA) return camera_request(owner, gs, r);
    if (op == ACTOR_GUEST)
        return ready ? add_guest(owner, r, !bw_mod_state_quiet_field() ||
                                 guest_clock - guest_open <= GUEST_FADE) : ACTOR_BUSY;
    if (op == ACTOR_FACING) {
        if (!ready || !ov010_FLDMMDL_GetDirDisp) return ACTOR_BUSY;
        m = FLDMMDL_SysSearchObjId(sys, BW_MOD_AVATAR_OBJ_ID_PLAYER);
        if (!m || FLDMMDL_CheckStatusBit(m, RAIL_MOVEMENT)) return ACTOR_STALE;
        r->args[1] = ov010_FLDMMDL_GetDirDisp(m);
        return r->args[1] < 4 ? ACTOR_OK : ACTOR_BUSY;
    }
    if (op == ACTOR_PLAYER_IDLE) {
        if (!ready) return ACTOR_BUSY;
        m = FLDMMDL_SysSearchObjId(sys, BW_MOD_AVATAR_OBJ_ID_PLAYER);
        return m && ov010_FLDMMDL_CheckPossibleAcmd(m) ? ACTOR_OK : ACTOR_MOVING;
    }
    if (op == ACTOR_DESPAWN_NATIVE) {
        if (!ready || !FLDMMDL_DeleteMmdl) return ACTOR_BUSY;
        m = FLDMMDL_SysSearchObjId(sys, key);
        if (!m || !native_object(m)) return ACTOR_STALE;
        for (LuaActor *p = actors; p < actors + ACTOR_CAP; p++)
            if (p->record == m) return ACTOR_BUSY;
        if (!ov010_FLDMMDL_CheckPossibleAcmd(m) || ov010_FLDMMDL_CheckMoveBitAcmd(m))
            return ACTOR_BUSY;
        FLDMMDL_DeleteMmdl(m);
        return ACTOR_OK;
    }
    if (op == ACTOR_COLLISION) {
        /* Sample only the loaded neighborhood, with the player's current
         * height. Movement limits for wandering actors do not apply. */
        if (!ready || key > 3 || x < 0 || z < 0 ||
            !ov010_FLDMMDL_MOVE_HitCheckMoveCurrent || !ov010_FLDMMDL_GetGridNowY ||
            !ov010_FLDMMDL_GetGridNowZ) return ACTOR_BUSY;
        m = FLDMMDL_SysSearchObjId(sys, BW_MOD_AVATAR_OBJ_ID_PLAYER);
        if (!m || FLDMMDL_CheckStatusBit(m, RAIL_MOVEMENT)) return ACTOR_STALE;
        int dx = x - ov010_FLDMMDL_GetGridNowX(m), dz = z - ov010_FLDMMDL_GetGridNowZ(m);
        if (dx < -6 || dx > 6 || dz < -6 || dz > 6) return ACTOR_BUSY;
        r->args[1] = ov010_FLDMMDL_MOVE_HitCheckMoveCurrent(m, x,
            ov010_FLDMMDL_GetGridNowY(m), z, (u16)key) & ~1u;
        return ACTOR_OK;
    }
    if (op == ACTOR_BARRIER) {
        if (!ready || x < 0 || z < 0 || key > TILE_OPEN) return ACTOR_BUSY;
        return set_barrier(owner, current_zone(), x, z, (int)key);
    }
    if (op == ACTOR_SIGHT) {
        if (!ready) return ACTOR_BUSY;
        m = FLDMMDL_SysSearchObjId(sys, key);
        if (!m || !native_object(m)) return ACTOR_STALE;
        return actor_sight(gs, m, r);
    }
    if (op == ACTOR_LOOKUP) {
        if (!ready) return ACTOR_BUSY;
        m = FLDMMDL_SysSearchObjId(sys, key);
        if (!m || !native_object(m)) return ACTOR_STALE;
    } else if (op == ACTOR_NEXT) {
        /* Zone entry also probes empty maps. A pause on autonomous
         * movement does not prevent reading the field's actor list. */
        if (!ready) return ACTOR_BUSY;
        while (FLDMMDL_SysSearchUseMmdl(sys, &m, &key) == 1 && !native_object(m)) m = NULL;
        if (!m) return ACTOR_STALE;
        r->args[1] = key;
    } else if (create) {
        /* A warp can leave autonomous movement paused on a playable field.
         * ACMD runs ahead of that pause. Never resume the whole pool. */
        if (!ready || (op == ACTOR_NATIVE && !quiet && !scene)) return ACTOR_BUSY;
        for (LuaActor *p = actors; p < actors + ACTOR_CAP; p++) {
            if (!p->record && !a) a = p;
            if (op == ACTOR_NATIVE && p->record && p->object == key) return ACTOR_BUSY;
        }
        if (!a) return ACTOR_FULL;
        if (op == ACTOR_NATIVE) {
            m = FLDMMDL_SysSearchObjId(sys, key);
            if (!m || !native_object(m)) return ACTOR_STALE;
            if (!ov010_FLDMMDL_CheckPossibleAcmd(m) || ov010_FLDMMDL_CheckMoveBitAcmd(m) ||
                (quiet && ov010_FLDMMDL_CheckMoveBitMovePause(m))) return ACTOR_BUSY;
            a->scene = scene;
            FLDMMDL_OnMoveBitMovePause(m);
        } else {
            u32 handle = 0;
            LuaGuest *guest = decoration ? NULL : find_guest(owner, current_zone(), key, x, z);
            if (guest) {
                m = guest_record(guest);
                int walks = m && ov010_FLDMMDL_CheckMoveBitAcmd(m);
                if (m && ((r->args[3] & SPAWN_ROAMS) || (!walks &&
                          ov010_FLDMMDL_GetGridNowX(m) == x && ov010_FLDMMDL_GetGridNowZ(m) == z))) {
                    handle = guest->avatar;
                    *guest = (LuaGuest){0};
                    if (walks) {
                        /* Wait for the step it was taking. */
                        a->moving = 1;
                        a->command = ov010_FLDMMDL_GetAcmdCode(m);
                        a->target_x = ov010_FLDMMDL_GetGridNowX(m);
                        a->target_z = ov010_FLDMMDL_GetGridNowZ(m);
                    } else if (!(r->args[3] & SPAWN_ROAMS)) FLDMMDL_SetDirAll(m, dir);
                } else drop_guest(guest);
            }
            if (!handle) {
                while (!(handle = bw_mod_avatar_create(key, x, z, dir)))
                    if (!evict_guest()) return ACTOR_FULL;
                BwModAvatar *avatar = avatar_of(handle);
                m = avatar_record(avatar);
                if (!m) { forget(avatar); return ACTOR_STALE; }
                avatar->scripted = 1;
                ov010_FLDMMDL_InitGridPosition(m, x, ov010_FLDMMDL_GetGridNowY(m), z, dir);
                ov010_FLDMMDL_SetStatusBitFellowHit(m, !decoration);
                if (decoration) {
                    a->decoration = 1;
                } else if (blocked(m, x, z, dir)) {
                    bw_mod_avatar_delete(handle);
                    return ACTOR_BLOCKED;
                }
            }
            a->avatar = handle;
            a->linger = (r->args[3] & SPAWN_LINGER) != 0;
            a->home_x = x;
            a->home_z = z;
        }
        a->owner = owner;
        a->record = m;
        a->zone = a->live_zone = ov010_FLDMMDL_GetZoneId(m);
        a->next_zone = a->avatar ? (u32)r->args[3] & SPAWN_NEXT_ZONE : 0;
        a->object = FLDMMDL_GetObjId(m);
        a->sprite = FLDMMDL_GetObjCode(m);
        a->event = FLDMMDL_GetEventId(m);
        if (!++next_token) ++next_token;
        r->args[1] = a->token = next_token;
    } else {
        for (LuaActor *p = actors; p < actors + ACTOR_CAP; p++)
            if (p->record && p->owner == owner && p->token == key) { a = p; break; }
        if (!a) return ACTOR_STALE;
        m = a->record;
        /* Walking between adjacent zones preserves the field pool. Warps
         * clear all leases. Keep the original record zone for same_record. */
        u16 zone = current_zone();
        if (a->live_zone != zone && a->next_zone == (u32)zone + 1 && !a->door) {
            a->live_zone = zone;
            a->next_zone = 0;
        }
        if (op == ACTOR_STOP || !same_record(a) || a->live_zone != zone) {
            if (op == ACTOR_STOP || !keep_as_guest(a)) release_actor(a);
            return op == ACTOR_STOP ? ACTOR_OK : ACTOR_STALE;
        }
        /* Lua avatars have no autonomous route to interrupt. */
        if ((a->scene || a->avatar) && ready) quiet = 1;
        if (!a->avatar && (!quiet || !ov010_FLDMMDL_CheckMoveBitMovePause(m) ||
            (ov010_FLDMMDL_CheckMoveBitAcmd(m) && !owns_command(a)))) {
            release_actor(a);
            return ACTOR_STALE;
        }
        if (!quiet) return ACTOR_BUSY;
        if (a->avatar && ov010_FLDMMDL_CheckMoveBitAcmd(m) && !owns_command(a))
            return ACTOR_BUSY;
        if (a->moving) {
            if (!owns_command(a)) { release_actor(a); return ACTOR_STALE; }
            if (!ov010_FLDMMDL_EndAcmd(m)) {
                if (op != ACTOR_READ) return ACTOR_MOVING;
            } else {
                a->moving = 0;
                if (a->leaving_door) {
                    a->leaving_door = 0;
                    play_actor_door(a, 1);
                } else if (a->door && a->target_x == a->door_x && a->target_z == a->door_z) {
                    ov010_FLDMMDL_SetStatusBitVanish(m, 1);
                    play_actor_door(a, 1);
                }
            }
        }
        /* Resolve mod actors through their lease, never through an arbitrary
         * object number. MarkGyoe owns its effect until the command ends. */
        if (op == ACTOR_LEASE_SIGHT) return actor_sight(gs, m, r);
        if (op == ACTOR_ALERT) {
            if (!ov010_FLDMMDL_CheckPossibleAcmd(m)) return ACTOR_BUSY;
            a->target_x = ov010_FLDMMDL_GetGridNowX(m);
            a->target_z = ov010_FLDMMDL_GetGridNowZ(m);
            a->command = 75; /* FLDMMDL_ACMD_MarkGyoe */
            FLDMMDL_SetAcmd(m, a->command);
            a->moving = 1;
        }
        if (op == ACTOR_OPEN_DOOR) {
            int result = open_actor_door(a, gs);
            if (result != ACTOR_OK) return result;
            /* Stage an exit behind the opening leaf. Only the first southward
             * step reveals the actor. Its destination still uses collision. */
            if (r->args[3]) {
                a->leaving_door = 1;
                ov010_FLDMMDL_SetStatusBitVanish(m, 1);
                ov010_FLDMMDL_InitGridPosition(m, a->door_x, ov010_FLDMMDL_GetGridNowY(m), a->door_z, 1);
            }
        }
        if (op == ACTOR_DESPAWN) {
            if (!FLDMMDL_DeleteMmdl) return ACTOR_BUSY;
            if (a->door) ov021_FIELD_BUILDMODEL_DeleteNode(a->door);
            if (a->avatar) bw_mod_avatar_delete(a->avatar);
            else FLDMMDL_DeleteMmdl(m);
            *a = (LuaActor){0};
            return ACTOR_OK;
        }
        if (op == ACTOR_POSE) {
            /* Render relative to the anchor in 1/256 tiles. Keep the grid untouched. */
            if (!a->decoration || dir > 7 || r->args[3] > 65535) return ACTOR_BLOCKED;
            struct BwPortVecFx32 offset = {x * 256, ((int)r->args[3] - 32768) * 256, z * 256};
            /* The field shadow otherwise stays on the anchor after takeoff. */
            ov010_FLDMMDL_SetMoveBit(m, 0x8000); /* FLDEFF_SHADOW_HIDE_MOVE_BIT */
            ov010_FLDMMDL_SetDrawOffsetOutside(m, &offset);
            /* Move pause also freezes the billboard. Decorations use movement
             * code zero, so the native animation can run without a grid step. */
            if ((dir & 4) && ov010_FLDMMDL_SetDrawStatus && ov010_FLDMMDL_OffMoveBitMovePause) {
                ov010_FLDMMDL_OffMoveBitMovePause(m);
                ov010_FLDMMDL_SetDrawStatus(m, 3); /* MMDL_DRAWSTA_WALK_8F */
            } else if (!ov010_FLDMMDL_CheckMoveBitMovePause(m)) {
                if (ov010_FLDMMDL_SetDrawStatus) ov010_FLDMMDL_SetDrawStatus(m, 0);
                FLDMMDL_OnMoveBitMovePause(m);
            }
            FLDMMDL_SetDirAll(m, dir & 3);
        }
        if (op == ACTOR_FACE) FLDMMDL_SetDirAll(m, dir);
        if (op == ACTOR_TELEPORT || op == ACTOR_STEP) {
            if (a->leaving_door && (op != ACTOR_STEP || dir != 1 ||
                x != a->door_x || z != a->door_z + 1)) return ACTOR_BLOCKED;
            int entering = a->door && op == ACTOR_STEP && dir == 0 &&
                           x == a->door_x && z == a->door_z;
            if (!entering && blocked(m, x, z, dir)) return ACTOR_BLOCKED;
            if (op == ACTOR_TELEPORT)
                ov010_FLDMMDL_InitGridPosition(m, x, ov010_FLDMMDL_GetGridNowY(m), z, dir);
            else {
                if (a->leaving_door) ov010_FLDMMDL_SetStatusBitVanish(m, 0);
                a->target_x = x;
                a->target_z = z;
                a->command = FLDMMDL_ACMD_ConvertCodeByDir(dir,
                    r->args[3] ? BW_MOD_AVATAR_ACMD_RUN : BW_MOD_AVATAR_ACMD_WALK);
                FLDMMDL_SetAcmd(m, a->command);
                a->moving = 1;
            }
        }
    }
    r->args[2] = FLDMMDL_GetObjId(m);
    r->args[3] = ov010_FLDMMDL_GetDirDisp(m);
    r->position[0] = ov010_FLDMMDL_GetGridNowX(m);
    r->position[1] = ov010_FLDMMDL_GetGridNowY(m);
    r->position[2] = ov010_FLDMMDL_GetGridNowZ(m);
    return a && a->moving ? ACTOR_MOVING : ACTOR_OK;
}

int bw_lua_actor(u32 owner, BwLuaRequest *r)
{
    bw_mod_avatar_set_game_data(bw_mod_state_game_data());
    r->result = ov010_FLDMMDL_GetGridNowX ? actor_request(owner, r) : ACTOR_BUSY;
    return 1;
}
