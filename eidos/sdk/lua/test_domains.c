/* Exercise the native request boundary directly, without the Lua VM. */
#include "mod_domains.h"
#include "mod_state.h"
#include "port.h"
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

int main(void)
{
    presentation();
    field_and_regions();
    battle();
    trainer_duel();
    return 0;
}
