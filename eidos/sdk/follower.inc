/* Included by mod_avatar.c. A follower is a temporary, non-solid field avatar.
 * Follow actual grid changes, including forced walks, never the input keys. */
#include <stdlib.h>
#include "mod_state.h"
#include "ow_sprites.h"

extern u32 bw_ow_follower(u32, int) BW_PORT_WEAK;
extern u32 bw_ow_follower_gap(u32) BW_PORT_WEAK;
extern const BwModState *bw_mod_state_table(void) BW_PORT_WEAK;
extern void *ov021_FIELDMAP_GetFieldPlayer(void *) BW_PORT_WEAK;
extern u32 ov021_FIELD_PLAYER_GetFormCode(void *) BW_PORT_WEAK;
extern u32 ov021_FIELD_PLAYER_GetRideEffect(void *) BW_PORT_WEAK;

extern u32 POKE_TOOL_IsShinyOtIdPersonality(u32, u32) BW_PORT_WEAK;

extern void *bw_dsref__GameSystemGlobal BW_PORT_WEAK;
extern int ov010_FLDMMDL_MOVE_UpdateHeight(struct Mmdl *) BW_PORT_WEAK;
extern void ov010_FLDMMDL_SetDrawOffset(struct Mmdl *, const struct BwPortVecFx32 *) BW_PORT_WEAK;

/* The game's movement codes, by the frames a step takes. */
#define STEP_4F 0x14u
#define PLAYER_WALK_SLOPE 0xA7u
#define PLAYER_JUMP 0x38u       /* over a ledge: two cells in 16 frames */
#define CELL 0x10000
#define HOP_HEIGHT 0xC000       /* HeartGold's */

static struct {
    u32 handle, code, species;
    int shiny;
    s16 x, z;
    /* The cells the player left. hop: only a jump leads there. */
    struct { s16 x, z; u8 dir, hop; } trail[3];
    int tracked, refresh;
    u32 count;
    /* The step under way: the player's start and length, the follower's
     * start and cells to cross, and the movement code it plays. */
    int stepping, hopped, hopping;
    s16 start_x, start_z;
    fx32 length, from_x, from_z;
    int cells;
    u32 gait;
} follower;

/* A loaded game has not warped yet. HeartGold restores the follower then, and
 * hides it after a warp until the first step. */
static int follower_loaded = 1;

void bw_mod_avatar_loaded(void)
{
    follower_loaded = 1;
}

static u32 leader_code(void)
{
    const BwModState *state = bw_mod_state_table();
    BwMonRef mon;
    u32 species, egg, pid, ot;
    if (state->party_ref(0, &mon) ||
        state->party_get(mon, BW_MON_FIELD_SPECIES, &species) || !species ||
        state->party_get(mon, BW_MON_FIELD_IS_EGG, &egg) || egg ||
        state->party_get(mon, BW_MON_FIELD_PERSONALITY, &pid) ||
        state->party_get(mon, BW_MON_FIELD_OT_ID, &ot)) return 0;
    follower.species = species;
    follower.shiny = POKE_TOOL_IsShinyOtIdPersonality && POKE_TOOL_IsShinyOtIdPersonality(ot, pid);
    return bw_ow_follower(species, follower.shiny);
}

/* Share the visible follower's destination, including its actual trail gap. */
u32 bw_mod_follower_position(int *shiny, s16 *x, s16 *y, s16 *z, u8 *dir)
{
    BwModAvatar *a = avatar_of(follower.handle);
    if (!a || !a->linked || !avatar_record(a)) return 0;
    *shiny = follower.shiny;
    *x = a->target_x;
    *y = a->cell_y;
    *z = a->target_z;
    *dir = a->dir;
    return follower.species;
}

static void follower_clear(void)
{
    if (follower.handle) bw_mod_avatar_delete(follower.handle);
    memset(&follower, 0, sizeof follower);
}

