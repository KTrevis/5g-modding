#include "battle_profile.h"
#include "mod_scene.h"

BwBattleState bw_battle;
BwBattleProfile bw_battle_profile;

static int named_duel;

int bw_duel_named_opponent(int client)
{
    return named_duel && client == 1;
}
void bw_battle_profile_clear(void)
{
    bw_battle = (BwBattleState){0};
    bw_battle_profile = (BwBattleProfile){0};
}

void bw_battle_service_reset(void)
{
    bw_battle_profile_clear();
    named_duel = 0;
}

#ifdef EIDOS_LUA
#include "bw_limits.h"
#include "trainer_mons.h"
#include "mod_domains.h"
#include "mod_message.h"
#include "mod_state.h"
#include "port.h"
#include "vfs.h"
#include "vfs_msg.h"
#include <stdlib.h>
#include <string.h>

/* A scripted battle needs its own native record before the field
 * chooses the intro. Append to this mod's in-memory VFS layer only. */

static u8 *trainer_member(const char *path, u32 index, u32 extra, u32 *size)
{
    BwArcFile arc;
    if (bw_arc_open(&arc, path)) return NULL;
    long n = bw_arc_member_size(&arc, index);
    u8 *buf = n > 0 && n <= 1024 * 1024 ? malloc(n + extra) : NULL;
    if (buf && bw_arc_read_member(&arc, index, buf, n) != n) {
        free(buf);
        buf = NULL;
    }
    bw_arc_close(&arc);
    if (buf) *size = (u32)n;
    return buf;
}

static u8 *trainer_line(u32 bank, u32 index, const char *text, u32 limit, u32 *size)
{
    u32 len;
    u8 *base = trainer_member("a/0/0/2", bank, 0, &len), *built = NULL;
    if (!base) return NULL;
    u16 units[128];
    BwMsgLine line = { index, units, bw_mod_message_encode(text, units, limit) };
    BwMsgLines lines = { &line, 1, 1 };
    const BwMsgLines *mods[] = { &lines };
    if (line.len) bw_msg_merge(base, len, mods, 1, &built, size);
    free(base);
    return built;
}

static int lua_define_trainer(const char *root, const BwLuaTrainer *t, s64 format)
{
    if ((u64)format > 1 || (format && t->count < 2) || !root || !*root || !t->count || t->count > 6 || !t->type || t->type > 104 ||
        t->name[sizeof(t->name)-1] || t->defeat[sizeof(t->defeat)-1] || t->ai > 7)
        return 0;
    /* TR_TOOL_BuildParty type 1, with four move slots. Keep ability IDs
     * in the Lua battle event, the native field encodes slots instead. */
    u8 record[20] = {1, t->type, (u8)format, t->count, [12] = t->ai, [17] = t->rate};
    u16 party[6][8] = {{0}};
    for (u32 i = 0; i < t->count; i++) {
        const u16 *mon = t->party[i];
        if (!mon[0] || mon[0] > bw_limit_get(BW_PORT_LIMIT_SPECIES_LAST) ||
            !mon[1] || mon[1] > 100 || !mon[2]) return 0;
        party[i][1] = mon[1];
        party[i][2] = mon[0];
        for (u32 k = 0; k < 4; k++) {
            if (mon[k+2] > bw_limit_get(BW_PORT_LIMIT_MOVE_LAST)) return 0;
            party[i][4+k] = mon[k+2];
        }
    }
    BwArcFile arc;
    if (bw_arc_open(&arc, "a/0/9/2")) return 0;
    u32 id = arc.count;
    bw_arc_close(&arc);
    if (id < 1 || id >= 1300 || bw_arc_open(&arc, "a/0/9/3")) return 0;
    u32 parties = arc.count;
    bw_arc_close(&arc);
    if (id != parties) return 0;

    /* Native trainer speech uses byte offsets into (trainer, kind) pairs.
     * Each pair's ordinal is its line in bank 189. Preserve all old rows. */
    u32 pos = 0, size = 0, names_size = 0, speech_size = 0;
    u8 *offsets = trainer_member("a/0/9/1", 0, 2, &size);
    u8 *pairs = trainer_member("a/0/9/0", 0, 4, &pos);
    u8 *names = NULL, *speech = NULL;
    int result = 0;
    if (!offsets || !pairs || size != id*2 || pos%4 || pos > 65531) goto done;
    offsets[size] = (u8)pos;
    offsets[size+1] = (u8)(pos >> 8);
    pairs[pos] = (u8)id;
    pairs[pos+1] = (u8)(id >> 8);
    pairs[pos+2] = 1; /* defeat */
    pairs[pos+3] = 0;
    names = trainer_line(190, id, t->name, 15, &names_size);
    speech = trainer_line(189, pos/4, t->defeat, 127, &speech_size);
    if (!names || !speech) goto done;
    const BwVfsMember members[] = {
        {"a/0/0/2", 190, names, names_size},
        {"a/0/0/2", 189, speech, speech_size},
        {"a/0/9/0", 0, pairs, pos+4},
        {"a/0/9/1", 0, offsets, size+2},
        {"a/0/9/3", id, party, t->count*sizeof(party[0])},
        {"a/0/9/2", id, record, sizeof record},
    };
    u32 trained = 0;
    for (u32 i = 0; i < t->count; i++) {
        if (!t->training[i].enabled) continue;
        if (t->training[i].nature > 24 || t->training[i].shiny > 1) goto done;
        for (u32 j = 0; j < 6; j++) if (t->training[i].ivs[j] > 31) goto done;
        trained++;
    }
    if (!bw_trmons_reserve(trained)) goto done;
    if (bw_vfs_mem_set_many(root, members, sizeof members / sizeof members[0])) goto done;
    for (u32 i = 0; i < t->count; i++) {
        if (!t->training[i].enabled) continue;
        BwTrMon m = {.trainer = id, .slot = i, .nature = t->training[i].nature,
            .friendship = t->training[i].friendship, .shiny = t->training[i].shiny,
            .has = BW_TRMON_HAS_IVS | BW_TRMON_HAS_EVS | BW_TRMON_HAS_NATURE |
                   BW_TRMON_HAS_FRIENDSHIP | BW_TRMON_HAS_SHINY};
        memcpy(m.ivs, t->training[i].ivs, sizeof m.ivs);
        memcpy(m.evs, t->training[i].evs, sizeof m.evs);
        bw_trmons_set(m);
    }
    bw_vfs_flush_path("a/0/0/2");
    bw_vfs_flush_path("a/0/9/0");
    bw_vfs_flush_path("a/0/9/1");
    bw_vfs_flush_path("a/0/9/2");
    bw_vfs_flush_path("a/0/9/3");
    result = (int)id;
done:
    free(offsets);
    free(pairs);
    free(names);
    free(speech);
    return result;
}

