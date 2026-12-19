/* Included by mod_avatar.c. Keep game pointers on the game side of the
 * wasm bridge. A lease belongs to one loader slot and one field lifetime. */
#include "actors.h"
extern void *bw_mod_state_quiet_field(void);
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

typedef struct {
    struct Mmdl *record;
    u32 owner, token, avatar, object, sprite, event;
    u16 zone, command;
    int moving, scene;
    s16 target_x, target_z;
} LuaActor;

enum { ACTOR_CAP = 32, FIELD_PAUSED = 0x20, RAIL_MOVEMENT = 0x2000 };
static LuaActor actors[ACTOR_CAP];
static u32 next_token;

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

static void release_actor(LuaActor *a)
{
    struct Mmdl *m = a->record;
    if (same_record(a)) {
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

void bw_lua_actors_clear(u32 owner)
{
    for (LuaActor *a = actors; a < actors + ACTOR_CAP; a++)
        if (a->record && (owner == ~0u || a->owner == owner)) release_actor(a);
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

static int actor_request(u32 owner, BwLuaRequest *r)
{
    int op = (int)r->args[0];
    u32 key = (u32)r->args[1];
    u16 dir = (u16)r->args[2];
    s16 x = r->position[0], z = r->position[2];
    LuaActor *a = NULL;
    struct Mmdl *m = NULL;
    struct MmdlSys *sys = pool();
    int ready = sys && bw_mod_state_quiet_field();
    int quiet = ready && !ov010_FLDMMDL_SysCheckStatusBit(sys, FIELD_PAUSED);
    int scene = op == ACTOR_SCENE;
    if (scene) op = ACTOR_NATIVE;
    int create = op == ACTOR_NATIVE || op == ACTOR_SPAWN;
    /* Map entry can keep movement paused after the field event ends.
     * Removing an idle native object needs no movement lease or resume. */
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
    if (op == ACTOR_LOOKUP) {
        if (!ready) return ACTOR_BUSY;
        m = FLDMMDL_SysSearchObjId(sys, key);
        if (!m || !native_object(m)) return ACTOR_STALE;
    } else if (op == ACTOR_NEXT) {
        if (!quiet) return ACTOR_BUSY;
        while (FLDMMDL_SysSearchUseMmdl(sys, &m, &key) == 1 && !native_object(m)) m = NULL;
        if (!m) return ACTOR_STALE;
        r->args[1] = key;
    } else if (create) {
        /* A warp can leave autonomous movement paused on a playable field.
         * ACMD runs ahead of that pause. Never resume the whole pool. */
        if (!ready || (!quiet && !scene)) return ACTOR_BUSY;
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
            u32 handle = bw_mod_avatar_create(key, x, z, dir);
            if (!handle) return ACTOR_FULL;
            BwModAvatar *avatar = avatar_of(handle);
            m = avatar_record(avatar);
            if (!m) { forget(avatar); return ACTOR_STALE; }
            avatar->scripted = 1;
            ov010_FLDMMDL_InitGridPosition(m, x, ov010_FLDMMDL_GetGridNowY(m), z, dir);
            ov010_FLDMMDL_SetStatusBitFellowHit(m, 1);
            if (blocked(m, x, z, dir)) {
                bw_mod_avatar_delete(handle);
                return ACTOR_BLOCKED;
            }
            a->avatar = handle;
        }
        a->owner = owner;
        a->record = m;
        a->zone = ov010_FLDMMDL_GetZoneId(m);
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
        if (op == ACTOR_STOP || !same_record(a) || a->zone != current_zone()) {
            release_actor(a);
            return op == ACTOR_STOP ? ACTOR_OK : ACTOR_STALE;
        }
        if (a->scene && ready) quiet = 1;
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
            } else a->moving = 0;
        }
        if (op == ACTOR_DESPAWN) {
            if (!FLDMMDL_DeleteMmdl) return ACTOR_BUSY;
            if (a->avatar) bw_mod_avatar_delete(a->avatar);
            else FLDMMDL_DeleteMmdl(m);
            *a = (LuaActor){0};
            return ACTOR_OK;
        }
        if (op == ACTOR_FACE) FLDMMDL_SetDirAll(m, dir);
        if (op == ACTOR_TELEPORT || op == ACTOR_STEP) {
            if (blocked(m, x, z, dir)) return ACTOR_BLOCKED;
            if (op == ACTOR_TELEPORT)
                ov010_FLDMMDL_InitGridPosition(m, x, ov010_FLDMMDL_GetGridNowY(m), z, dir);
            else {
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