/* The free cells behind the player, else one beside. */
static void follower_place(struct Mmdl *model, u32 code)
{
    static const s8 step_x[4] = {0, 0, -1, 1}, step_z[4] = {-1, 1, 0, 0};
    static const u8 order[4][3] = {{1, 2, 3}, {0, 3, 2}, {3, 1, 0}, {2, 1, 0}};
    if (!ov010_FLDMMDL_GetDirDisp || !ov010_FLDMMDL_MOVE_HitCheckMoveCurrent ||
        !ov010_FLDMMDL_GetGridNowY) return;
    u32 gap = bw_ow_follower_gap ? bw_ow_follower_gap(code) : 1;
    u16 facing = ov010_FLDMMDL_GetDirDisp(model) & 3;
    for (int i = 0; i < 3 && !follower.count; i++) {
        u8 dir = order[facing][i];
        while (follower.count < gap && follower.count < 3) {
            s16 x = follower.x + step_x[dir] * (s16)(follower.count + 1);
            s16 z = follower.z + step_z[dir] * (s16)(follower.count + 1);
            /* Bit 0 is the AI's roaming radius. */
            if (x < 0 || z < 0 || (ov010_FLDMMDL_MOVE_HitCheckMoveCurrent(
                    model, x, ov010_FLDMMDL_GetGridNowY(model), z, dir) & ~1u)) break;
            follower.trail[follower.count].x = x;
            follower.trail[follower.count].z = z;
            follower.trail[follower.count].hop = 0;
            follower.trail[follower.count++].dir = dir ^ 1;
        }
    }
}

static u32 follower_index(u32 code)
{
    u32 gap = bw_ow_follower_gap ? bw_ow_follower_gap(code) : 1;
    return (gap < follower.count ? gap : follower.count) - 1;
}

struct Mmdl *eidos_follower_model(void)
{
    BwModAvatar *a = avatar_of(follower.handle);
    return a ? avatar_record(a) : NULL;
}

static struct Mmdl *player_model(void)
{
    struct MmdlSys *sys = pool();
    return sys && FLDMMDL_SysSearchObjId ? FLDMMDL_SysSearchObjId(sys, BW_MOD_AVATAR_OBJ_ID_PLAYER) : NULL;
}

static void follower_play(BwModAvatar *a, struct Mmdl *m, u32 code)
{
    FLDMMDL_SetAcmd(m, (u16)FLDMMDL_ACMD_ConvertCodeByDir(a->dir, (int)code));
    a->acmd_base = (u8)code;
}

/* The player entered a cell. As in HeartGold, the follower crosses to the cell
 * the player left in the same time. While the player jumps a ledge it walks to
 * the edge, then hops both cells during the player's next step. */
