/* Exercise the native request boundary directly, without the Lua VM. */
#include "mod_domains.h"
#include "input.h"
#include "dsmem.h"
#include "reward.h"
#include "mod_state.h"
#include "port.h"
#include "vfs.h"
#include "vfs_msg.h"
#include "trainer_mons.h"
extern void bw_battle_service_reset(void);
#include "battle_profile.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define CHECK(x) do { if (!(x)) { fprintf(stderr, "line %d: %s\n", __LINE__, #x); exit(1); } } while (0)

static void presentation(void)
{
    BwPresentationService a = {0}, b = {0};
    char view[] = "Title\0\0\0\0\0\0\0";
    BwLuaRequest r = {.args = {sizeof view}};
    CHECK(bw_service_presentation(&a, "a", LUA_PAUSE_VIEW, &r, view));
    CHECK(a.pause_view && !b.pause_view && !strcmp(a.pause_view, "Title"));
    view[0] = 'X';
    --r.args[0];
    CHECK(!bw_service_presentation(&a, "a", LUA_PAUSE_VIEW, &r, view));
    CHECK(!strcmp(a.pause_view, "Title"));
    r.args[0] = 0;
    CHECK(bw_service_presentation(&a, "a", LUA_PAUSE_VIEW, &r, NULL) && !a.pause_view);
    a.choice_ticket = 9;
    a.choice_result = 2;
    r.args[0] = 9;
    CHECK(!bw_service_presentation(&b, "b", LUA_TAKE_CHOICE, &r, NULL));
    CHECK(bw_service_presentation(&a, "a", LUA_TAKE_CHOICE, &r, NULL) && r.result == 2);
    CHECK(!bw_service_presentation(&a, "a", LUA_TAKE_CHOICE, &r, NULL));
}

static void field_and_regions(void)
{
    BwMapRegion map = {.count = 2, .badges = 7};
    BwFieldService field = {0};
    BwRegionService m = {.region_count = 1, .regions = &map};
    BwLuaRequest r = {.args = {1, 2}};
    CHECK(!bw_service_regions(&m, LUA_REGION_STATE, &r, NULL));
    r.args[0] = 0;
    CHECK(bw_service_regions(&m, LUA_REGION_STATE, &r, NULL) && r.result == 7);
    CHECK(!map.towns[0][3] && map.towns[1][3]);
    r.args[0] = sizeof map - 1;
    r.args[1] = 0;
    CHECK(!bw_service_regions(&m, LUA_MAP_REGIONS, &r, (char *)&map) && m.regions == &map);
    CHECK(!bw_service_field(&field, ".", LUA_REGION_STATE, &r, NULL));
    r.args[0] = 65535;
    CHECK(!bw_service_field(&field, ".", LUA_TELEPORT, &r, NULL));
    r.args[0] = 6;
    CHECK(!bw_service_field(&field, ".", LUA_FIELD_MOVE_CUTIN, &r, NULL));
}

static void battle(void)
{
    BwLuaRequest r = {.args = {2, 0, 1, 3}, .stock = 4, .ball = 5};
    bw_battle_profile.commandsEnabled = 1;
    bw_battle = (BwBattleState){.owner = 2, .active = 1, .choice = 2};
    CHECK(!bw_service_battle(0, ".", LUA_BATTLE_TURN, &r, NULL) && !bw_battle.ready);
    CHECK(bw_service_battle(1, ".", LUA_BATTLE_TURN, &r, NULL) && bw_battle.ready);
    CHECK(bw_battle.stock == 4 && bw_battle.turn.ball == 5 && bw_battle.mood == 3);
    CHECK(!bw_service_battle(1, ".", LUA_BATTLE_TURN, &r, NULL));
    bw_battle_service_reset();
    CHECK(!bw_battle.owner && !bw_scripted_turn());
    BwLuaTrainer t = {.count = 1, .type = 1};
    r = (BwLuaRequest){.args = {sizeof t, 0, 1}};
    CHECK(bw_service_battle(0, ".", LUA_DEFINE_TRAINER, &r, (char *)&t) && !r.result);
}

/* Stop at the native encounter creator. One trainer controls both sides
 * of the opposing party in a double battle, just as in the field script. */
