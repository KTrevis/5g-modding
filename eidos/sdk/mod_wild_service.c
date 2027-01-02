#ifdef EIDOS_LUA
/* Tools for a mod that looks for one wild species: the encounter table in
 * use, a reachable tile of the right terrain and the game's own rustling
 * effect on it. The effect belongs to the mod. The saved spot of the
 * native rustling grass (effect_encount.c) is only read, never changed. */
#include "bw_limits.h"
#include "mod_domains.h"
#include "mod_loader.h"
#include "mod_scene.h"
#include "mod_table.h"
#include "port.h"
#include <string.h>

/* The port's own views of the game's records, up to the fields read here:
 * field_g3d_map_types.h, field_encount_types.h and field_effect_types.h. */
typedef struct { fx32 x, y, z; } VecFx32;
typedef struct { u16 kind, index, flags; int attr, height; } FieldG3dMapHit;
typedef struct { u8 rate[7], effectKind : 7, enabled : 1; u32 slots[56]; } EncountData;
_Static_assert(sizeof(EncountData) == WILD_TABLE_SIZE, "encounter table layout");
typedef struct FieldEncount {
    struct FieldMap *fieldMap;
    struct GameSystem *gameSystem;
    struct GameData *gameData;
    EncountData *encountData;
} FieldEncount;
struct FieldEffectObjMgr;
typedef struct FieldEffectObj {
    u32 active, mode;
    void *param;
    VecFx32 pos;
    u8 work[0xa0];
    struct {
        void *size, *init, *exit, *update;
        void (*draw)(struct FieldEffectObj *, void *);
    } funcs;
    struct FieldEffectObjMgr *mgr;
    void *task;
} FieldEffectObj;
typedef struct FieldEffectObjMgr {
    u32 count;
    u16 heapId;
    u8 pad[2];
    FieldEffectObj *objs;
} FieldEffectObjMgr;
typedef struct FieldEffectSys {
    int resourceCount;
    u16 heapId;
    u8 pad06[2];
    void *fieldmap, *arcHandle, *resources;
    u16 objectCount;
    u8 modelBaseOffset, modelBaseOffsetAlt;
    void *taskBuffer, *taskSys;
    FieldEffectObjMgr *objMgr;
} FieldEffectSys;

#define WEAK __attribute__((weak))
struct Mmdl;
struct MmdlSys;
struct FieldG3dMapper;
struct MapMatrix;
struct PokemonParam;
extern struct FieldEncount *ov021_FIELDMAP_GetEncount(struct FieldMap *) WEAK;
extern struct FieldEffectSys *ov021_FIELDMAP_GetEffect(struct FieldMap *) WEAK;
extern struct MmdlSys *ov021_FIELDMAP_GetMmdlSys(struct FieldMap *) WEAK;
extern u32 ov021_FIELDMAP_GetMoveKind(struct FieldMap *) WEAK;
extern u16 ov021_FIELDMAP_GetZoneId(struct FieldMap *) WEAK;
extern FieldEffectObj *ov021_FLDEFF_ENCOUNT_Start(struct FieldEncount *, struct FieldEffectSys *,
                                                  s16, s16, fx32, int) WEAK;
extern void ov021_FIELD_EFFECT_DeleteObject(FieldEffectObj *) WEAK;
extern int NNS_G3dWorldPosToScrPos(const VecFx32 *, int *, int *) WEAK;
extern void g3d_mtx_view_scale(int *, int *) WEAK;
extern int ov021_MAP_ATTR_GetEncounterEffectKind(u32) WEAK;
extern int ov021_MAP_ATTR_IsAnyDoubleGrass(u16) WEAK;
extern int ov021_EFFECT_ENCOUNT_IsTileOccupied(struct FieldEncount *, s16, s16, s16, int) WEAK;
extern int ov021_EFFECT_ENCOUNT_IsSpotAt(struct FieldEncount *, s16 *) WEAK;
extern struct Mmdl *ov010_FLDMMDL_SysSearchObjId(struct MmdlSys *, u32) WEAK;
extern s16 ov010_FLDMMDL_GetGridNowX(struct Mmdl *) WEAK;
extern s16 ov010_FLDMMDL_GetGridNowZ(struct Mmdl *) WEAK;
extern void ov010_FLDMMDL_GetPos(struct Mmdl *, VecFx32 *) WEAK;
extern u32 ov010_FLDMMDL_MOVE_HitCheckMove(struct Mmdl *, VecFx32 *, s16, s16, int, u16) WEAK;
extern int ov010_FLDMMDL_MOVE_GetFieldG3dMapHit(struct Mmdl *, VecFx32 *, FieldG3dMapHit *) WEAK;
extern struct MapMatrix *GAME_DATA_GetMapMatrix(const struct GameData *) WEAK;
extern int ov010_MAP_MATRIX_IsInRangeByPos(const struct MapMatrix *, int, int) WEAK;
extern int ov010_MAP_MATRIX_GetZoneIdByPos(const struct MapMatrix *, int, int) WEAK;

