#include "battle_profile.h"
#include "mod_scene.h"
#include <stdio.h>

BwBattleState bw_battle;
BwBattleProfile bw_battle_profile;

static int named_duel;

void bw_trio_choice(int id, int slot, int species, int move, int target)
{
    fprintf(stderr, "trio: %s slot=%d species=%d move=%d target=%d\n",
            id == 1 ? "player" : id == 0 ? "Red" : "Blue", slot, species, move, target);
}

int bw_duel_named_opponent(int client)
{
    return (named_duel || bw_battle.rivalTriple) && client == 1;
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
#include "trainer_class.h"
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

static u8 *trainer_lines(u32 bank, u32 index, const char **text, u32 count, u32 limit, u32 *size)
{
    u32 len;
    u8 *base = trainer_member("a/0/0/2", bank, 0, &len), *built = NULL;
    if (!base) return NULL;
    /* Refuse inconsistent archives instead of overwriting an existing line. */
    if (len < 4 || (u32)(base[2] | base[3] << 8) != index) goto done;
    u16 units[4][128];
    BwMsgLine entries[4];
    for (u32 i = 0; i < count; i++) {
        u32 n = bw_mod_message_encode(text[i], units[i], limit);
        if (!n) goto done;
        entries[i] = (BwMsgLine){index+i, units[i], n};
    }
    BwMsgLines lines = { entries, count, count };
    const BwMsgLines *mods[] = { &lines };
    bw_msg_merge(base, len, mods, 1, &built, size);
done:
    free(base);
    return built;
}

static int append_trainer(const char *root, const char *name, const u8 record[20],
                          const void *party, u32 party_size, const char *lines[4], u16 seed, const BwLuaTrainer *t)
{
    BwArcFile arc;
    if (bw_arc_open(&arc, "a/0/9/2")) return 0;
    u32 id = arc.count;
    bw_arc_close(&arc);
    if (id < 1 || id >= BW_TRAINER_CAP || bw_arc_open(&arc, "a/0/9/3")) return 0;
    u32 parties = arc.count;
    bw_arc_close(&arc);
    if (id != parties) return 0;

    /* Each (trainer, kind) pair has one line at the same ordinal in bank 189. */
    u32 pos = 0, size = 0, names_size = 0, speech_size = 0, count = 0;
    u8 *offsets = trainer_member("a/0/9/1", 0, 2, &size);
    u8 *pairs = trainer_member("a/0/9/0", 0, 16, &pos);
    u8 *names = NULL, *speech = NULL;
    const char *text[4];
    int result = 0;
    if (!offsets || !pairs || size != id*2 || pos%4 || pos > 65535-16) goto done;
    offsets[size] = (u8)pos;
    offsets[size+1] = (u8)(pos >> 8);
    for (u32 i = 0; i < 4; i++) {
        if (!lines[i] || !*lines[i]) continue;
        u8 *pair = pairs + pos + count*4;
        pair[0] = (u8)id;
        pair[1] = (u8)(id >> 8);
        pair[2] = bw_trainer_speech_kinds[i];
        pair[3] = 0;
        text[count++] = lines[i];
    }
    names = trainer_lines(190, id, &name, 1, 15, &names_size);
    speech = trainer_lines(189, pos/4, text, count, 127, &speech_size);
    if (!names || !speech) goto done;
    const BwVfsMember members[] = {
        {"a/0/0/2", 190, names, names_size},
        {"a/0/0/2", 189, speech, speech_size},
        {"a/0/9/0", 0, pairs, pos+4*count},
        {"a/0/9/1", 0, offsets, size+2},
        {"a/0/9/3", id, party, party_size},
        {"a/0/9/2", id, record, 20},
    };
    u32 trained = 0;
    for (u32 i = 0; t && i < t->count; i++) {
        if (!t->training[i].enabled) continue;
        if (t->training[i].nature > 24 || t->training[i].shiny > 1) goto done;
        for (u32 j = 0; j < 6; j++) if (t->training[i].ivs[j] > 31) goto done;
        trained++;
    }
    if (!bw_trmons_reserve(trained)) goto done;
    if (bw_vfs_mem_set_many(root, members, sizeof members / sizeof members[0])) goto done;
    bw_trainer_set_seed_id(id, seed);
    for (u32 i = 0; t && i < t->count; i++) {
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

static int lua_define_trainer(const char *root, const BwLuaTrainer *t, s64 format)
{
    if ((u64)format > 1 || (format && t->count < 2) || !root || !*root || !t->count || t->count > 6 || !t->type || !bw_trainer_class_valid(t->type) ||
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
    if (!t->defeat[0]) return 0;
    const char *lines[] = {NULL, NULL, NULL, t->defeat};
    return append_trainer(root, t->name, record, party, t->count*sizeof(party[0]), lines, 0, t);
}

static int lua_copy_trainer(const char *root, const BwLuaTrainerCopy *t)
{
    if (!root || !*root || !t->source || !t->count || t->count > 6 ||
        !t->name[0] || t->name[sizeof(t->name)-1] || !t->lines[3][0]) return 0;
    const char *lines[4];
    for (u32 i = 0; i < 4; i++) {
        if (t->lines[i][sizeof(t->lines[i])-1]) return 0;
        lines[i] = t->lines[i];
    }
    u32 size;
    u8 *record = trainer_member("a/0/9/2", t->source, 0, &size);
    u8 *source = NULL, party[6*18];
    int result = 0;
    if (!record || size != 20 || record[0] > 3 || record[2] > 1 ||
        record[2] >= t->count || record[3] > 6) goto done;
    if (t->type) record[1] = t->type;
    if (!bw_trainer_class_valid(record[1])) goto done;
    /* Copy whole slots so difficulty, ability flags, held items and move
     * layout survive even when a scene supplies its own battle.trainer_mon. */
    const u32 stride[] = {8, 16, 10, 18};
    u32 width = stride[record[0]];
    source = trainer_member("a/0/9/3", t->source, 0, &size);
    if (!source || size != width * record[3]) goto done;
    for (u32 i = 0; i < t->count; i++) {
        if (!t->slots[i] || t->slots[i] > record[3]) goto done;
        memcpy(party + i*width, source + (t->slots[i]-1)*width, width);
    }
    record[3] = t->count;
    result = append_trainer(root, t->name, record, party, width*t->count, lines,
                            t->seed ? t->seed : t->source, NULL);
done:
    free(source);
    free(record);
    return result;
}
static int queue_duel(u16 id, const char *name, u8 type, u16 music, const BwRivalDuel *team);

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
                (r->args[1] & 255) < 1 || (r->args[1] & 255) > 100)
                return 0;
            r->result = bw_lua_wild_battle((u16)r->args[0], (u8)r->args[1], r->args[3], r->args[2] ? &profile : NULL,
                                           (u64)r->args[1] >> WILD_FORM << WILD_FORM);
        }
        if (r->result && bw_battle.active) bw_battle.owner = slot + 1u;
        return 1;
    }
    case LUA_COPY_TRAINER: {
        BwLuaTrainerCopy trainer;
        if (!bytes || r->args[0] != sizeof trainer) return 0;
        memcpy(&trainer, bytes, sizeof trainer);
        r->result = lua_copy_trainer(root, &trainer);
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
        if (bytes && r->args[0] == sizeof(BwRivalDuel)) {
            BwRivalDuel duel;
            memcpy(&duel, bytes, sizeof duel);
            if (!duel.name[0] || duel.name[48] || r->args[1] < 1 || r->args[1] > 65535) return 0;
            for (int i = 0; i < 2; i++) {
                const BwRivalMon *m = &duel.allies[i];
                if (!m->species || m->species > bw_limit_get(BW_PORT_LIMIT_SPECIES_LAST) ||
                    !m->level || m->level > 100) return 0;
                for (int j = 0; j < 4; j++)
                    if (!m->moves[j] || m->moves[j] > bw_limit_get(BW_PORT_LIMIT_MOVE_LAST)) return 0;
            }
            for (int i = 0; i < 5; i++) if (duel.vs.label[i][32]) return 0;
            r->result = queue_duel(r->args[1], duel.name, r->args[2], r->args[3], &duel);
            return 1;
        }
        if (!bytes || r->args[0] < 2 || r->args[0] > 49 || bytes[r->args[0] - 1] ||
            r->args[1] < 1 || r->args[1] > 65535 || !bw_trainer_class_valid((u8)r->args[2])) return 0;
        r->result = bw_lua_trainer_duel((u16)r->args[1], bytes, (u8)r->args[2], (u16)r->args[3]);
        return 1;
    default: return 0;
    }
}