struct GameSystem { u8 pad[32]; void *field; };
struct GameEvent { u64 work[40]; };
struct GameData;
struct FieldMap;
struct Party;
typedef int (*Proc)(struct GameEvent *, int *, void *);
extern void *bw_dsref__GameSystemGlobal;
static struct GameSystem stub, *gs = &stub;
static struct GameEvent request, *current;
static Proc run;
static int ready, calls;

struct GameEvent *GAMESYSTEM_GetEvent(const struct GameSystem *s) { CHECK(s == gs); return current; }
struct FieldMap *GAMESYSTEM_GetFieldMap(struct GameSystem *s) { return s->field; }
void *GAME_DATA_GetMyParty(const struct GameData *data) { return (void *)data; }
u32 POKEPARTY_GetCount(const struct Party *p) { CHECK(p); return 2; }
u32 POKEPARTY_GetBattleReadyCount(struct Party *p) { CHECK(p); return ready; }
struct GameEvent *GAME_EVENT_Create(struct GameSystem *s, struct GameEvent *parent, Proc proc, u32 size)
{
    CHECK(s == gs && !parent && size <= sizeof request.work);
    run = proc;
    return &request;
}
void *GAME_EVENT_GetWork(struct GameEvent *ev) { return ev->work; }
struct GameSystem *GAME_EVENT_GetGameSystem(struct GameEvent *ev) { CHECK(ev == &request); return gs; }
void GAMESYSTEM_SetEvent(struct GameSystem *s, struct GameEvent *ev) { CHECK(s == gs); current = ev; }
void GAME_EVENT_CallEvent(struct GameEvent *parent, struct GameEvent *ev) { (void)parent; (void)ev; CHECK(0); }
struct GameEvent *ov010_EVENT_BATTLE_CreateEncounterTask(struct GameSystem *s, struct FieldMap *map,
                                                        int format, int ally, int id, int second, int options)
{
    CHECK(s == gs && map == gs->field && !ally && options == 1);
    CHECK(format == calls && id == (format == 1 ? 2 : 1) && second == (format == 1 ? id : 0));
    ++calls;
    return NULL;
}

/* A reward owns at most one saved field track. Simulate an audio
 * backend that never reports the end of the sequence or transition. */
struct FieldSoundSystem { int busy, playing, depth, pushes, pops; };
static struct FieldSoundSystem audio;
struct FieldSoundSystem *GAME_DATA_GetBgmInfo(const struct GameData *data)
{
    CHECK(data == (const struct GameData *)gs);
    return &audio;
}
u32 FIELD_SOUND_SYSTEM_IsBusy(struct FieldSoundSystem *s) { return s->busy; }
int FIELD_SOUND_SYSTEM_GetPendingBgmStackDepth(struct FieldSoundSystem *s) { return s->depth; }
int GFL_USE_IsSeqPlaying(u32 id) { CHECK(id == 1303 || id == 1304); return audio.playing; }
void FIELD_SOUND_SYSTEM_PostRequest(struct FieldSoundSystem *s, u32 kind, u32 id, u16 out, u16 in)
{
    (void)out;
    (void)in;
    if (kind == 3) { CHECK(!s->depth); s->depth++; s->pushes++; }
    else if (kind == 4) { CHECK(s->depth); s->depth--; s->pops++; }
    else CHECK(kind == 7 && (id == 1303 || id == 1304));
}

static void reward_card(int kind, int busy, int playing, int depth)
{
    BwReward card = {.kind=kind, .title="Gift", .id=1, .jingle=kind == REWARD_POKEMON ? 1304 : 1303};
    audio = (struct FieldSoundSystem){.busy=busy, .playing=playing, .depth=depth};
    int step = 0;
    CHECK(bw_lua_show_reward((const char *)&card, offsetof(BwReward, pixels)) && current == &request);
    u32 start = bw_input_frame_number();
    while (!run(current, &step, request.work)) {
        if (bw_input_frame_number() - start >= 1800) {
            fprintf(stderr, "Expected reward to close before the scene timeout, got step %d, busy %d, playing %d, depth %d\n",
                    step, audio.busy, audio.playing, audio.depth);
            exit(1);
        }
        bw_input_frame();
    }
    CHECK(bw_input_frame_number() - start == (busy || playing ? 600u : 180u));
    CHECK(audio.depth == depth && audio.pushes == (!busy && !depth) && audio.pops == audio.pushes);
    current = NULL;
}