enum { WATER = 2 << 16, ENCOUNTER = 4 << 16, CAVE_FLOOR = 4, NO_EFFECT = 8 };
enum { REACH = 12, SIDE = 2 * REACH + 1 };

static struct {
    FieldEffectObj *obj;
    fx32 x, z;
    u32 owner;
    s16 screen[2];
    void (*draw)(FieldEffectObj *, void *);
} spot;

static struct FieldMap *quiet_map(void)
{
    struct GameSystem *gs = bw_scene_field();
    return gs ? GAMESYSTEM_GetFieldMap(gs) : NULL;
}

/* The effect system empties its pool with the map. Only touch the object
 * while the current pool still holds it, at the tile it was started on. */
static int spot_alive(struct FieldMap *map)
{
    struct FieldEffectSys *sys = map && ov021_FIELDMAP_GetEffect ? ov021_FIELDMAP_GetEffect(map) : NULL;
    FieldEffectObjMgr *mgr = sys ? sys->objMgr : NULL;
    if (!spot.obj || !mgr || spot.obj < mgr->objs || spot.obj >= mgr->objs + mgr->count) return 0;
    return spot.obj->active && spot.obj->mode == 1 && spot.obj->pos.x == spot.x && spot.obj->pos.z == spot.z;
}

/* The rustle the game plays for this kind of spot (FLDEFF_ENCOUNT_PlaySound). */
static int spot_sound(void)
{
    typedef struct { u8 pad00[0x8a]; u16 sound; } ModelSet;
    typedef struct { u32 state; void *encount; const ModelSet *models; } Work;
    const Work *work = (const void *)spot.obj->work;
    return work->models ? work->models->sound : 0;
}

static s16 thousandths(int offset, int scale, int half)
{
    int at = 500 + offset*scale/4096*500/half;
    return (s16)(at < -9999 ? -9999 : at > 9999 ? 9999 : at);
}

/* Where the window shows the tile, in thousandths of its size from the top
 * left. A wide window sees more than the DS screen (scene_walks.c). */
static void spot_on_screen(void)
{
    int kx = 4096, ky = 4096, x, y;
    if (!NNS_G3dWorldPosToScrPos) return;
    if (g3d_mtx_view_scale) g3d_mtx_view_scale(&kx, &ky);
    (void)NNS_G3dWorldPosToScrPos(&spot.obj->pos, &x, &y);
    spot.screen[0] = thousandths(x - 128, kx, 128);
    spot.screen[1] = thousandths(y - 96, ky, 96);
}

/* The field's camera only holds while it draws, so the effect's own draw
 * takes the measure. */
static void draw_spot(FieldEffectObj *obj, void *work)
{
    if (obj == spot.obj) spot_on_screen();
    spot.draw(obj, work);
}

static void clear_spot(void)
{
    struct GameSystem *gs = bw_mod_state_quiet_field();
    if (ov021_FIELD_EFFECT_DeleteObject && gs && GAMESYSTEM_GetFieldMap &&
        spot_alive(GAMESYSTEM_GetFieldMap(gs)))
        ov021_FIELD_EFFECT_DeleteObject(spot.obj);
    spot.obj = NULL;
}

void bw_wild_service_unload(u32 owner)
{
    if (spot.obj && spot.owner == owner) clear_spot();
}

