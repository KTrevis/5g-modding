/* Native Lua service, with the field scheduler and game overlay replaced. */
#include "runtime.h"
#include "battle_profile.h"
#include "../../engine/ui/pc_box.h"
#include "mod_event.h"
#include "mod_loader.h"
#include "mod_state.h"
#include "mod_menu.h"
#include "save.h"
#include "plat_save.h"
#include "bw_limits.h"
#include "mod_table.h"
#include "vfs.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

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
static u32 expected_flags;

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
    CHECK(enc == gs->field && species == 25 && level == 12 && flags == expected_flags);
    args.immediate = 1;
    BwEventPayload p = {0};
    p.battle_start.wild = 1;
    bw_mod_event_fire(BW_EVENT_BATTLE_START, &p);
    return &battle;
}

struct GameEvent *ov010_EVENT_BATTLE_CreateCatchTutorial(struct GameSystem *s, struct FieldMap *map, u16 heap)
{
    CHECK(s == gs && map == gs->field && heap == 4);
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
struct PokemonParam {
    u32 pid, species, level, ot, item, egg, female;
    u16 name[11], trainer[8];
    u8 padding[0xdc - 66];
};
static struct PokemonParam mon, slot, foe;
static int collision, allocation_failed;
static u32 replacements;

struct PokemonParam *POKEPARTY_GetMember(struct Party *p, u32 pos)
{
    if (p == (void *)&foe) return &foe;
    CHECK(p && (pos == 0 || pos == 5));
    return &slot;
}
void POKEPARTY_SetMember(struct Party *p, u32 pos, const struct PokemonParam *member)
{
    CHECK(p && pos == 5 && member == &mon);
    slot = *member;
    replacements++;
}
int POKE_TOOL_IsOwnedByPlayer(struct PokemonParam *p, struct MyStatus *status)
{
    return p->ot == 42 && status != NULL;
}
/* The opponent of a wild battle, by party field ID. */
static u32 foe_fields[0xc0], recalculated;
struct Party *BTL_SETUP_GetParty(void *setup, int side)
{
    CHECK(setup == &foe && side == 1);
    return setup;
}
void POKE_TOOL_RecalcParam(struct PokemonParam *p)
{
    CHECK(p == &foe);
    foe_fields[0xa1] = 44;
    recalculated++;
}
void POKE_TOOL_SetupPartyParamEx(struct PokemonParam *p, u16 species, u16 level, u64 ot, u32 ivs, u64 personality)
{
    CHECK(p == &foe && species == 25 && level == 12 && ot == 4242 && !ivs);
    memset(foe_fields, 0, sizeof foe_fields);
    foe_fields[0] = (u32)personality;
    foe_fields[7] = (u32)ot;
}
u32 POKE_TOOL_GetPersonalParam(u16 species, u16 form, u32 field)
{
    CHECK(species == 25 && form <= 2 && (field >= 0x1a && field <= 0x20));
    static const u16 abilities[3][3] = {{9, 0, 31}, {10, 11, 32}, {12, 0, 0}};
    return field == 0x20 ? 3 : abilities[form][field - 0x1a];
}
u32 POKE_TOOL_GetPartyValue(struct PokemonParam *p, u32 id, uintptr_t arg)
{
    if (p == &foe) {
        if (id == 0x8e) memcpy((void *)arg, foe.trainer, sizeof foe.trainer);
        return foe_fields[id];
    }
    switch (id) {
    case BW_MON_FIELD_HP: return 10;
    case BW_MON_FIELD_SPECIES: return p->species;
    case BW_MON_FIELD_PERSONALITY: return p->pid;
    case BW_MON_FIELD_OT_ID: return p->ot;
    case BW_MON_FIELD_ITEM: return p->item;
    case BW_MON_FIELD_LEVEL: return p->level;
    case 0xaa: return p->egg;
    case 0x74: memcpy((void *)arg, p->name, sizeof p->name); return 0;
    default: CHECK(0); return 0;
    }
}
struct MyStatus *GAME_DATA_GetMyStatus(struct GameData *data) { return (void *)data; }
u32 MYSTATUS_GetId(const struct MyStatus *s) { CHECK(s); return 42; }
const u16 *MYSTATUS_GetName(const struct MyStatus *s) { CHECK(s); return name; }
u32 MYSTATUS_GetSex(const struct MyStatus *s) { CHECK(s); return 0; }
u32 POKEPARTY_GetCount(const struct Party *p) { CHECK(p); return members; }
struct PokemonParam *POKE_TOOL_Create(u16 species, u16 level, u64 ot, u16 heap)
{
    CHECK(level == 12 && heap);
    if (allocation_failed) return NULL;
    mon = (struct PokemonParam){.species=species, .level=level, .pid=collision ? slot.pid : species, .ot=(u32)ot};
    return &mon;
}
void POKE_TOOL_SetPartyValue(struct PokemonParam *p, u32 id, uintptr_t value)
{
    if (p == &foe) {
        CHECK(id || (u32)value == foe_fields[0]); /* it scrambles the data: never written alone */
        if (id == 0x8e) memcpy(foe.trainer, (const void *)value, sizeof foe.trainer);
        else foe_fields[id] = (u32)value;
        return;
    }
    CHECK(p == &mon || p == &slot);
    if (id == 0x8e) {
        if (p->ot == 42) CHECK(value == (uintptr_t)name);
        else memcpy(p->trainer, (const void *)value, sizeof p->trainer);
    }
    if (id == 0x9a) p->female = value;
    if (id == 0x74) memcpy(p->name, (const void *)value, sizeof p->name);
}
u32 POKEPARTY_Add(struct Party *p, const struct PokemonParam *m)
{
    CHECK(p && m == (void *)&mon && members < 6);
    slot = *m;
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
/* Keep mon_form on the fixture's dex instead of linking the real save block. */
void bw_dex_ext_read_all(void) {}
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

static struct GameEvent exchange;
struct GameEvent *ov021_FLD_TRADE_CreateEvent(struct GameSystem *s, u32 id, u32 pos)
{
    CHECK(s == gs && id == 0xff && pos == 5);
    return &exchange;
}

static void trades(void)
{
    CHECK(bw_lua_eval(0, "local m=Mod.Game.GetPartyMember(6); assert(m and m.species==25); "
          "assert(not m:Rename('') and not m:Rename('12345678901') and not m:Rename('a\\nb')); "
          "assert(m:Rename('Milo') and m:Name()=='Milo'); "
          "Mod.Session.offer={wanted=25,species=4,trainer='Lee',trainerId=12345,nickname='Ember',female=true}; "
          "Mod.Session.old=m"));
    const char *rejected = "assert(not Mod.Session.old:Trade(Mod.Session.offer))";
    slot.item = 17;
    CHECK(bw_lua_eval(0, rejected));
    slot.item = 0;
    slot.egg = 1;
    CHECK(bw_lua_eval(0, rejected));
    slot.egg = 0;
    allocation_failed = 1;
    CHECK(bw_lua_eval(0, rejected));
    allocation_failed = 0;
    collision = 1;
    CHECK(bw_lua_eval(0, rejected));
    collision = 0;
    CHECK(replacements == 0 && registered == 2 && freed == 4 && slot.species == 25);
    CHECK(bw_lua_eval(0, "local o,m = Mod.Session.offer,Mod.Session.old; "
          "o.wanted=7; assert(not m:Trade(o)); o.wanted=25; "
          "assert(m:Name()=='Milo' and m:Trade(o))"));
    CHECK(current == &exchange && !replacements && registered == 2);
    extern void bw_lua_trade_partner(void *, u16 *, u32 *);
    u16 trainer[16];
    u32 female;
    memset(&mon, 0, sizeof mon);
    bw_lua_trade_partner(&mon, trainer, &female);
    CHECK(trainer[0] == 'L' && female == 1);
    POKEPARTY_SetMember((struct Party *)gs, 5, &mon);
    ZUKAN_SAVE_RegisterCaught((struct ZukanSave *)gs, &mon);
    current = NULL;
    CHECK(bw_lua_eval(0, "local m,o=Mod.Session.old,Mod.Session.offer; "
          "assert(not m:IsValid() and not m:Rename('Oops') and not m:Name() and not m:Trade(o)); "
          "local n=Mod.Game.GetPartyMember(6); "
          "assert(n.species==4 and n.level==12 and n.otId==12345 and n:Name()=='Ember'); "
          "assert(not n:Rename('Oops'))"));
    CHECK(replacements == 1 && registered == 3 && freed == 5 && members == 6);
    CHECK(slot.trainer[0] == 'L' && slot.trainer[3] == 0xffff && slot.female == 1);
}

struct SaveControl;
struct Config;
void *bw_dsref_ov021_d_021EF78C = &system_stub;
void *GAME_DATA_GetBoxManager(const struct GameData *data) { return (void *)data; }
void *GAME_DATA_GetMyItem(const struct GameData *data) { return (void *)data; }
struct SaveControl *GAME_DATA_GetSaveControl(struct GameData *data) { return (void *)data; }
struct Config *SYSTEM_DATA_GetConfig(struct SaveControl *save) { return (void *)save; }
u32 ZUKAN_SAVE_IsNationalDexEnabled(struct ZukanSave *dex) { CHECK(dex); return 1; }

static struct GameEvent storage;
static int denied, attempts;
static int pc_open(void *unused, BwEvent *event)
{
    (void)unused;
    CHECK(event->kind == BW_EVENT_PC_OPEN);
    ++attempts;
    return denied;
}
struct GameEvent *FIELD_STATUS_CreateSubProcEvent(struct GameSystem *s, struct FieldMap *map,
                                                  u32 overlay, void *proc, void *work)
{
    PcBoxParam *p = work;
    CHECK(s == gs && map == gs->field && overlay == 170 && proc == bw_dsref_ov021_d_021EF78C);
    CHECK(p->boxSave && p->party && p->gameData && p->myItem && p->myStatus && p->config);
    CHECK(p->natDex && p->mode == PCB_MODE_MOVE && !p->linkMode && !p->pickerBuffer);
    return &storage;
}
static void pc(void)
{
    CHECK(!bw_mod_event_register(BW_EVENT_PC_OPEN, pc_open));
    denied = 1;
    CHECK(bw_lua_eval(0, "assert(not Mod.Game.OpenPC())"));
    CHECK(!current && attempts == 1);
    denied = 0;
    CHECK(bw_lua_eval(0, "assert(Mod.Game.OpenPC() and not Mod.Game.OpenPC())"));
    CHECK(current == &storage && attempts == 2);
    current = NULL;
}

struct MiscSave;
static u32 money;
void *GAME_DATA_GetMiscSave(struct GameData *data) { return data; }
u32 MISC_GetMoney(struct MiscSave *m) { CHECK(m); return money; }
u32 MISC_AddMoney(struct MiscSave *m, u32 n) { CHECK(m); return money += n; }
u32 MISC_SubMoney(struct MiscSave *m, u32 n) { CHECK(m); return money -= n; }
u32 POKEPARTY_GetCapacity(const struct Party *p) { CHECK(p); return 6; }
struct SodateyaWork { struct PokemonParam held; int count, gained; };
static struct SodateyaWork care;
static struct PokemonParam second_boarder;
struct BoxPokemon { u16 item; };
static struct BoxPokemon empty_box, last_slot;
static int unavailable_box;
struct BoxPokemon *BOX_SAVEDATA_GetPokemon(struct GameData *data, u32 box, u32 pos)
{
    CHECK(data && box < 24 && pos < 30);
    if (unavailable_box) return NULL;
    return box == 23 && pos == 29 ? &last_slot : &empty_box;
}
u32 POKE_TOOL_GetBoxValue(struct BoxPokemon *mon, u32 field, u32 arg)
{
    CHECK(!arg && (field == BW_MON_FIELD_SPECIES || field == BW_MON_FIELD_ITEM));
    return field == BW_MON_FIELD_ITEM ? mon->item : mon->item != 0;
}
struct SodateyaWork *ov021_FIELDMAP_GetSodateya(struct FieldMap *map)
{
    CHECK(map == gs->field);
    return &care;
}
int ov021_SODATEYA_GetPokemonCount(struct SodateyaWork *w) { return w->count; }
struct PokemonParam *ov021_SODATEYA_GetPokemon(struct SodateyaWork *w, u32 i)
{
    CHECK(i < (u32)w->count && i < 2);
    return i ? &second_boarder : &w->held;
}
int ov021_SODATEYA_GetCurrentLevel(struct SodateyaWork *w, u32 i) { CHECK(!i); return w->held.level + w->gained; }
int ov021_SODATEYA_GetLevelsGained(struct SodateyaWork *w, int i) { CHECK(!i); return w->gained; }
int ov021_SODATEYA_GetWithdrawCost(struct SodateyaWork *w, int i) { CHECK(!i); return (1 + w->gained) * 100; }
void ov021_SODATEYA_DepositPokemon(struct SodateyaWork *w, void *p, u32 i)
{
    CHECK(!w->count && p && i == 5 && members == 6);
    w->count = 1;
    w->held = slot;
    members--;
}
void ov021_SODATEYA_WithdrawPokemon(struct SodateyaWork *w, u32 i, void *p)
{
    CHECK(w->count == 1 && p && !i && members == 5);
    slot = w->held;
    slot.level += w->gained;
    w->count = 0;
    members++;
}
static void daycare(void)
{
    slot = (struct PokemonParam){.pid=0xfffffff0, .level=12, .species=25, .item=17};
    members = 6;
    ready = 1;
    CHECK(bw_lua_eval(0, "local G=Mod.Game; assert(select(2,G.GetDaycare())=='empty');"
        "assert(select(2,G.DepositDaycare(6,0))=='stale');"
        "assert(select(2,G.DepositDaycare(6,0xfffffff0))=='last')"));
    ready = 2;
    slot.egg = 1;
    CHECK(bw_lua_eval(0, "assert(select(2,Mod.Game.DepositDaycare(6,0xfffffff0))=='egg')"));
    slot.egg = 0;
    CHECK(bw_lua_eval(0, "local G=Mod.Game; assert(G.DepositDaycare(6,G.GetPartyMember(6).personality));"
        "assert(select(2,G.DepositDaycare(1,1))=='occupied'); assert(G.GetDaycare().price==100)"));
    CHECK(care.count == 1 && members == 5);
    care.gained = 2;
    CHECK(bw_lua_eval(0, "local G=Mod.Game; local d=G.GetDaycare();"
        "assert(d.level==14 and d.species==25 and d.gained==2 and d.price==300 and d.personality==0xfffffff0);"
        "assert(select(2,G.WithdrawDaycare(d.personality,100))=='stale');"
        "assert(select(2,G.WithdrawDaycare(1,300))=='stale');"
        "assert(select(2,G.WithdrawDaycare(d.personality,300))=='funds')"));
    members = 6;
    money = 400;
    CHECK(bw_lua_eval(0, "assert(select(2,Mod.Game.WithdrawDaycare(0xfffffff0,300))=='full')"));
    CHECK(money == 400 && care.count == 1);
    members = 5;
    CHECK(bw_lua_eval(0, "local G=Mod.Game; assert(G.WithdrawDaycare(0xfffffff0,300)==6);"
        "assert(select(2,G.WithdrawDaycare(0xfffffff0,300))=='empty')"));
    CHECK(money == 100 && members == 6 && !care.count && slot.level == 14 && slot.item == 17);
}

static void scripted_battles(void)
{
    int step = 0;
    current = child = NULL;
    CHECK(!bw_lua_eval(0, "Mod.Field.startBattle(25,12,{mask=1,intro={},status={},commands={{},{},{},{}}})"));
    CHECK(!bw_lua_eval(0, "Mod.Field.startBattle(25,12,{mask=1,intro={},status={'a'..string.char(0)..'b'},"
                          "commands={{},{},{},{escape=1}}})"));
    CHECK(!bw_lua_eval(0, "Mod.Field.startBattle(25,12,{demo=true,trainer=true,releaseFrame=36,intro={},frames=36,ball=1})"));
    CHECK(!bw_lua_eval(0, "Mod.Field.startBattle(25,12,{demo=true,trainer=true,releaseFrame=36,intro={},frames=37,ball=17})"));
    CHECK(!bw_lua_eval(0, "Mod.Field.startBattle(25,12,{demo=true,trainer=true,releaseFrame=36,intro={string.rep('x',128)},frames=37,ball=16})"));
    CHECK(!bw_lua_eval(0, "Mod.Field.battleTurn(1,{ball=17})"));
    CHECK(!bw_lua_eval(0, "Mod.Field.battleTurn(1,{ball=16,escape=3})"));
    CHECK(!bw_lua_eval(0, "Mod.Field.startBattle(25,12,{mask=1,intro={},status={},"
                          "commands={{label=string.rep('x',128)},{},{},{escape=1}}})"));
    CHECK(!current);
    CHECK(bw_lua_eval(0, "local p={mask=1,intro={'Hidden','Seen'},maskColor=123,status={'Blocked'},"
                         "markSeen=true,commands={{escape=2},{label='Bag'},{},{}}};"
                         "assert(Mod.Field.startBattle(25,12,p)==1); p.commands[2].label='Changed'"));
    CHECK(!run(current, &step, request.work) && child == &battle);
    CHECK(bw_scripted_turn() && bw_battle_profile.markSeen && bw_opponent_masked());
    CHECK(bw_scripted_command(1)->escape == BW_OPPONENT_LEAVES);
    CHECK(bw_scripted_command(4)->escape == BW_STAY);
    CHECK(bw_battle_profile.maskColor == 123 && !strcmp(bw_scripted_command(2)->label, "Bag"));
    CHECK(!bw_scripted_command(0) && !bw_scripted_command(5));
    CHECK(run(current, &step, request.work) && !bw_scripted_turn() && !bw_opponent_masked());

    current = child = NULL;
    step = 0;
    CHECK(!bw_lua_eval(0, "Mod.Field.startBattle(25,12,{mask=1,intro={}})"));
    CHECK(!bw_lua_eval(0, "Mod.Field.startBattle(25,12,{demo=true,mask=2})"));
    CHECK(!bw_lua_eval(0, "Mod.Field.battleTurn(1,0,0,0)"));
    CHECK(!bw_lua_eval(0, "Mod.Field.startBattle(25,12,{turn=function() end})"));
    CHECK(!current);
    CHECK(bw_lua_eval(0, "assert(Mod.Field.startBattle(25,12,{mask=2,frames=75,intro={},originalBackdrop=true})==1)"));
    CHECK(!run(current, &step, request.work) && child == &battle);
    CHECK(!bw_scripted_turn() && bw_battle_profile.mask == BW_TIMED_MASK && bw_battle_profile.originalBackdrop);
    CHECK(bw_battle_profile.frames == 75 && !bw_battle_profile.markSeen);
    CHECK(run(current, &step, request.work));

    current = child = NULL;
    step = 0;
    CHECK(bw_lua_eval(0, "assert(Mod.Field.startBattle(25,12,{demo=true,trainer=true,releaseFrame=32,intro={'Demo','Go'},frames=95,ball=2})==1)"));
    CHECK(!run(current, &step, request.work) && child == &battle);
    CHECK(bw_battle_profile.demo && !bw_battle_profile.instructor);
    CHECK(bw_battle_profile.ball == 2 && bw_battle_profile.frames == 95);
    CHECK(run(current, &step, request.work));

    current = child = NULL;
    step = 0;
    CHECK(bw_lua_eval(0, "assert(Mod.Field.startBattle(25,12,{demo=true,trainer=true,releaseFrame=36,intro={string.rep('x',127)},frames=37,ball=16})==1)"));
    CHECK(!run(current, &step, request.work) && child == &battle);
    CHECK(bw_battle_profile.ball == 16 && bw_battle_profile.frames == 37);
    CHECK(strlen(bw_battle_profile.intro[0]) == 127 && !*bw_battle_profile.intro[1]);
    CHECK(run(current, &step, request.work));
    CHECK(!bw_battle_profile.demo && !bw_battle.species);
}

/* Everything a search announced must be what comes out of the grass. */
static void drawn_battles(void)
{
    enum { PERSONALITY = 0, ABILITY = 0x0a, IV = 0x46, FORM = 0x6f, HIDDEN = 0x71, HP = 0xa0,
           ITEM = 6, OT_ID = 7, NATURE = 0x70 };
    static const struct {
        const char *traits;
        u32 personality, flags, form, ability, slot, hidden;
    } cases[] = {
        {"ability=1,ivs={1,2,3,4,5,31}", 0x10007, 0, 0, 9, 0, 0},
        {"ability=2,form=1,ivs={1,2,3,4,5,31}", 7, 0, 1, 11, 1, 0},
        {"ability=3,shiny=true,ivs={1,2,3,4,5,31}", 0x10007, 2, 0, 31, 1, 1},
        {"ability=2,ivs={1,2,3,4,5,31}", 0x10007, 0, 0, 9, 0, 0},   /* no second ability */
        {"form=31,ivs={1,2,3,4,5,31}", 4, 0, 1, 10, 0, 0},          /* 31: any form, 4 mod 3 = 1 */
    };
    CHECK(!bw_lua_eval(0, "Mod.Game.StartWildBattle(25,12,nil,{ivs={1,2,3}})"));
    CHECK(!bw_lua_eval(0, "Mod.Game.StartWildBattle(25,12,nil,{ivs={1,2,3,4,5,32}})"));
    CHECK(!bw_lua_eval(0, "Mod.Game.StartWildBattle(25,12,nil,{ability=4})"));
    args.setup = &foe;
    for (unsigned i = 0; i < sizeof cases / sizeof *cases; i++) {
        char code[160];
        int step = 0;
        current = child = NULL;
        memset(foe_fields, 0, sizeof foe_fields);
        foe_fields[PERSONALITY] = cases[i].personality;
        foe_fields[ITEM] = 155;
        foe_fields[OT_ID] = 4242;
        foe_fields[NATURE] = 17;
        foe.trainer[0] = 'T';
        expected_flags = cases[i].flags;
        recalculated = 0;
        snprintf(code, sizeof code, "assert(Mod.Game.StartWildBattle(25,12,nil,{%s}))", cases[i].traits);
        CHECK(bw_lua_eval(0, code));
        CHECK(!run(current, &step, request.work) && child == &battle);
        CHECK(foe_fields[FORM] == cases[i].form && foe_fields[ABILITY] == cases[i].ability);
        CHECK((foe_fields[PERSONALITY] >> 16 & 1) == cases[i].slot && foe_fields[HIDDEN] == cases[i].hidden);
        /* HP, Attack, Defense, Sp. Atk, Sp. Def, Speed: Speed is stored fourth. */
        CHECK(foe_fields[IV] == 1 && foe_fields[IV+1] == 2 && foe_fields[IV+2] == 3);
        CHECK(foe_fields[IV+3] == 31 && foe_fields[IV+4] == 4 && foe_fields[IV+5] == 5);
        CHECK(recalculated == 1 && foe_fields[HP] == 44);
        CHECK(foe_fields[ITEM] == 155 && foe_fields[NATURE] == 17 && foe.trainer[0] == 'T');
        CHECK(run(current, &step, request.work));
    }
    /* The next ordinary battle keeps the game's own roll. */
    int step = 0;
    current = child = NULL;
    expected_flags = recalculated = 0;
    CHECK(bw_lua_eval(0, "assert(Mod.Game.StartWildBattle(25,12))"));
    CHECK(!run(current, &step, request.work) && !recalculated);
    CHECK(run(current, &step, request.work));
    args.setup = NULL;
}

static void attached_battle(void)
{
    BwEventPayload p = {0};
    p.encounter_wild.species = 147;
    p.encounter_wild.level = 15;
    current = &request;
    bw_mod_event_fire(BW_EVENT_ENCOUNTER_WILD, &p);
    CHECK(!bw_battle.active); /* grass is not a cast */
    p.encounter_wild.method = BW_ENCOUNTER_FISHING;
    bw_mod_event_fire(BW_EVENT_ENCOUNTER_WILD, &p);
    CHECK(bw_battle.active && bw_battle.attached && bw_battle.stock == 2 && bw_battle.owner == 1);
    CHECK(!strcmp(bw_battle_profile.stock, "Tickets") && !strcmp(bw_scripted_command(2)->label, "BAIT"));
    CHECK(bw_scripted_command(2)->icon == 17 && bw_scripted_command(3)->icon == 0);
    CHECK(bw_scripted_command(2)->impact == 1400);
    CHECK(!bw_battle_profile.markSeen);
    bw_mod_state_frame();
    CHECK(bw_battle.active);
    bw_lua_tick();
    /* A missed bite goes directly back to the field without battle.end. */
    current = NULL;
    bw_mod_state_frame();
    bw_lua_tick();
    CHECK(!bw_battle.active && !bw_battle.owner && !bw_battle.attached);
    CHECK(bw_lua_eval(0, "assert(Mod.Session.returned==1 and not Mod.Loaded['scenario_kit.quest'].active())"));
    current = &request;
    bw_mod_event_fire(BW_EVENT_ENCOUNTER_WILD, &p);
    bw_lua_tick();
    bw_battle.choice = 1;
    CHECK(bw_lua_eval(1, "assert(not Mod.Field.battleTurn() and not Mod.Field.battleTurn(1,{escape=1}))"));
    CHECK(bw_lua_eval(0, "assert(Mod.Field.battleTurn(2,{escape=2})==1)"));
    CHECK(!bw_battle.ready && bw_battle.stock == 2);
    bw_lua_tick();
    CHECK(bw_battle.ready && bw_battle.stock == 1 && bw_battle.caught && bw_battle.shakes == 3);
    CHECK(bw_scripted_turn()->ball == 5 && bw_scripted_turn()->escape == BW_STAY);
    bw_lua_tick();
    CHECK(bw_battle.stock == 1);
    current = NULL;
    bw_mod_state_frame();
    bw_lua_tick();
    CHECK(!bw_battle.active && !bw_battle.owner && !bw_battle.attached);
    CHECK(bw_lua_eval(0, "assert(Mod.Session.returned==2 and not Mod.Loaded['scenario_kit.quest'].active())"));
    /* A campaign can spend stock on bait. The UI mirrors the Lua result. */
    current = &request;
    bw_mod_event_fire(BW_EVENT_ENCOUNTER_WILD, &p);
    bw_lua_tick();
    bw_battle.choice = 2;
    bw_lua_tick();
    CHECK(bw_battle.ready && bw_battle.stock == 0 && bw_battle.mood == 2 && bw_battle.flee);
    CHECK(!bw_scripted_turn()->ball && bw_scripted_turn()->escape == BW_OPPONENT_LEAVES);
    current = NULL;
    bw_mod_state_frame();
    bw_lua_tick();
    CHECK(!bw_battle.active && !bw_battle.owner && !bw_battle.attached);

    /* A different controller now attaches to the next roll. */
    CHECK(bw_lua_eval(0, "Mod.Session.skip=true"));
    CHECK(bw_lua_eval(1, "Mod.Session.claim=true"));
    current = &request;
    bw_mod_event_fire(BW_EVENT_ENCOUNTER_WILD, &p);
    CHECK(bw_battle.active && bw_battle.attached && bw_battle.owner == 2);
    bw_battle.choice = 3;
    CHECK(bw_lua_eval(0, "assert(not Mod.Field.battleTurn(3,{escape=1}))"));
    CHECK(!bw_battle.ready);
    CHECK(bw_lua_eval(1, "assert(Mod.Field.battleTurn()==3 and Mod.Field.battleTurn(3,{escape=2})==3)"));
    CHECK(bw_battle.ready && bw_battle.turn.escape == BW_OPPONENT_LEAVES);
    current = NULL;
    bw_mod_state_frame();
    CHECK(!bw_battle.owner && !bw_scripted_turn());
}

extern int bw_egg_shiny_roll(struct PokemonParam **, u32, u32, u32);

#ifdef TEST_QOL
#define QOL_CAMPAIGN "campaign-kanto"
#define QOL_CHOICES QOL_CAMPAIGN "/mods/quality-of-life/settings.ini"

static int select_kanto(void)
{
    bw_save_set_campaign(QOL_CAMPAIGN);
    return 0;
}
#endif

static void egg_rolls(void)
{
    struct PokemonParam a = {.species = 25, .ot = 42, .item = 123};
    struct PokemonParam b = {.species = 132, .ot = 0x8000002a};
    struct PokemonParam *parents[] = {&a, &b};
    CHECK(bw_egg_shiny_roll(parents, 42, 3, 3) == 0);
    CHECK(bw_egg_shiny_roll(parents, 42, 3, 2) == 5);
#ifdef TEST_QOL
    bw_set_save_dir(".");
    remove("mods/quality-of-life/settings.ini");
    remove(QOL_CHOICES);
    CHECK(!bw_add_mod_root(TEST_QOL));
    bw_mod_menu_start();
    CHECK(bw_mod_menu_option_count(0) == 6);
    CHECK(!strcmp(bw_mod_menu_option_key(0, 5), "lua.partyExp"));
    /* This fixture has no Black sprite archive. Disable the palette module
     * and ensure the Lua rewards and menu controls remain available. */
    CHECK(!strcmp(bw_mod_menu_option_key(0, 4), "betterShinies"));
    CHECK(bw_mod_menu_feature_enabled(TEST_QOL, "betterShinies"));
    CHECK(!bw_mod_menu_option_set(0, 4, 0));
    CHECK(!bw_mod_menu_feature_enabled(TEST_QOL, "betterShinies"));
    for (u32 i = 0; i < bw_mod_menu_option_count(0); i++) {
        const char *key = bw_mod_menu_option_key(0, i);
        CHECK(strcmp(key, "preset.ui_theme") && strcmp(key, "preset.battle_models"));
    }
    CHECK(!bw_limits_apply() && bw_limit_get(BW_PORT_LIMIT_ITEM_LAST) == 677);
    CHECK(bw_item_reusable(677) && !bw_item_reusable(50) && !bw_item_reusable(678));
    CHECK(bw_mod_loader_load_all() == 1);
    CHECK(bw_mod_table_overlay("unsellable_items", 677, 0) == 1);
    CHECK(!bw_mod_table_overlay("unsellable_items", 50, 0));
    CHECK(bw_lua_eval(0, "assert(Mod.Game.GetInventory():IsHeld(677) == nil)"));
    bw_dsref__GameSystemGlobal = &gs;
    gs->field = gs;
    bw_mod_state_set_game_data(gs);
    bw_mod_state_set_field_player(gs);
    members = 1;
    slot.item = 677;
    const char *held = "assert(Mod.Game.GetInventory():IsHeld(677) == true)";
    CHECK(bw_lua_eval(0, held));
    slot.item = 50;
    care.count = 2;
    second_boarder.item = 677;
    CHECK(bw_lua_eval(0, held));
    care.count = 0;
    last_slot.item = 677;
    CHECK(bw_lua_eval(0, held));
    last_slot.item = 0;
    CHECK(bw_lua_eval(0, "assert(Mod.Game.GetInventory():IsHeld(677) == false)"));
    unavailable_box = 1;
    CHECK(bw_lua_eval(0, "assert(Mod.Game.GetInventory():IsHeld(677) == nil)"));
    unavailable_box = members = slot.item = 0;
    bw_mod_state_set_field_player(NULL);
    bw_mod_state_set_game_data(NULL);
    bw_dsref__GameSystemGlobal = gs->field = NULL;
    CHECK(bw_egg_shiny_roll(parents, 42, 3, 3) == 5);
    CHECK(bw_egg_shiny_roll(parents, b.ot, 3, 3) == 0);
    CHECK(bw_egg_shiny_roll(parents, 42, 3, 2) == 5);
    CHECK(bw_mod_normal_speed("bag"));
    CHECK(bw_lua_eval(0, "assert(Mod.Settings.masuda and Mod.Settings.infiniteCandy == false)"));
    /* The profile keeps the defaults. Only Kanto gets the candy. */
    CHECK(!select_kanto());
    CHECK(!bw_mod_menu_option_set(0, 0, 0));
    CHECK(!bw_mod_menu_option_set(0, 1, 1));
    BwEventPayload reward = {0};
    reward.battle_exp.scale = 100;
    bw_mod_event_fire(BW_EVENT_BATTLE_EXP, &reward);
    CHECK(reward.battle_exp.share == 0 && reward.battle_exp.scale == 100);
    CHECK(!bw_mod_menu_option_set(0, 5, 1));
    bw_mod_loader_stop_all();
    bw_save_set_campaign("");
    CHECK(!bw_mod_menu_start_campaign(1, select_kanto));
    CHECK(!bw_mod_menu_feature_enabled(TEST_QOL, "betterShinies"));
    CHECK(bw_mod_loader_load_all() == 1);
    CHECK(bw_lua_eval(0, "assert(Mod.Settings.masuda == false and Mod.Settings.infiniteCandy)"));
    reward = (BwEventPayload){0};
    reward.battle_exp.scale = 100;
    bw_mod_event_fire(BW_EVENT_BATTLE_EXP, &reward);
    CHECK(reward.battle_exp.share == 50 && reward.battle_exp.scale == 100);
    reward.battle_exp.share = 75;
    bw_mod_event_fire(BW_EVENT_BATTLE_EXP, &reward);
    CHECK(reward.battle_exp.share == 75);
    CHECK(bw_egg_shiny_roll(parents, 42, 3, 3) == 0);
    CHECK(bw_egg_shiny_roll(parents, 42, 3, 2) == 5);
    CHECK(bw_mod_normal_speed("bag"));
    CHECK(!bw_mod_menu_option_set(0, 0, 1));
    CHECK(!bw_mod_menu_option_set(0, 1, 0));
    CHECK(!bw_mod_menu_option_set(0, 2, 0));
    bw_mod_loader_stop_all();
    bw_save_set_campaign("");
    CHECK(!bw_mod_menu_start_campaign(0, select_kanto));
    CHECK(bw_mod_loader_load_all() == 1);
    CHECK(bw_lua_eval(0, "assert(Mod.Settings.infiniteCandy == false)"));
    /* Unloading another mod rebuilds the menu list from active manifests. */
    CHECK(!bw_plat_mkdirs("watched/extra"));
    FILE *extra = fopen("watched/extra/eidos_mod.json", "w");
    CHECK(extra && fputs("{\"id\":\"extra\",\"name\":\"Extra\",\"lua\":\"main.lua\","
                         "\"normalSpeedScreens\":[\"extra\"]}", extra) >= 0 && !fclose(extra));
    extra = fopen("watched/extra/main.lua", "w");
    CHECK(extra && !fclose(extra));
    bw_mod_loader_poll("watched");
    CHECK(bw_mod_normal_speed("extra") && !bw_mod_normal_speed("bag"));
    CHECK(!remove("watched/extra/eidos_mod.json"));
    CHECK(!remove("watched/extra/main.lua"));
    bw_mod_loader_poll("watched");
    bw_mod_loader_poll("watched");
    CHECK(!bw_mod_normal_speed("extra"));
    CHECK(!bw_mod_normal_speed("bag") && !bw_mod_normal_speed("@choice"));
    CHECK(bw_egg_shiny_roll(parents, 42, 3, 3) == 5);
    parents[0] = &b;
    parents[1] = &a;
    CHECK(bw_egg_shiny_roll(parents, 42, 3, 3) == 5);
    b.species = 26;
    CHECK(bw_egg_shiny_roll(parents, 42, 3, 3) == 0);
    CHECK(!bw_lua_error(0));
    bw_mod_loader_stop_all();
    bw_save_set_campaign("");
    CHECK(!remove(QOL_CHOICES));
    bw_mod_menu_reset();
    bw_clear_mods();
    remove("mods/quality-of-life/settings.ini");
    CHECK(!bw_limits_apply() && !bw_item_reusable(677));
    b.species = 132;
    CHECK(bw_egg_shiny_roll(parents, 42, 3, 3) == 0);
#endif
}

int main(void)
{
    egg_rolls();
    FILE *f = fopen("eidos_mod.json", "w");
    CHECK(f && fputs("{\"id\":\"wild\",\"name\":\"Wild\",\"state\":\"wild-save\",\"lua\":\"main.lua\"}", f) >= 0 && !fclose(f));
    f = fopen("strings.txt", "w");
    CHECK(f && fputs("safari.stock = Tickets\n", f) >= 0 && !fclose(f));
    f = fopen("main.lua", "w");
    CHECK(f && fputs("local Q = require('scenario_kit.quest'); Q.register(); Mod.Session.returned=0\n"
                     "Mod.On('egg.shiny.roll', function(e) "
                     "assert(e.playerId==42 and #e.parents==2 and e.extraRolls==5); "
                     "assert(e.parents[1].item==123 and e.parents[1].language==3); "
                     "assert(e.parents[2].otId==0x8000002a and e.parents[2].language==2); "
                     "e.extraRolls=7 end)\n"
                     "Mod.ExportTable('rod_weights',{[0x029901ac]=100})\n"
                     "Mod.OnFishingSlot(function(e) assert(e.rod==665 and e.zone==428 and e.weights==100);"
                     "if e.roll==17 then e.slot=3 end end)\n"
                     "Mod.On('encounter.wild',function(e) if Mod.Session.skip then return end; Q.attachBattle({stockCount=2,"
                     "stock=Mod.GetString('safari.stock'),status={'Idle'},trainer=true,"
                     "releaseFrame=30,flightFrames=20,throwFrames=60,"
                     "commands={{},{label='BAIT',icon=17,impact=1400},{icon=65000},{escape=1}},"
                     "turn=function(action) "
                     "if action==2 then return {state=2,stock=0,escape=2} end; "
                     "assert(action==1); return {caught=true,shakes=3,stock=1,ball=5} end},function() "
                     "Mod.Session.returned=Mod.Session.returned+1 end) end)\n"
                     "Mod.On('battle.start', function(e) Mod.Session.started = e.wild end)\n"
                     "Mod.On('battle.end', function(e) if e.wild == 1 then Mod.Session.result = e.outcome end end)", f) >= 0 && !fclose(f));
    f = fopen("scenario_kit/eidos_mod.json", "w");
    CHECK(f && fputs("{\"id\":\"second\",\"name\":\"Second\",\"lua\":\"second.lua\"}", f) >= 0 && !fclose(f));
    f = fopen("scenario_kit/second.lua", "w");
    CHECK(f && fputs("Mod.On('encounter.wild',function() if Mod.Session.claim then "
                     "assert(Mod.Field.attachBattle({commands={{},{},{},{}},status={},turn=function() end})==1) "
                     "end end)", f) >= 0 && !fclose(f));
    CHECK(!bw_add_mod_root(".") && !bw_add_mod_root("scenario_kit") && bw_mod_loader_load_all() == 2);
    struct PokemonParam a = {.item = 123}, b = {.ot = 0x8000002a};
    CHECK(bw_egg_shiny_roll((struct PokemonParam *[]){&a, &b}, 42, 3, 2) == 7);
    CHECK(bw_fishing_pick_slot(665, 428, 17) == 3); /* Lua override */
    CHECK(bw_fishing_pick_slot(665, 428, 18) == -1); /* preserve native odds */
    CHECK(bw_fishing_pick_slot(665, 429, 17) == -1); /* no table row */
    CHECK(!bw_lua_error(0));
    CHECK(bw_lua_eval(0, "assert(not Mod.Game.StartWildBattle(25,12))"));
    bw_dsref__GameSystemGlobal = &gs;
    gs->field = gs;
    bw_mod_state_set_game_data(gs);
    bw_mod_state_set_field_player(gs);
    CHECK(bw_lua_eval(0, "assert(not Mod.Game.StartWildBattle(25,12))"));
    gifts();
    trades();
    daycare();
    pc();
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
    scripted_battles();
    drawn_battles();
    attached_battle();
    bw_mod_loader_stop_all();
    bw_clear_mods();
    CHECK(!remove("main.lua") && !remove("eidos_mod.json"));
    CHECK(!remove("strings.txt"));
    CHECK(!remove("scenario_kit/second.lua") && !remove("scenario_kit/eidos_mod.json"));
    return 0;
}