int bw_service_battle(u32 slot, const char *root, int id, BwLuaRequest *r, char *bytes)
{
    switch (id) {
    case LUA_BATTLE_TURN: {
        if (!bw_battle.active || bw_battle.ready || bw_battle.owner != slot + 1u) return 0;
        r->result = bw_battle.choice;
        if (!r->args[0] || r->args[0] != bw_battle.choice) return 1; /* poll or stale response */
        const BwBattleCommand *command = bw_scripted_command(bw_battle.choice);
        bw_battle.caught = r->args[1] != 0;
        bw_battle.shakes = r->args[2];
        bw_battle.flee = r->escape == BW_OPPONENT_LEAVES;
        bw_battle.mood = r->args[3];
        bw_battle.stock = r->stock;
        bw_battle.turn = (BwScriptedTurn){r->ball, r->escape};
        bw_battle.reacting = command && command->icon;
        bw_battle.delay = bw_battle.reacting ? bw_battle_profile.throwFrames : 0;
        bw_battle.ready = 1;
        return 1;
    }
    case LUA_ATTACH_BATTLE:
    case LUA_WILD_BATTLE: {
        /* The shared byte buffer may be unaligned and is reused on re-entry. */
        BwBattleProfile profile;
        if (r->args[2]) {
            if (!bytes || r->args[2] != sizeof profile) return 0;
            memcpy(&profile, bytes, sizeof profile);
        }
        if (id == LUA_ATTACH_BATTLE) {
            r->result = r->args[2] && bw_lua_attach_battle(&profile);
        } else {
            if (r->args[0] < 1 || r->args[0] > bw_limit_get(BW_PORT_LIMIT_SPECIES_LAST) ||
                r->args[1] < 1 || r->args[1] > 100)
                return 0;
            r->result = bw_lua_wild_battle((u16)r->args[0], (u8)r->args[1], r->args[3], r->args[2] ? &profile : NULL);
        }
        if (r->result && bw_battle.active) bw_battle.owner = slot + 1u;
        return 1;
    }
    case LUA_DEFINE_TRAINER: {
        BwLuaTrainer trainer;
        if (!bytes || r->args[0] != sizeof trainer) return 0;
        memcpy(&trainer, bytes, sizeof trainer);
        r->result = lua_define_trainer(root, &trainer, r->args[2]);
        return 1;
    }
    case LUA_TRAINER_DUEL:
        if (!bytes || r->args[0] < 2 || r->args[0] > 49 || bytes[r->args[0] - 1] ||
            r->args[1] < 1 || r->args[1] > 65535) return 0;
        r->result = bw_lua_trainer_duel((u16)r->args[1], bytes, (u8)r->args[2]);
        return 1;
    default: return 0;
    }
}

