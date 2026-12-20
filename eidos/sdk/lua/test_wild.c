/* Native Lua service, with the field scheduler and game overlay replaced. */
#include "runtime.h"
#include "mod_event.h"
#include "mod_loader.h"
#include "mod_state.h"
#include "vfs.h"
#include <stdio.h>
#include <stdlib.h>

#define CHECK(x) do { if (!(x)) { fprintf(stderr, "line %d: %s\n", __LINE__, #x); exit(1); } } while (0)

struct GameSystem { u8 pad[0x20]; void *field; };
struct GameEvent { void *work[4]; };
struct FieldMap;
struct FieldEncount;
struct GameData;
struct Party;
typedef int (*Proc)(struct GameEvent *, int *, void *);
static struct GameSystem system_stub;
static struct GameSystem *gs = &system_stub;
extern void *bw_dsref__GameSystemGlobal;
static struct GameEvent request, battle, *current, *child;
static Proc run;
static u32 ready;
static struct { void *system, *setup; u32 immediate, effect; } args;

struct GameEvent *GAMESYSTEM_GetEvent(const struct GameSystem *s) { CHECK(s == gs); return current; }
struct FieldMap *GAMESYSTEM_GetFieldMap(struct GameSystem *s) { return s->field; }
void *GAME_DATA_GetMyParty(const struct GameData *data) { return (void *)data; }
u32 POKEPARTY_GetBattleReadyCount(struct Party *party) { CHECK(party); return ready; }
struct FieldEncount *ov021_FIELDMAP_GetEncount(struct FieldMap *map) { return (void *)map; }
struct GameEvent *GAME_EVENT_Create(struct GameSystem *s, struct GameEvent *parent, Proc proc, u32 size)
{
    CHECK(s == gs && !parent && size <= sizeof request.work);
    run = proc;
    return &request;
}
void *GAME_EVENT_GetWork(struct GameEvent *ev) { return ev == &battle ? (void *)&args : ev->work; }
struct GameSystem *GAME_EVENT_GetGameSystem(struct GameEvent *ev) { CHECK(ev == &request); return gs; }
void GAMESYSTEM_SetEvent(struct GameSystem *s, struct GameEvent *ev) { CHECK(s == gs); current = ev; }
void GAME_EVENT_CallEvent(struct GameEvent *parent, struct GameEvent *ev)
{
    CHECK(parent == current && !child);
    child = ev;
}
struct GameEvent *ov021_FIELD_ENCOUNT_StartScriptedWild(struct FieldEncount *enc, u16 species, u8 level, u32 flags)
{
    CHECK(enc == gs->field && species == 25 && level == 12 && !flags);
    args.immediate = 1;
    BwEventPayload p = {0};
    p.battle_start.wild = 1;
    bw_mod_event_fire(BW_EVENT_BATTLE_START, &p);
    return &battle;
}

/* Exercise both gift destinations through the real Lua loader on this field. */
struct MyStatus;
struct PokemonParam;
struct BoxPokemon;
struct ZukanSave;
static u32 members, boxes, registered, freed;
static int full;
static u16 name[] = {'T', 0xffff};
static u32 mon;
struct MyStatus *GAME_DATA_GetMyStatus(struct GameData *data) { return (void *)data; }
u32 MYSTATUS_GetId(const struct MyStatus *s) { CHECK(s); return 42; }
const u16 *MYSTATUS_GetName(const struct MyStatus *s) { CHECK(s); return name; }
u32 MYSTATUS_GetSex(const struct MyStatus *s) { CHECK(s); return 0; }
u32 POKEPARTY_GetCount(const struct Party *p) { CHECK(p); return members; }
struct PokemonParam *POKE_TOOL_Create(u16 species, u16 level, u64 ot, u16 heap)
{
    CHECK(species == 25 && level == 12 && ot == 42 && heap);
    return (void *)&mon;
}
void POKE_TOOL_SetPartyValue(struct PokemonParam *p, u32 id, uintptr_t value)
{
    CHECK(p == (void *)&mon);
    if (id == 0x8e) CHECK(value == (uintptr_t)name);
}
u32 POKEPARTY_Add(struct Party *p, const struct PokemonParam *m)
{
    CHECK(p && m == (void *)&mon && members < 6);
    members++;
    return 1;
}
struct BoxPokemon *POKE_TOOL_CastToBoxParam(struct PokemonParam *p) { return (void *)p; }
int BOX_SAVEDATA_AddPokemon(struct GameData *data, const struct BoxPokemon *p)
{
    CHECK(data && p == (void *)&mon && members == 6);
    if (full) return 0;
    boxes++;
    return 1;
}
struct ZukanSave *ZUKAN_SAVE_GetFromGameData(void *data) { return data; }
void ZUKAN_SAVE_RegisterCaught(struct ZukanSave *dex, void *p)
{
    CHECK(dex && p == &mon);
    registered++;
}
u32 GFL_HEAP_Free(void *p) { CHECK(p == &mon); freed++; return 0; }

