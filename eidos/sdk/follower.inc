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
extern u32 ov021_FIELD_PLAYER_GetStepKind(void *) BW_PORT_WEAK;
extern u32 ov021_FIELD_PLAYER_GetRideEffect(void *) BW_PORT_WEAK;

extern u32 POKE_TOOL_IsShinyOtIdPersonality(u32, u32) BW_PORT_WEAK;

static struct {
    u32 handle, code;
    s16 x, z;
    struct { s16 x, z; u8 dir; } trail[3];
    int tracked, refresh;
    u32 count;
} follower;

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
    return bw_ow_follower(species, POKE_TOOL_IsShinyOtIdPersonality && POKE_TOOL_IsShinyOtIdPersonality(ot, pid));
}

static void follower_clear(void)
{
    if (follower.handle) bw_mod_avatar_delete(follower.handle);
    memset(&follower, 0, sizeof follower);
}

static void follower_frame(void)
{
    if (!bw_ow_follower || !bw_mod_state_table || !bw_ow_follower(0, 0) ||
        !GAMESYSTEM_GetFieldMap || !ov021_FIELDMAP_GetFieldPlayer ||
        !ov010_FLDMMDL_GetGridNowX || !ov010_FLDMMDL_GetGridNowZ ||
        !FLDMMDL_SysSearchObjId) return;
    void *gs = bw_mod_state_quiet_field();
    void *map = gs ? GAMESYSTEM_GetFieldMap(gs) : NULL;
    void *player = map ? ov021_FIELDMAP_GetFieldPlayer(map) : NULL;
    if (!player) {
        follower.refresh = 0;
        return;
    }
    bw_mod_avatar_set_game_data(bw_mod_state_game_data());
    struct MmdlSys *sys = pool();
    struct Mmdl *model = sys ? FLDMMDL_SysSearchObjId(sys, BW_MOD_AVATAR_OBJ_ID_PLAYER) : NULL;
    if (!model) return;

    u32 form = ov021_FIELD_PLAYER_GetFormCode ? ov021_FIELD_PLAYER_GetFormCode(player) : 0;
    if (form == 2 || form == 3 || (ov021_FIELD_PLAYER_GetRideEffect && ov021_FIELD_PLAYER_GetRideEffect(player))) {
        follower_clear();
        return;
    }
    s16 x = ov010_FLDMMDL_GetGridNowX(model), z = ov010_FLDMMDL_GetGridNowZ(model);
    int dx = x - follower.x, dz = z - follower.z;
    int moved = dx || dz;
    if (follower.tracked && moved) {
        if (abs(dx) + abs(dz) != 1) {
            follower_clear();
        } else {
            follower.trail[2] = follower.trail[1];
            follower.trail[1] = follower.trail[0];
            if (follower.count < 3) follower.count++;
            follower.trail[0].x = follower.x;
            follower.trail[0].z = follower.z;
            follower.trail[0].dir = dx ? (dx < 0 ? 2 : 3) : (dz < 0 ? 0 : 1);
        }
    }
    follower.tracked = 1;
    follower.x = x;
    follower.z = z;
    /* Wait for a known walkable cell after a warp, even at a doorway. */
    if (!follower.count) return;

    /* Refresh immediately on movement or menu return. A script can also
     * replace the leader while the player stands still. */
    u32 code = follower.code;
    if (moved || !follower.refresh) {
        code = leader_code();
        follower.refresh = 12;
    } else {
        follower.refresh--;
    }
    u32 gap = bw_ow_follower_gap ? bw_ow_follower_gap(code) : 1;
    u32 index = (gap < follower.count ? gap : follower.count) - 1;
    s16 tail_x = follower.trail[index].x, tail_z = follower.trail[index].z;
    u8 facing = follower.trail[index].dir;
    if (code != follower.code || (code && !avatar_of(follower.handle))) {
        if (follower.handle) bw_mod_avatar_delete(follower.handle);
        follower.handle = code ? bw_mod_avatar_create(code, tail_x, tail_z, facing) : 0;
        follower.code = code;
    }
    BwModAvatar *a = avatar_of(follower.handle);
    if (!a) return;
    if (moved) {
        int tx = tail_x - a->target_x, tz = tail_z - a->target_z;
        u8 dir = tx ? (tx < 0 ? 2 : 3) : tz ? (tz < 0 ? 0 : 1) : facing;
        int run = ov021_FIELD_PLAYER_GetStepKind && ov021_FIELD_PLAYER_GetStepKind(player) == 2;
        bw_mod_avatar_move(follower.handle, tail_x, 0, tail_z, dir, run);
    } else if (!a->moving) {
        a->dir = facing;
    }
}