static void rewards(void)
{
    bw_ds_reset();
    bw_dsref__GameSystemGlobal = &gs;
    gs->field = gs;
    bw_mod_state_set_game_data(gs);
    bw_mod_state_set_field_player(gs);
    reward_card(REWARD_POKEMON, 0, 1, 0);
    reward_card(REWARD_ITEM, 1, 0, 0);
    reward_card(REWARD_POKEDEX, 0, 0, 1);
    reward_card(REWARD_ITEM, 0, 0, 0);
}

static void trainer_duel(void)
{
    /* A minimal NARC with one reserved row, a single and a double. */
    const u8 records[120] = {
        'N','A','R','C', 0xfe,0xff,0,1, 120,0,0,0, 16,0,2,0,
        'B','T','A','F', 36,0,0,0, 3,0,0,0,
        [32]=20, [36]=20, [40]=40, [44]=40, [48]=60,
        [52]='G','M','I','F',68,0,0,0, [83]=3, [102]=1, [103]=2
    };
    FILE *f = fopen("a/0/9/2", "wb");
    CHECK(f && fwrite(records, 1, sizeof records, f) == sizeof records && !fclose(f));
    bw_set_data_root(".");
    bw_dsref__GameSystemGlobal = &gs;
    gs->field = gs;
    bw_mod_state_set_game_data(gs);
    bw_mod_state_set_field_player(gs);
    int step = 0;
    ready = 1;
    CHECK(!bw_lua_trainer_duel(2, "Pair", 0, 0) && !current);
    CHECK(bw_lua_trainer_duel(1, "Solo", 0, 0) && current == &request);
    CHECK(run(current, &step, request.work) && calls == 1);
    current = NULL;
    ready = 2;
    CHECK(bw_lua_trainer_duel(2, "Pair", 0, 0) && current == &request);
    CHECK(run(current, &step, request.work) && calls == 2);
    current = NULL;
    BwRivalDuel trio = {.name = "Grunt", .allies = {{3,37,{345,188,202,36}}, {9,37,{352,58,44,401}}}};
    BwLuaRequest r = {.args = {sizeof trio, 1, 39}};
    ready = 0;
    CHECK(bw_service_battle(0, ".", LUA_TRAINER_DUEL, &r, (char *)&trio) && !r.result && !current);
    ready = 1;
    trio.vs.label[4][32] = 1;
    CHECK(!bw_service_battle(0, ".", LUA_TRAINER_DUEL, &r, (char *)&trio) && !current);
    trio.vs.label[4][32] = 0;
    CHECK(bw_service_battle(0, ".", LUA_TRAINER_DUEL, &r, (char *)&trio) && r.result && current == &request);
    CHECK(run(current, &step, request.work) && calls == 3);
}

static u8 *read_member(const char *path, u32 index, u32 size)
{
    BwArcFile arc;
    CHECK(!bw_arc_open(&arc, path));
    long len = bw_arc_member_size(&arc, index);
    CHECK(len > 0 && (!size || len == size));
    size = (u32)len;
    u8 *data = malloc(size);
    CHECK(data && bw_arc_read_member(&arc, index, data, size) == size);
    bw_arc_close(&arc);
    return data;
}

static const u8 *line_at(const u8 *bank, u32 index, u32 *length)
{
    const u8 *section = bank + bw_rd32(bank + 12);
    const u8 *entry = section + 4 + 8*index;
    *length = bw_rd16(entry + 4);
    return section + bw_rd32(entry);
}

/* Check ciphertext too. Packed text and control codes must stay identical. */
static void check_prefix(const u8 *before, const u8 *after, u32 count)
{
    CHECK(bw_rd16(before+2) == count && bw_rd16(after+2) > count);
    for (u32 i = 0; i < count; i++) {
        u32 n, m;
        const u8 *a = line_at(before, i, &n), *b = line_at(after, i, &m);
        CHECK(n == m && !memcmp(a, b, 2*n));
    }
}

static void check_speech(const u8 *before, const BwLuaTrainerCopy *copy)
{
    u8 *after = read_member("a/0/0/2", 189, 0);
    CHECK(bw_rd16(after+2) == 1765);
    check_prefix(before, after, 1762);
    for (u32 i = 0, index = 1762; i < 4; i++) {
        if (!copy->lines[i][0]) continue;
        u32 n;
        const u8 *line = line_at(after, index, &n);
        u16 units[128];
        CHECK(n <= 128 && n == strlen(copy->lines[i])+1);
        memcpy(units, line, 2*n);
        bw_msg_cipher(units, n, index++);
        for (u32 j = 0; j < n-1; j++) CHECK(units[j] == copy->lines[i][j]);
        CHECK(units[n-1] == 0xffff);
    }
    free(after);
}