static void gifts(void)
{
    members = 5;
    CHECK(bw_lua_eval(0, "assert(not Mod.Game.GivePokemon(0,12) and not Mod.Game.GivePokemon(25,101))"));
    CHECK(!registered && !freed);
    CHECK(bw_lua_eval(0, "assert(Mod.Game.GivePokemon(25,12) == 'party')"));
    CHECK(members == 6 && registered == 1 && freed == 1 && !boxes);
    CHECK(bw_lua_eval(0, "assert(not Mod.Game.AddPartyMember(25,12))"));
    CHECK(bw_lua_eval(0, "assert(Mod.Game.GivePokemon(25,12) == 'box')"));
    CHECK(boxes == 1 && registered == 2 && freed == 2);
    full = 1;
    CHECK(bw_lua_eval(0, "assert(not Mod.Game.GivePokemon(25,12))"));
    CHECK(members == 6 && boxes == 1 && registered == 2 && freed == 3);
}

int main(void)
{
    FILE *f = fopen("eidos_mod.json", "w");
    CHECK(f && fputs("{\"id\":\"wild\",\"name\":\"Wild\",\"lua\":\"main.lua\"}", f) >= 0 && !fclose(f));
    f = fopen("main.lua", "w");
    CHECK(f && fputs("Mod.On('battle.start', function(e) Mod.Session.started = e.wild end)\n"
                     "Mod.On('battle.end', function(e) if e.wild == 1 then Mod.Session.result = e.outcome end end)", f) >= 0 && !fclose(f));
    CHECK(!bw_add_mod_root(".") && bw_mod_loader_load_all() == 1);
    CHECK(bw_lua_eval(0, "assert(not Mod.Game.StartWildBattle(25,12))"));
    bw_dsref__GameSystemGlobal = &gs;
    gs->field = gs;
    bw_mod_state_set_game_data(gs);
    bw_mod_state_set_field_player(gs);
    CHECK(bw_lua_eval(0, "assert(not Mod.Game.StartWildBattle(25,12))"));
    gifts();
    ready = 1;
    CHECK(bw_lua_eval(0, "assert(not Mod.Game.StartWildBattle(650,12))"));
    CHECK(bw_lua_eval(0, "assert(Mod.Game.StartWildBattle(25,12))"));
    CHECK(bw_lua_eval(0, "assert(not Mod.Game.StartWildBattle(25,12))"));
    CHECK(run && current == &request && !child);
    int step = 0;
    CHECK(!run(current, &step, request.work) && child == &battle && !args.immediate);
    CHECK(bw_lua_eval(0, "assert(Mod.Session.started == 1 and not Mod.Session.result)"));
    BwEventPayload p = {0};
    p.battle_end.wild = 1;
    p.battle_end.outcome = BW_OUTCOME_CAUGHT;
    bw_mod_event_fire(BW_EVENT_BATTLE_END, &p);
    CHECK(run(current, &step, request.work));
    CHECK(bw_lua_eval(0, "assert(Mod.Session.result == Mod.Game.OUTCOME_CAUGHT)"));
    bw_mod_loader_stop_all();
    bw_clear_mods();
    CHECK(!remove("main.lua") && !remove("eidos_mod.json"));
    return 0;
}