extern struct GameEvent *ov010_EVENT_BATTLE_CreateEncounterTask(
    struct GameSystem *, struct FieldMap *, int, int, int, int, int) __attribute__((weak));
extern void *GAME_EVENT_GetWork(struct GameEvent *) __attribute__((weak));
extern void bw_lua_trainer_name(void *setup, const char *name, u8 type);

extern struct FieldEncount *ov021_FIELDMAP_GetEncount(struct FieldMap *) __attribute__((weak));
extern struct GameEvent *ov021_FIELD_ENCOUNT_StartScriptedWild(
    struct FieldEncount *, u16, u8, u32) __attribute__((weak));

extern struct GameEvent *ov010_EVENT_BATTLE_CreateCatchTutorial(
    struct GameSystem *, struct FieldMap *, u16) __attribute__((weak));

/* The trainer rig expects a compressed 256x128 bitmap and one 16-color palette.
 * Reject missing or incompatible overrides before the battle owns the field. */
static int valid_trainer_skin(u8 slot)
{
    u32 total, len;
    const u8 *data;
    u8 *img = bw_vfs_archive_copy("a/0/7/3", &total);
    int ok = img && !bw_narc_member(img, total, slot*8+1, &data, &len) &&
             len > 4 && !memcmp(data, "\x11\x40\x40\x00", 4) &&
             !bw_narc_member(img, total, slot*8+7, &data, &len) &&
             len == 72 && !memcmp(data, "RLCN", 4);
    free(img);
    return ok;
}

/* The campaign owns all scripted commands, messages and decisions.
 * Copy the validated profile before the native field task yields. */
static void set_battle_profile(const BwBattleProfile *profile)
{
    bw_battle_profile_clear();
    if (!profile) return;
    const u32 lastItem = bw_limit_get(BW_PORT_LIMIT_ITEM_LAST);
    bw_battle_profile = *profile;
    for (int i = 0; i < BW_BATTLE_COMMANDS; ++i) {
        BwBattleCommand *command = &bw_battle_profile.commands[i];
        if ((u32)command->icon > lastItem) command->icon = 0;
    }
    bw_battle.active = profile->interactive;
    bw_battle.stock = profile->stockCount;
    if (profile->trainer && !profile->demo && GAME_DATA_GetMyStatus && MYSTATUS_GetSex) {
        struct MyStatus *status = GAME_DATA_GetMyStatus(bw_mod_state_game_data());
        bw_battle.body = status && MYSTATUS_GetSex(status) == 1;
    }
}

int bw_lua_attach_battle(const BwBattleProfile *profile)
{
    if (!profile || profile->demo || bw_battle.attached || bw_battle.species) return 0;
    set_battle_profile(profile);
    bw_battle.attached = 1;
    return 1;
}

/* Defer setup so encounter.static and battle.start reach the requesting mod. */
static int run_wild_battle(struct GameEvent *parent, int *step, void *work)
{
    (void)work;
    if (*step) goto finished;
    struct GameSystem *gs = GAME_EVENT_GetGameSystem(parent);
    struct FieldMap *map = GAMESYSTEM_GetFieldMap(gs);
    struct FieldEncount *encount = map ? ov021_FIELDMAP_GetEncount(map) : NULL;
    if (!encount) goto finished;
    struct GameEvent *ev;
    if (bw_battle_profile.demo) {
        ev = ov010_EVENT_BATTLE_CreateCatchTutorial(gs, map, 4);
    } else {
        ev = ov021_FIELD_ENCOUNT_StartScriptedWild(encount, bw_battle.species, bw_battle.level, 0);
        if (ev) {
            /* The native event handles fade-in and whiteout without a field script. */
            struct ScriptedBattleArgs { void *gameSystem, *setup; u32 returnImmediately, effectId; };
            struct ScriptedBattleArgs *args = GAME_EVENT_GetWork(ev);
            args->returnImmediately = 0;
        }
    }
    if (!ev) goto finished;
    GAME_EVENT_CallEvent(parent, ev);
    *step = 1;
    return 0;
finished:
    bw_battle_profile_clear();
    return 1;
}

