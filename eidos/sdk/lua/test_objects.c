/* Exercise both Lua layers against a deterministic SDK host. */
#include "runtime.h"
#include "access.h"
#include "mod_loader.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define CHECK(x) do { if (!(x)) { fprintf(stderr, "line %d: %s\n", __LINE__, #x); exit(1); } } while (0)
static u32 pid = 123, hp = 42, level = 8, money = 300, quantity = 1;
static int sent, asked, released, done;
static u32 one(void) { return 1; }
static int party(u32 slot, BwMonRef *out)
{
    *out = (BwMonRef){.place = BW_MON_PARTY};
    return slot != 0;
}
static int box(u32 n, u32 slot, BwMonRef *out)
{
    *out = (BwMonRef){.place = BW_MON_BOX, .slot = 2};
    return n || slot != 2;
}
static int battle(u32 side, u32 slot, BwMonRef *out)
{
    *out = (BwMonRef){.place = BW_MON_BATTLE, .side = 1};
    return side != 1 || slot != 0;
}
static int get(BwMonRef ref, u32 field, u32 *out)
{
    switch (field) {
    case BW_MON_FIELD_PERSONALITY: *out = pid; break;
    case BW_MON_FIELD_HP: *out = hp; break;
    case BW_MON_FIELD_MAX_HP: *out = 45; break;
    case BW_MON_FIELD_LEVEL: *out = level; break;
    case BW_MON_FIELD_SPECIES: *out = 25 + ref.place; break;
    default: return -1;
    }
    return 0;
}
static int set(BwMonRef ref, u32 field, u32 value)
{
    if (ref.place != BW_MON_PARTY) return -1;
    if (field == BW_MON_FIELD_LEVEL) level = value;
    else if (field == BW_MON_FIELD_HP) hp = value;
    else return -1;
    return 0;
}
static int release(BwMonRef ref) { CHECK(ref.place == BW_MON_PARTY); released++; return 0; }
static u32 cash(void) { return money; }
static int pay(u32 value) { money = value; return 0; }
static int pos(s16 *x, s16 *y, s16 *z) { *x = -2; *y = 3; *z = 4; return 0; }
static int name(char *buf, u32 size) { return snprintf(buf, size, "Sam"); }
static void message(const char *text) { CHECK(!strcmp(text, "Hello")); sent++; }
static int ask(const char *text, u32 tag, u32 *ticket)
{
    CHECK(!strcmp(text, "Yes?") && tag == 7);
    *ticket = 31;
    asked++;
    return 0;
}
static s32 count(u16 id) { CHECK(id == 4); return (s32)quantity; }
static int add(u16 id, u16 n) { CHECK(id == 4); quantity += n; return 0; }
static int data(u16 id, u32 field, u32 *out) { *out = id + field; return 0; }
u32 bw_limit_get(int id) { (void)id; return 700; }

static u16 zone(void) { return 391; }
static int frames, stops, once;
static const BwModState state = {
    .zone = zone,
    .party_count = one, .party_ref = party, .party_get = get, .party_set = set,
    .box_count = one, .box_ref = box, .box_get = get, .battle_ref = battle, .battle_get = get,
    .mon_release = release, .money = cash, .money_set = pay, .player_pos = pos,
    .item_count = count, .item_add = add, .species_value = data, .move_value = data, .item_value = data
};
static const BwModServices services = {.player_name = name, .message = message, .confirm_ask = ask};

int bw_lua_service(u32 slot, int id, BwLuaRequest *r, char *bytes)
{
    static const struct MockMod { BwModHost host; } mod = {{.state = &state, .services = &services}};
    const struct MockMod *m = &mod;
    CHECK(slot == 0);
    switch (id) {
    case LUA_PATROL:
        CHECK(r->args[0] == 4 && r->position[0] == 3 && r->position[2] == 6);
        if (once) {
            CHECK(r->args[2] == 3);
            CHECK(r->args[3] == (frames == 0 ? 6 : frames <= 16 ? 7 : 8));
        } else {
            CHECK(r->args[2] == (frames % 34 >= 1 && frames % 34 <= 18 ? 4 : 3));
            CHECK(r->args[3] == 6);
        }
        r->result = frames++ == 0 ? 1 : 2;
        return 1;
    case LUA_PATROL_STOP: stops++; return 1;
#include "services.inc"
    default: return lua_access(&m->host, id, r, bytes);
    }
}

int bw_mod_loader_lua(u32 slot, BwModLua *out)
{
    if (slot) return 0;
    *out = (BwModLua){1, "./main.lua", ".", "Objects", "objects", NULL, NULL};
    return 1;
}
const char *bw_mod_strings_get(const char *root, const char *key)
{
    (void)root;
    CHECK(!strcmp(key, "done"));
    done++;
    return key;
}