static int same_zone(const struct FieldEncount *encount, u16 zone, const VecFx32 *pos)
{
    const struct MapMatrix *matrix = GAME_DATA_GetMapMatrix ? GAME_DATA_GetMapMatrix(encount->gameData) : NULL;
    if (!matrix || !ov010_MAP_MATRIX_IsInRangeByPos || !ov010_MAP_MATRIX_GetZoneIdByPos) return 1;
    return ov010_MAP_MATRIX_IsInRangeByPos(matrix, pos->x, pos->z) &&
           ov010_MAP_MATRIX_GetZoneIdByPos(matrix, pos->x, pos->z) == zone;
}

static VecFx32 tile_center(int x, int z, fx32 y)
{
    return (VecFx32){(x << 16) + 0x8000, y, (z << 16) + 0x8000};
}

typedef struct { s16 x, z; fx32 y; u32 attr; } Tile;

/* 0 grass and caves, 1 dark grass, 2 surfing, 3 fishing, 4 any dry floor. */
static int wanted(int method, u32 attr)
{
    if (method == 4) return !(attr & WATER);
    if (method >= 2) return (attr & WATER) != 0;
    if (!(attr & ENCOUNTER) || (attr & WATER)) return 0;
    int dark = ov021_MAP_ATTR_IsAnyDoubleGrass && ov021_MAP_ATTR_IsAnyDoubleGrass((u16)attr);
    return dark == (method == 1);
}

/* Terrain without an effect of its own takes the nearest one the season's
 * resources hold: grass, then the dust of a cave floor, dust first indoors. */
static FieldEffectObj *start_effect(struct FieldEncount *encount, struct FieldMap *map, const Tile *t, int method)
{
    static const s8 land[] = {-1, 0, 4}, indoors[] = {-1, 4, 0}, water[] = {-1, 5, 6};
    const s8 *kinds = t->attr & WATER ? water : method == 4 ? indoors : land;
    for (int i = 0; i < 3; i++) {
        int kind = i ? kinds[i] : ov021_MAP_ATTR_GetEncounterEffectKind(t->attr);
        if (kind >= NO_EFFECT) continue;
        FieldEffectObj *obj = ov021_FLDEFF_ENCOUNT_Start(encount, ov021_FIELDMAP_GetEffect(map),
                                                        t->x, t->z, t->y, kind);
        if (obj) return obj;
    }
    return NULL;
}

/* Walk outward from the player with the game's own collision test, so the
 * chosen tile can always be reached without a field move. Without out it
 * only looks: 1 when grass grows there, 2 for bare ground such as a cave. */