/* Optional local ROM check. No fixture includes extracted game data. */
static void copy_trainer(const char *root)
{
    bw_set_data_root(root);
    bw_set_mod_root("trainer_fixture");
    u8 *names = read_member("a/0/0/2", 190, 0);
    u8 *speech = read_member("a/0/0/2", 189, 0);
    u8 *source = read_member("a/0/9/2", 91, 20);
    u8 *slots = read_member("a/0/9/3", 91, 40);
    u8 *pairs = read_member("a/0/9/0", 0, 1762*4);
    u8 *offsets = read_member("a/0/9/1", 0, 616*2);
    BwLuaTrainerCopy t = {.source=91, .count=5, .slots={1,2,3,4,5}, .name="Blue",
                          .lines={"Hit!", "", "Wait!", "Enough!"}};
    BwLuaRequest r = {.args={sizeof t}};
    CHECK(bw_service_battle(0, "trainer_fixture", LUA_COPY_TRAINER, &r, (char *)&t) && !r.result);
    t.slots[4] = 4;
    CHECK(bw_service_battle(0, "trainer_fixture", LUA_COPY_TRAINER, &r, (char *)&t) && r.result == 616);
    CHECK(bw_trainer_seed_id(616) == 91 && bw_trainer_seed_id(91) == 91);
    check_speech(speech, &t);
    u8 *row = read_member("a/0/9/2", 616, 20);
    u8 *party = read_member("a/0/9/3", 616, 50);
    u8 *new_pairs = read_member("a/0/9/0", 0, 1765*4);
    u8 *new_offsets = read_member("a/0/9/1", 0, 617*2);
    u8 *original = read_member("a/0/9/2", 91, 20);
    CHECK(!memcmp(original, source, 20) && source[3] == 4);
    source[3] = 5;
    CHECK(!memcmp(row, source, 20) && !memcmp(party, slots, 40) && !memcmp(party+40, slots+30, 10));
    CHECK(!memcmp(offsets, new_offsets, 616*2) && !memcmp(pairs, new_pairs, 1762*4));
    CHECK((new_offsets[1232] | new_offsets[1233]<<8) == 1762*4);
    const u16 expected[] = {616, 17, 616, 20, 616, 1};
    CHECK(!memcmp(new_pairs+1762*4, expected, sizeof expected));
    t.seed = 13;
    strcpy(t.lines[1], "Hold on!");
    CHECK(bw_service_battle(0, "trainer_fixture", LUA_COPY_TRAINER, &r, (char *)&t) && r.result == 617);
    CHECK(bw_trainer_seed_id(617) == 13 && bw_trainer_seed_id(616) == 91);
    BwLuaTrainer fresh = {.type=2, .count=1, .name="Test", .defeat="Lost!", .party={{21,14,64}}};
    r.args[0] = sizeof fresh;
    CHECK(bw_service_battle(0, "trainer_fixture", LUA_DEFINE_TRAINER, &r, (char *)&fresh) && r.result == 618);
    CHECK(bw_trainer_seed_id(618) == 618);
    u8 *all_names = read_member("a/0/0/2", 190, 0);
    u8 *all_speech = read_member("a/0/0/2", 189, 0);
    CHECK(bw_rd16(all_names+2) == 619 && bw_rd16(all_speech+2) == 1770);
    check_prefix(names, all_names, 616);
    check_prefix(speech, all_speech, 1762);
    free(names); free(speech); free(all_names); free(all_speech);
    bw_trmons_clear();
    CHECK(bw_trainer_seed_id(617) == 617);
    free(source); free(slots); free(pairs); free(offsets); free(row);
    free(party); free(new_pairs); free(new_offsets); free(original);
}

int main(void)
{
    presentation();
    field_and_regions();
    battle();
    rewards();
    trainer_duel();
    if (getenv("EIDOS_TEST_BLACK")) copy_trainer(getenv("EIDOS_TEST_BLACK"));
    return 0;
}