int bw_lua_wild_battle(u16 species, u8 level, u16 music, const BwBattleProfile *profile)
{
    if (music && (music < 1000 || music >= 1300 || !NNS_SndArcGetCurrent ||
                  !NNS_SndArcGetCurrent() || !NNS_SndArcGetSeqInfo || !NNS_SndArcGetSeqInfo(music))) return 0;
    if (profile && profile->demo && (!ov010_EVENT_BATTLE_CreateCatchTutorial ||
        (profile->instructor && !valid_trainer_skin(profile->instructor)))) return 0;
    struct GameSystem *gs = bw_scene_field();
    if (!gs || !ov021_FIELDMAP_GetEncount || !ov021_FIELD_ENCOUNT_StartScriptedWild ||
        !POKEPARTY_GetBattleReadyCount || !GAME_EVENT_GetGameSystem || !GAME_EVENT_GetWork ||
        !GAME_EVENT_Create || !GAME_EVENT_CallEvent) return 0;
    struct FieldMap *map = GAMESYSTEM_GetFieldMap(gs);
    struct Party *party = bw_scene_party();
    if (!map || !ov021_FIELDMAP_GetEncount(map) || !party || !POKEPARTY_GetBattleReadyCount(party))
        return 0;
    struct GameEvent *ev = GAME_EVENT_Create(gs, NULL, run_wild_battle, 4);
    if (!ev) return 0;
    set_battle_profile(profile);
    bw_battle.species = species;
    bw_battle.level = level;
    bw_battle.music = music;
    GAMESYSTEM_SetEvent(gs, ev);
    return 1;
}

/* Start on the game's next turn so battle.start and battle.trainer_mon
 * can call the Lua mod that requested the battle without re-entering it. */
struct DuelRequest { u16 id; u8 type, format; char name[49]; };

static int run_duel(struct GameEvent *parent, int *step, void *work)
{
    if (*step) {
        named_duel = 0;
        return 1;
    }
    const struct DuelRequest *duel = work;
    struct GameSystem *gs = GAME_EVENT_GetGameSystem(parent);
    /* Encounter option 1 skips whiteout. Without a parent field script,
     * BattleTask must also run its own fade-in after reopening the field. */
    struct GameEvent *ev = ov010_EVENT_BATTLE_CreateEncounterTask(
        gs, GAMESYSTEM_GetFieldMap(gs), duel->format, 0, duel->id, duel->format ? duel->id : 0, 1);
    if (!ev) return 1;
    struct DuelTask { void *system, *data, *setup, *procData, *procSetup; u32 scripted; };
    struct DuelTask *task = GAME_EVENT_GetWork(ev);
    task->scripted = 0;
    bw_lua_trainer_name(task->setup, duel->name, duel->type);
    named_duel = 1;
    GAME_EVENT_CallEvent(parent, ev);
    *step = 1;
    return 0;
}

int bw_lua_trainer_duel(u16 id, const char *name, u8 type)
{
    struct GameSystem *gs = bw_scene_field();
    if (!gs || !bw_mod_state_table()->party_count() || !ov010_EVENT_BATTLE_CreateEncounterTask ||
        !GAME_EVENT_GetWork || !GAME_EVENT_Create || !GAME_EVENT_CallEvent) return 0;
    BwArcFile arc;
    u8 row[20];
    if (!id || bw_arc_open(&arc, "a/0/9/2") != 0) return 0;
    int valid = id < arc.count && bw_arc_read_member(&arc, id, row, sizeof row) == sizeof row &&
                row[2] <= 1 && row[3] > row[2] && row[3] <= 6;
    bw_arc_close(&arc);
    if (!valid) return 0;
    if (row[2]) {
        struct Party *party = bw_scene_party();
        if (!party || !POKEPARTY_GetBattleReadyCount || POKEPARTY_GetBattleReadyCount(party) < 2) return 0;
    }

    struct GameEvent *ev = GAME_EVENT_Create(gs, NULL, run_duel, sizeof(struct DuelRequest));
    if (!ev) return 0;
    struct DuelRequest *duel = GAME_EVENT_GetWork(ev);
    duel->id = id;
    duel->format = row[2];
    duel->type = type;
    memcpy(duel->name, name, strlen(name) + 1);
    GAMESYSTEM_SetEvent(gs, ev);
    return 1;
}

#endif