static void follower_step(struct Mmdl *player, s16 x, s16 z)
{
    int dx = x - follower.x, dz = z - follower.z;
    s16 left_x = follower.x, left_z = follower.z;
    follower.x = x;
    follower.z = z;
    if (abs(dx) + abs(dz) != 1) {
        follower_clear();
        return;
    }
    /* The second cell of a jump is the same step. */
    if (follower.stepping && follower.length > CELL && follower.hopped &&
        abs(x - follower.start_x) + abs(z - follower.start_z) == 2) return;

    u32 code = ov010_FLDMMDL_GetAcmdCode ? ov010_FLDMMDL_GetAcmdCode(player) : BW_MOD_AVATAR_ACMD_WALK;
    int jump = code - PLAYER_JUMP < 4u;
    int walk = code - BW_MOD_AVATAR_ACMD_WALK < 4u || code - PLAYER_WALK_SLOPE < 4u;
    int frames = jump || walk ? 16 : code - STEP_4F < 4u ? 4 : 8;

    follower.trail[2] = follower.trail[1];
    follower.trail[1] = follower.trail[0];
    if (follower.count < 3) follower.count++;
    follower.trail[0].x = left_x;
    follower.trail[0].z = left_z;
    follower.trail[0].dir = dx ? (dx < 0 ? 2 : 3) : (dz < 0 ? 0 : 1);
    follower.trail[0].hop = (u8)follower.hopped;
    follower.hopped = jump;
    follower.start_x = left_x;
    follower.start_z = left_z;
    follower.length = jump ? 2 * CELL : CELL;
    follower.stepping = 1;
    follower.refresh = 0;

    BwModAvatar *a = avatar_of(follower.handle);
    if (!a) return;
    u32 index = follower_index(follower.code);
    a->target_x = follower.trail[index].x;
    a->target_z = follower.trail[index].z;
    follower.hopping = follower.trail[index].hop;
    follower.from_x = a->pos_x;
    follower.from_z = a->pos_z;
    int tx = cell_fx32(a->target_x) - a->pos_x, tz = cell_fx32(a->target_z) - a->pos_z;
    follower.cells = (abs(tx) + abs(tz) + CELL / 2) / CELL;
    if (!follower.cells) return;
    a->dir = abs(tx) > abs(tz) ? (tx < 0 ? 2 : 3) : (tz < 0 ? 0 : 1);
    frames /= follower.cells;
    follower.gait = frames > 8 ? BW_MOD_AVATAR_ACMD_WALK : frames > 4 ? BW_MOD_AVATAR_ACMD_RUN : STEP_4F;
    follower_play(a, eidos_follower_model(), follower.gait);
}

/* The game calls these around the follower's own move, after everyone else's
 * (stubs/ov/patch_ov010_fldmmdl.c). */
void eidos_follower_begin(void)
{
    struct Mmdl *player = player_model(), *m = eidos_follower_model();
    BwModAvatar *a = avatar_of(follower.handle);
    if (!player || !m || !a || !a->linked) return;
    if (bw_mod_state_quiet_field()) {
        s16 x = ov010_FLDMMDL_GetGridNowX(player), z = ov010_FLDMMDL_GetGridNowZ(player);
        if (x != follower.x || z != follower.z) {
            follower_step(player, x, z);
            if (!avatar_of(follower.handle)) return;
        }
    }
    if (FLDMMDL_CheckEndAcmd(m) == 0) return;
    if (follower.stepping && follower.cells) follower_play(a, m, follower.gait);
    else if (a->acmd_base != BW_MOD_AVATAR_ACMD_STAND) follower_play(a, m, BW_MOD_AVATAR_ACMD_STAND);
}

void eidos_follower_end(void)
{
    struct Mmdl *player = player_model(), *m = eidos_follower_model();
    BwModAvatar *a = avatar_of(follower.handle);
    struct BwPortVecFx32 pos = {0, 0, 0}, offset = {0, 0, 0};
    if (!player || !m || !a || !a->linked) return;
    if (follower.stepping) {
        FLDMMDL_GetPos(player, &pos);
        fx32 done = fx_abs(pos.x - cell_fx32(follower.start_x)) + fx_abs(pos.z - cell_fx32(follower.start_z));
        if (done >= follower.length) {
            done = follower.length;
            follower.stepping = 0;
        }
        fx32 part = done / (follower.length / CELL);    /* of CELL */
        a->pos_x = follower.from_x + (fx32)((s64)(cell_fx32(a->target_x) - follower.from_x) * part / CELL);
        a->pos_z = follower.from_z + (fx32)((s64)(cell_fx32(a->target_z) - follower.from_z) * part / CELL);
        if (follower.hopping)
            offset.y = (fx32)((s64)4 * HOP_HEIGHT * part / CELL * (CELL - part) / CELL);
        if (ov010_FLDMMDL_SetDrawOffset) ov010_FLDMMDL_SetDrawOffset(m, &offset);
    }
    a->moving = follower.stepping && follower.cells;
    FLDMMDL_GetPos(m, &pos);
    pos.x = a->pos_x;
    pos.z = a->pos_z;
    FLDMMDL_SetPos(m, &pos);
    if (ov010_FLDMMDL_MOVE_UpdateHeight) ov010_FLDMMDL_MOVE_UpdateHeight(m);
    FLDMMDL_GetPos(m, &pos);
    a->cell_x = (s16)(a->pos_x >> 16);
    a->cell_y = (s16)(pos.y >> 16);
    a->cell_z = (s16)(a->pos_z >> 16);
    FLDMMDL_SetGridNowX(m, a->cell_x);
    FLDMMDL_SetGridNowZ(m, a->cell_z);
}