static int find_spot(int method, int nearest, int farthest, u32 roll, Tile *out)
{
    struct FieldMap *map = quiet_map();
    struct FieldEncount *encount = map && ov021_FIELDMAP_GetEncount ? ov021_FIELDMAP_GetEncount(map) : NULL;
    if (!encount || !ov021_FIELDMAP_GetMoveKind || ov021_FIELDMAP_GetMoveKind(map) ||
        !ov021_FIELDMAP_GetMmdlSys || !ov021_FIELDMAP_GetEffect || !ov021_FIELDMAP_GetZoneId ||
        !ov021_FLDEFF_ENCOUNT_Start || !ov021_MAP_ATTR_GetEncounterEffectKind || !ov010_FLDMMDL_GetPos ||
        !ov010_FLDMMDL_MOVE_HitCheckMove || !ov010_FLDMMDL_MOVE_GetFieldG3dMapHit) return 0;
    struct Mmdl *player = ov010_FLDMMDL_SysSearchObjId(ov021_FIELDMAP_GetMmdlSys(map), 0xff);
    if (!player) return 0;

    static Tile queue[SIDE * SIDE], found[SIDE * SIDE];
    static u8 steps[SIDE * SIDE], listed[SIDE * SIDE];
    static const s8 dx[] = {0, 0, -1, 1}, dz[] = {-1, 1, 0, 0};
    memset(steps, 0, sizeof steps);
    memset(listed, 0, sizeof listed);
    int px = ov010_FLDMMDL_GetGridNowX(player), pz = ov010_FLDMMDL_GetGridNowZ(player);
    u16 zone = ov021_FIELDMAP_GetZoneId(map);
    VecFx32 at;
    FieldG3dMapHit hit;
    ov010_FLDMMDL_GetPos(player, &at);
    int surfing = ov010_FLDMMDL_MOVE_GetFieldG3dMapHit(player, &at, &hit) == 1 && (hit.attr & WATER);
    if (method == 2 && !surfing) return 0;

    int head = 0, tail = 0, count = 0;
    queue[tail++] = (Tile){(s16)px, (s16)pz, at.y, 0};
    steps[REACH * SIDE + REACH] = 1;
    while (head < tail) {
        Tile from = queue[head++];
        int walked = steps[(from.z - pz + REACH) * SIDE + from.x - px + REACH];
        if (walked > farthest) continue;
        for (int dir = 0; dir < 4; dir++) {
            int x = from.x + dx[dir], z = from.z + dz[dir];
            int cx = x - px + REACH, cz = z - pz + REACH;
            if (cx < 0 || cz < 0 || cx >= SIDE || cz >= SIDE || x < 0 || z < 0) continue;
            int cell = cz * SIDE + cx;
            if (steps[cell]) continue;
            VecFx32 origin = tile_center(from.x, from.z, from.y), pos = tile_center(x, z, from.y);
            if (ov010_FLDMMDL_MOVE_GetFieldG3dMapHit(player, &pos, &hit) != 1 ||
                !same_zone(encount, zone, &pos)) continue;
            u32 mask = ov010_FLDMMDL_MOVE_HitCheckMove(player, &origin, (s16)x,
                (s16)(from.y >> 16), z, (u16)dir) & ~1u;
            int water = (hit.attr & WATER) != 0;
            Tile next = {(s16)x, (s16)z, hit.height, (u32)hit.attr};
            /* Water is blocked to a walker and open to a surfer. */
            int open = surfing ? water && !(mask & ~2u) : !water && !mask;
            /* A line is cast over the shore, from the tile next to the water. */
            int cast = method == 3 && !surfing && water && !(mask & ~2u);
            if ((open || cast) && !listed[cell] && walked >= nearest && wanted(method, next.attr)) {
                s16 height = (s16)(next.y >> 16), key[] = {(s16)x, height, (s16)z};
                if (!(ov021_EFFECT_ENCOUNT_IsTileOccupied &&
                      ov021_EFFECT_ENCOUNT_IsTileOccupied(encount, (s16)x, height, (s16)z, 0)) &&
                    !(ov021_EFFECT_ENCOUNT_IsSpotAt && ov021_EFFECT_ENCOUNT_IsSpotAt(encount, key))) {
                    listed[cell] = 1;
                    found[count++] = next;
                }
            }
            if (!open) continue;
            steps[cell] = (u8)(walked + 1);
            queue[tail++] = next;
        }
    }
    if (!count) return 0;
    if (!out) {
        while (count--)
            if (ov021_MAP_ATTR_GetEncounterEffectKind(found[count].attr) < CAVE_FLOOR) return 1;
        return 2;
    }
    *out = found[roll % (u32)count];
    spot.obj = start_effect(encount, map, out, method);
    if (!spot.obj) return 0;
    spot.x = spot.obj->pos.x;
    spot.z = spot.obj->pos.z;
    spot.screen[0] = spot.screen[1] = -1;
    spot.draw = spot.obj->funcs.draw;
    if (spot.draw) spot.obj->funcs.draw = draw_spot;
    return 1;
}