int main(void)
{
    FILE *f = fopen("main.lua", "wb");
    CHECK(f);
    fputs("assert(not SDK and not Game and not Mod.SDK and not Mod.Game.PartyRef)\n"
          "local Game = Mod.Game\n"
          "local mon = Game.GetParty()[1]\n"
          "assert(not setmetatable and mon.species == 25 and mon.maxHp == 45)\n"
          "assert(not Game.GetPartyMember(2) and Game.GetBox(1)[3].species == 26)\n"
          "assert(not Game.GetBoxMember(1,1) and not Game.GetBox(2))\n"
          "assert(Game.GetBattler('opponent',1).species == 27)\n"
          "assert(Game.GetSpecies(25).atk == 26 and not Game.GetSpecies(701))\n"
          "assert(Game.GetMove(10).power == 13 and Game.GetItem(4).pocket == 9)\n"
          "local p = Game.GetPlayer()\n"
          "assert(p.name == 'Sam' and p.position.x == -2 and p.position.z == 4)\n"
          "Mod.On('save.begin', function() mon.hp = 46 end)\n"
          "Mod.On('save.done', function() mon.level = 101 end)\n"
          "Mod.On('save.load', function() mon.hp = 10 end)\n"
          "Mod.OnFrame(function(t)\n"
          " if t == 1 then\n"
          "  mon.level = 50; mon.hp = 17; p.money = 5000\n"
          "  assert(mon.level == 50 and mon.hp == 17 and p.money == 5000)\n"
          "  local bag = Game.GetInventory()\n"
          "  assert(bag:Add(4, 2) and bag:Count(4) == 3)\n"
          "  assert(Game.ShowMessage('Hello') and Game.Ask('Yes?',7) == 31)\n"
          "  assert(mon:Release())\n"
          " else\n"
          "  assert(not mon:IsValid() and not mon.hp and not mon:Release())\n"
          "  Mod.GetString('done')\n"
          " end\n"
          "end)", f);
    CHECK(!fclose(f));
    bw_lua_tick();
    CHECK(sent == 1 && asked == 1 && released == 1 && money == 5000);
    BwSaveBegin begin = {0};
    BwSaveDone end = {0};
    BwSaveLoad load = {0};
    begin.h.size = sizeof begin;
    end.h.size = sizeof end;
    load.h.size = sizeof load;
    bw_lua_event(BW_EVENT_SAVE_BEGIN, &begin.h);
    bw_lua_event(BW_EVENT_SAVE_DONE, &end.h);
    CHECK(hp == 17 && level == 50);
    CHECK(bw_lua_error(0) && strstr(bw_lua_error(0)->title, "save.done"));
    pid++;
    bw_lua_event(BW_EVENT_SAVE_LOAD, &load.h);
    bw_lua_tick();
    CHECK(done == 1 && released == 1 && hp == 17 && level == 50);
    bw_lua_stop(0);
    f = fopen("main.lua", "wb");
    CHECK(f);
    fputs("local M = Mod.Game.Move\n"
          "Mod.OnFrame(Mod.Game.Patrol({zone=391,sprite=4,x=3,z=6,"
          "steps=M.loop({M.right(1),M.wait(2),M.left(1)})}))", f);
    CHECK(!fclose(f));
    for (int i = 0; i < 25; ++i) bw_lua_tick();
    CHECK(frames == 25);
    f = fopen("main.lua", "wb");
    CHECK(f);
    fputs("Mod.Game.Patrol({zone=391,sprite=4,x=3,z=6,steps={Mod.Game.Move.up(1)}})", f);
    CHECK(!fclose(f));
    for (int i = 0; i < 12; ++i) bw_lua_tick();
    CHECK(frames == 37 && stops == 0);
    bw_lua_stop(0);
    CHECK(stops == 1 && !bw_lua_error(0));
    frames = 0;
    once = 1;
    f = fopen("main.lua", "wb");
    CHECK(f);
    fputs("local M = Mod.Game.Move\n"
          "Mod.OnFrame(Mod.Game.Patrol({zone=391,sprite=4,x=3,z=6,"
          "steps=M.sequence({M.down(2)})}))", f);
    CHECK(!fclose(f));
    for (int i = 0; i < 100; ++i) bw_lua_tick();
    CHECK(frames == 100 && !bw_lua_error(0));
    bw_lua_stop(0);
    CHECK(stops == 2);
    CHECK(!remove("main.lua"));
    return 0;
}