/* loading: the map is being set up and nothing is on screen yet. */
static void follower_update(void *gs, int loading)
{
    if (!bw_ow_follower || !bw_mod_state_table || !bw_ow_follower(0, 0) ||
        !GAMESYSTEM_GetFieldMap || !ov021_FIELDMAP_GetFieldPlayer ||
        !ov010_FLDMMDL_GetGridNowX || !ov010_FLDMMDL_GetGridNowZ ||
        !FLDMMDL_SysSearchObjId) return;
    void *map = gs ? GAMESYSTEM_GetFieldMap(gs) : NULL;
    void *player = map ? ov021_FIELDMAP_GetFieldPlayer(map) : NULL;
    if (!player) {
        follower.refresh = 0;
        return;
    }
    bw_mod_avatar_set_game_data(bw_mod_state_game_data());
    struct Mmdl *model = player_model();
    if (!model) return;

    u32 form = ov021_FIELD_PLAYER_GetFormCode ? ov021_FIELD_PLAYER_GetFormCode(player) : 0;
    if (form == 2 || form == 3 || (ov021_FIELD_PLAYER_GetRideEffect && ov021_FIELD_PLAYER_GetRideEffect(player))) {
        follower_clear();
        return;
    }
    s16 x = ov010_FLDMMDL_GetGridNowX(model), z = ov010_FLDMMDL_GetGridNowZ(model);
    if (!follower.tracked) {
        follower.x = x;
        follower.z = z;
        follower.tracked = 1;
    } else if (x != follower.x || z != follower.z) {
        /* No follower yet, so the game's update did not see the step. */
        follower_step(model, x, z);
        if (!follower.tracked) return;
    }
    if (follower_loaded) {
        u32 lead = follower.count ? 0 : leader_code();
        if (lead) follower_place(model, lead);
        if (loading && !follower.count) return;     /* try again once the map runs */
        follower_loaded = 0;
    }
    /* Wait for a known walkable cell after a warp, even at a doorway. */
    if (!follower.count) return;

    /* Refresh immediately on movement or menu return. A script can also
     * replace the leader while the player stands still. */
    if (follower.refresh) {
        follower.refresh--;
        if (avatar_of(follower.handle) || !follower.code) return;
    }
    u32 code = leader_code();
    follower.refresh = 12;
    if (code == follower.code && (!code || avatar_of(follower.handle))) return;
    if (follower.handle) bw_mod_avatar_delete(follower.handle);
    follower.handle = 0;
    follower.code = code;
    follower.hopping = follower.cells = 0;
    if (!code) return;
    u32 index = follower_index(code);
    follower.handle = bw_mod_avatar_create(code, follower.trail[index].x, follower.trail[index].z,
                                           follower.trail[index].dir);
    BwModAvatar *a = avatar_of(follower.handle);
    if (a) {
        a->linked = 1;
        follower.from_x = a->pos_x;
        follower.from_z = a->pos_z;
    }
}

static void follower_frame(void)
{
    follower_update(bw_mod_state_quiet_field(), 0);
}

/* The field's setup waits for the sprites of everyone on the map before it
 * shows anything, so a follower added here appears with them after a load. */
void eidos_follower_load(void)
{
    if (!follower_loaded || !&bw_dsref__GameSystemGlobal || !bw_dsref__GameSystemGlobal) return;
    follower_update(*(void **)bw_dsref__GameSystemGlobal, 1);
}