extern struct GameEvent *ov010_EVENT_BATTLE_CreateEncounterTask(
    struct GameSystem *, struct FieldMap *, int, int, int, int, int) __attribute__((weak));
extern void *GAME_EVENT_GetWork(struct GameEvent *) __attribute__((weak));
extern u8 *NNS_SndArcGetSeqParam(int) __attribute__((weak));
extern void bw_lua_trainer_setup(void *setup, const char *name, u8 type, u16 music);

extern struct FieldEncount *ov021_FIELDMAP_GetEncount(struct FieldMap *) __attribute__((weak));
extern struct GameEvent *ov021_FIELD_ENCOUNT_StartScriptedWild(
    struct FieldEncount *, u16, u8, u32) __attribute__((weak));

extern struct GameEvent *ov010_EVENT_BATTLE_CreateCatchTutorial(
    struct GameSystem *, struct FieldMap *, u16) __attribute__((weak));

/* The trainer rig expects a compressed 256x128 bitmap and one 16-color palette.
 * Reject missing or incompatible overrides before the battle owns the field. */
static int valid_trainer_skin(u8 slot, int *fullRig)
{
    u32 total, len;
    const u8 *data;
    u8 *img = bw_vfs_archive_copy("a/0/7/3", &total);
    int ok = img && !bw_narc_member(img, total, slot*8+1, &data, &len) &&
             len > 4 && !memcmp(data, "\x11\x40\x40\x00", 4) &&
             !bw_narc_member(img, total, slot*8+7, &data, &len) &&
             len == 72 && !memcmp(data, "RLCN", 4);
    /* An appended outfit can provide its own complete animation. Older
     * texture-only outfits keep the tutorial's original throwing motion. */
    *fullRig = ok;
    for (unsigned i = 2; i <= 6 && *fullRig; ++i) {
        if (bw_narc_member(img, total, slot*8+i, &data, &len) || len < 12)
            *fullRig = 0;
    }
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

struct BattleSetupParam;
extern void *BTL_SETUP_GetParty(struct BattleSetupParam *, int) __attribute__((weak));
extern struct PokemonParam *POKEPARTY_GetMember(struct Party *, u32) __attribute__((weak));
extern u32 POKE_TOOL_GetPartyValue(struct PokemonParam *, u32, uintptr_t) __attribute__((weak));
extern void POKE_TOOL_SetPartyValue(struct PokemonParam *, u32, uintptr_t) __attribute__((weak));
extern void POKE_TOOL_RecalcParam(struct PokemonParam *) __attribute__((weak));
extern void POKE_TOOL_SetupPartyParamEx(struct PokemonParam *, u16, u16, u64, u32, u64) __attribute__((weak));
extern u32 POKE_TOOL_GetPersonalParam(u16, u16, u32) __attribute__((weak));
int bw_wild_ability(u16 species, u16 form, int slot);

static u64 wild_wish;

static u32 wild_flags(void)
{
    enum { SHINY = 2 };
    return wild_wish >> WILD_SHINY & 1 ? SHINY : 0;
}

/* The personality also orders and scrambles the Pokemon's data, so a new one
 * means building it again. Everything the encounter had rolled is kept. */
static void set_personality(struct PokemonParam *mon, u32 personality)
{
    enum { OT_ID = 0x07, OT_NAME = 0x8e };
    /* Held item, the six IVs, nature, trainer's sex. */
    static const u8 fields[] = {0x06, 0x46, 0x47, 0x48, 0x49, 0x4a, 0x4b, 0x70, 0x9a};
    u32 kept[sizeof fields];
    u16 name[12] = {0};
    for (unsigned i = 0; i < sizeof fields; i++) kept[i] = POKE_TOOL_GetPartyValue(mon, fields[i], 0);
    u32 trainer = POKE_TOOL_GetPartyValue(mon, OT_ID, 0);
    POKE_TOOL_GetPartyValue(mon, OT_NAME, (uintptr_t)name);
    POKE_TOOL_SetupPartyParamEx(mon, (u16)bw_battle.species, bw_battle.level, trainer, 0, personality);
    for (unsigned i = 0; i < sizeof fields; i++) POKE_TOOL_SetPartyValue(mon, fields[i], kept[i]);
    POKE_TOOL_SetPartyValue(mon, OT_NAME, (uintptr_t)name);
}

/* Finish the Pokemon the game built. The regular ability follows bit 16 of
 * the personality, so an evolution keeps the slot shown to the player. That
 * bit moves the shiny value within its group of eight only. */
static void apply_wild_wish(void *setup)
{
    enum { PERSONALITY = 0x00, ABILITY = 0x0a, FORM = 0x6f, HIDDEN = 0x71, HP = 0xa0, MAX_HP = 0xa1,
           FORM_COUNT = 32, RANDOM_FORM = 31 };
    /* HP, Attack, Defense, Sp. Atk, Sp. Def, Speed, as in trainer parties. */
    static const u8 ivs[6] = {0x46, 0x47, 0x48, 0x4a, 0x4b, 0x49};
    if (!wild_wish || !setup || !BTL_SETUP_GetParty || !POKEPARTY_GetMember || !POKE_TOOL_GetPartyValue ||
        !POKE_TOOL_SetPartyValue || !POKE_TOOL_RecalcParam || !POKE_TOOL_SetupPartyParamEx) return;
    struct Party *party = BTL_SETUP_GetParty(setup, 1);
    struct PokemonParam *mon = party ? POKEPARTY_GetMember(party, 0) : NULL;
    if (!mon) return;
    u16 form = (u16)(wild_wish >> WILD_FORM & 255);
    int slot = (int)(wild_wish >> WILD_ABILITY & 3);
    if (form == RANDOM_FORM) {
        /* As in an encounter table: any of the species' forms. */
        u32 count = POKE_TOOL_GetPersonalParam ? POKE_TOOL_GetPersonalParam((u16)bw_battle.species, 0, FORM_COUNT) : 0;
        form = count ? (u16)(POKE_TOOL_GetPartyValue(mon, PERSONALITY, 0) % count) : 0;
    }
    if (slot || form) {
        u32 personality = POKE_TOOL_GetPartyValue(mon, PERSONALITY, 0);
        if (!slot) slot = 1 + (int)(personality >> 16 & 1);
        int ability = bw_wild_ability(bw_battle.species, form, slot);
        if (!ability) ability = bw_wild_ability(bw_battle.species, form, slot = 1);
        if (slot < 3 && (personality >> 16 & 1) != (u32)(slot - 1))
            set_personality(mon, personality ^ 0x10000u);
        if (ability) POKE_TOOL_SetPartyValue(mon, ABILITY, (u32)ability);
        POKE_TOOL_SetPartyValue(mon, HIDDEN, slot == 3);
        if (form) POKE_TOOL_SetPartyValue(mon, FORM, form);
    }
    if (wild_wish >> WILD_HAS_IVS & 1)
        for (int i = 0; i < 6; i++)
            POKE_TOOL_SetPartyValue(mon, ivs[i], (u32)(wild_wish >> (WILD_IVS + 5*i) & 31));
    POKE_TOOL_RecalcParam(mon);
    POKE_TOOL_SetPartyValue(mon, HP, POKE_TOOL_GetPartyValue(mon, MAX_HP, 0));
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
        ev = ov021_FIELD_ENCOUNT_StartScriptedWild(encount, bw_battle.species, bw_battle.level, wild_flags());
        if (ev) {
            /* The native event handles fade-in and whiteout without a field script. */
            struct ScriptedBattleArgs { void *gameSystem, *setup; u32 returnImmediately, effectId; };
            struct ScriptedBattleArgs *args = GAME_EVENT_GetWork(ev);
            args->returnImmediately = 0;
            apply_wild_wish(args->setup);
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

int bw_lua_wild_battle(u16 species, u8 level, u16 music, const BwBattleProfile *profile, u64 traits)
{
    if (music && (music < 1000 || music >= 1300 || !NNS_SndArcGetCurrent ||
                  !NNS_SndArcGetCurrent() || !NNS_SndArcGetSeqInfo || !NNS_SndArcGetSeqInfo(music))) return 0;
    int fullRig = 0;
    if (profile && profile->demo && (!ov010_EVENT_BATTLE_CreateCatchTutorial ||
        (profile->instructor && !valid_trainer_skin(profile->instructor, &fullRig)))) return 0;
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
    bw_battle_profile.instructorRig = fullRig;
    bw_battle.species = species;
    bw_battle.level = level;
    bw_battle.music = music;
    wild_wish = traits;
    GAMESYSTEM_SetEvent(gs, ev);
    return 1;
}

/* Optional mod music may be absent. Keep the native battle track in that case. */
static u16 duel_music(u16 seq)
{
    if (seq < 1000 || (seq >= 1300 && seq < 2076) || !NNS_SndArcGetCurrent ||
        !NNS_SndArcGetCurrent() || !NNS_SndArcGetSeqInfo || !NNS_SndArcGetSeqInfo(seq)) return 0;
    if (seq >= 2076) {
        const u8 *param = NNS_SndArcGetSeqParam ? NNS_SndArcGetSeqParam(seq) : NULL;
        if (!param || param[5] != 0) return 0;
    }
    return seq;
}

/* Start on the game's next turn so battle.start and battle.trainer_mon
 * can call the Lua mod that requested the battle without re-entering it. */
struct DuelRequest { u16 id, music; u8 type, format; char name[49]; BwRivalMon allies[2]; BwVsNames vs; };

static int run_duel(struct GameEvent *parent, int *step, void *work)
{
    const struct DuelRequest *duel = work;
    if (*step) {
        if (duel->format == 2) {
            bw_battle.rivalTriple = bw_battle.vsFrame = bw_battle.vsHold = 0;
            bw_battle.vs = (BwVsNames){0};
            memset(bw_battle.allies, 0, sizeof bw_battle.allies);
        }
        named_duel = 0;
        bw_trainer_class_versus(0);
        return 1;
    }
    struct GameSystem *gs = GAME_EVENT_GetGameSystem(parent);
    /* Encounter option 1 skips whiteout. Without a parent field script,
     * BattleTask must also run its own fade-in after reopening the field. */
    struct GameEvent *ev = ov010_EVENT_BATTLE_CreateEncounterTask(
        gs, GAMESYSTEM_GetFieldMap(gs), duel->format, 0, duel->id, duel->format == 1 ? duel->id : 0, 1);
    if (!ev) return 1;
    struct DuelTask { void *system, *data, *setup, *procData, *procSetup; u32 scripted; };
    struct DuelTask *task = GAME_EVENT_GetWork(ev);
    task->scripted = 0;
    bw_lua_trainer_setup(task->setup, duel->name, duel->type, duel->music);
    if (duel->format == 2) {
        memcpy(bw_battle.allies, duel->allies, sizeof duel->allies);
        bw_battle.vs = duel->vs;
        bw_battle.vsFrame = bw_battle.vsHold = 0;
        bw_battle.rivalTriple = 1;
    }
    named_duel = 1;
    bw_trainer_class_versus(duel->type);
    GAME_EVENT_CallEvent(parent, ev);
    *step = 1;
    return 0;
}

int bw_lua_trainer_duel(u16 id, const char *name, u8 type, u16 music)
{
    return queue_duel(id, name, type, music, NULL);
}

static int queue_duel(u16 id, const char *name, u8 type, u16 music, const BwRivalDuel *team)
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
    if (team) {
        struct Party *party = bw_scene_party();
        if (row[2] || row[3] != 3 || !party || !POKEPARTY_GetBattleReadyCount ||
            !POKEPARTY_GetBattleReadyCount(party)) return 0;
    } else if (row[2]) {
        struct Party *party = bw_scene_party();
        if (!party || !POKEPARTY_GetBattleReadyCount || POKEPARTY_GetBattleReadyCount(party) < 2) return 0;
    }

    struct GameEvent *ev = GAME_EVENT_Create(gs, NULL, run_duel, sizeof(struct DuelRequest));
    if (!ev) return 0;
    struct DuelRequest *duel = GAME_EVENT_GetWork(ev);
    duel->id = id;
    duel->music = duel_music(music);
    duel->format = team ? 2 : row[2];
    if (team) {
        memcpy(duel->allies, team->allies, sizeof duel->allies);
        duel->vs = team->vs;
    }
    duel->type = type ? type : row[1];
    memcpy(duel->name, name, strlen(name) + 1);
    GAMESYSTEM_SetEvent(gs, ev);
    return 1;
}

#endif