static int read_table(u32 rod, char *bytes, s64 *weights)
{
    struct FieldMap *map = quiet_map();
    struct FieldEncount *encount = map && ov021_FIELDMAP_GetEncount ? ov021_FIELDMAP_GetEncount(map) : NULL;
    if (!encount || !bytes) return 0;
    EncountData data;
    *weights = 0;
    u16 zone = ov021_FIELDMAP_GetZoneId ? ov021_FIELDMAP_GetZoneId(map) : 0;
    int packed;
    /* Campaigns can override the native Super Rod's shares too. */
    u32 item = rod ? rod : 447;
    if (ov021_FIELDMAP_GetZoneId && bw_mod_table_export("rod_weights", (s32)(item << 16 | zone), &packed))
        *weights = (u32)packed;
    if (!rod || rod == 447) {
        if (!encount->encountData || !encount->encountData->enabled) return 0;
        data = *encount->encountData;
    } else {
        /* A rod with its own tables, as in patch_ov021_field_encount.c. */
        if (!ov021_FIELDMAP_GetZoneId) return 0;
        BwArcFile arc;
        int member = bw_fishing_member((u16)rod, zone);
        if (member < 0 || bw_arc_open(&arc, "a/1/2/6") != 0) return 0;
        long size = (u32)member < arc.count ? bw_arc_read_member(&arc, (u32)member, &data, sizeof data) : 0;
        bw_arc_close(&arc);
        if (size != (long)sizeof data) return 0;
    }
    memcpy(bytes, &data, sizeof data);
    return sizeof data;
}

extern u32 POKE_TOOL_GetPersonalParam(u16, u16, u32) WEAK;

/* Slots 1 and 2 are the regular abilities, 3 the hidden one. */
int bw_wild_ability(u16 species, u16 form, int slot)
{
    enum { ABILITY_1 = 0x1a };
    if (!POKE_TOOL_GetPersonalParam || slot < 1 || slot > 3) return 0;
    return (int)POKE_TOOL_GetPersonalParam(species, form, ABILITY_1 + slot - 1);
}

extern u32 ZONEDATA_GetPlaceNameId(u32) WEAK;
extern const char *ui_game_text(int, int, u32) WEAK;

static int copy_text(BwLuaRequest *r, char *bytes, int bank, u32 entry)
{
    const char *name = ui_game_text ? ui_game_text(2, bank, entry) : NULL;
    if (!name || !*name || strlen(name) >= LUA_TEXT_CAP) return 0;
    r->result = strlen(name);
    memcpy(bytes, name, r->result);
    return 1;
}

int bw_service_wild(u32 slot, int id, BwLuaRequest *r, char *bytes)
{
    switch (id) {
    case LUA_WILD_TABLE:
        if ((u64)r->args[0] > 65535) return 0;
        r->result = read_table((u32)r->args[0], bytes, &r->args[1]);
        return r->result > 0;
    case LUA_WILD_SPOT: {
        Tile tile;
        if (r->args[0] == -3) {
            r->position[0] = r->result = find_spot(0, 1, REACH, 0, NULL);
            return 1;
        }
        if (r->args[0] < 0) {
            /* A query leaves the effect alone and reports whether it plays. */
            struct GameSystem *gs = bw_mod_state_quiet_field();
            r->result = spot.obj && spot.owner == slot &&
                        (!gs || spot_alive(GAMESYSTEM_GetFieldMap(gs)));
            r->position[0] = spot.screen[0];
            r->position[2] = spot.screen[1];
            if (r->args[0] < -1 && spot.owner == slot) clear_spot();
            return 1;
        }
        if (r->args[0] > 4 || r->args[1] < 1 || r->args[2] < r->args[1] || r->args[2] > REACH) return 0;
        if (spot.obj && spot.owner != slot && spot_alive(quiet_map())) return 0;
        clear_spot();
        spot.owner = slot;
        r->result = find_spot((int)r->args[0], (int)r->args[1], (int)r->args[2], (u32)r->args[3], &tile);
        if (r->result) {
            r->position[0] = tile.x;
            r->position[2] = tile.z;
            r->args[1] = spot_sound();
        }
        return 1;
    }
    case LUA_ABILITY_LABEL: {
        if (!bytes || r->args[1] < 1 || r->args[1] > bw_limit_get(BW_PORT_LIMIT_SPECIES_LAST) ||
            (u64)r->args[2] > 255) return 0;
        int ability = bw_wild_ability((u16)r->args[1], (u16)r->args[2], (int)r->args[3]);
        return ability && copy_text(r, bytes, 182, (u32)ability);
    }
    case LUA_PLACE_NAME:
        if (!bytes || (u64)r->args[1] >= 65535 || !ZONEDATA_GetPlaceNameId) return 0;
        return copy_text(r, bytes, 89, ZONEDATA_GetPlaceNameId((u32)r->args[1]));
    default: return 0;
    }
}
#endif
