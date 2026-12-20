/* Exercise the real SDK registries and loader without a renderer or game assets. */
#include "runtime.h"
#include "mod_event.h"
#include "mod_script.h"
#include "mod_loader.h"
#include "vfs.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "game.h"
extern const char *bw_lua_journal(u32 slot);

#define CHECK(x) do { if (!(x)) { fprintf(stderr, "line %d: %s\n", __LINE__, #x); exit(1); } } while (0)

static void write_file(const char *path, const char *body)
{
    FILE *f = fopen(path, "wb");
    CHECK(f && fputs(body, f) >= 0 && !fclose(f));
}

int main(void)
{
    write_file("eidos_mod.json", "{\"id\":\"logic\",\"name\":\"Logic\",\"lua\":\"main.lua\"}");
    write_file("main.lua",
        "assert(Mod.Game.ZONE_WARP == 0 and Mod.Game.TicksMs() ~= nil)\n"
        "Mod.On('script.done', function(e) Mod.Session.ticket = e.ticket end)\n"
        "Mod.On('map.warp', function(e) e.zone = 9; e.dest_x = e.dest_x - 2; "
        "e.dest_zone = Mod.Session.ticket end)\n"
        "Mod.On('map.warp', function(e) e.dest_zone = 99; e.dest_x = 65536 end)\n"
        "Mod.On('starter.choices', function(e) e.species[2] = e.species[1] + 1 end)\n"
        "Mod.On('item.use', function(e) return e.target.slot == 3 end)\n"
        "Mod.On('money.change', function(e) e.delta = e.delta - 1 end)\n"
        "Mod.OnScript('field', 42, function(c) c:SetU16(0, c:GetU16(0) + 1) end)\n"
        "Mod.OnScript('field', 42, function(c) c:SetU8(0, 123); c:SetU32(2, 1) end)\n"
        "Mod.OnScript('battle', 8, function(c) c:SetU32(56, 4294967295); return Mod.Game.SCRIPT_REPLACE end)\n");
    CHECK(!bw_add_mod_root(".") && bw_mod_loader_load_all() == 1);
    CHECK(bw_mod_event_handler_count(BW_EVENT_MAP_WARP) == 2);
    BwEventPayload p = {0};
    p.script_done.ticket = 234;
    bw_mod_event_fire(BW_EVENT_SCRIPT_DONE, &p);
    p.map_warp = (BwMapWarp){.zone = 7, .dest_x = -8};
    CHECK(!bw_mod_event_fire(BW_EVENT_MAP_WARP, &p));
    CHECK(p.map_warp.zone == 7 && p.map_warp.dest_zone == 234 && p.map_warp.dest_x == -10);
    CHECK(bw_mod_event_handler_count(BW_EVENT_MAP_WARP) == 1);
    p.starter_choices.species[0] = 100;
    bw_mod_event_fire(BW_EVENT_STARTER_CHOICES, &p);
    CHECK(p.starter_choices.species[1] == 101);
    p.item_use.target.slot = 3;
    CHECK(bw_mod_event_fire(BW_EVENT_ITEM_USE, &p));
    p.money_change.delta = -42;
    bw_mod_event_fire(BW_EVENT_MONEY_CHANGE, &p);
    CHECK(p.money_change.delta == -43);
    BwScriptCommand cmd = {.opcode = 42, .nargs = 4, .args = {255, 1}};
    CHECK(!bw_mod_script_dispatch(BW_SCRIPT_VM_FIELD, &cmd, NULL, NULL));
    CHECK(bw_script_arg_u16(&cmd, 0) == 512);
    cmd = (BwScriptCommand){.opcode = 8, .nargs = 60};
    CHECK(bw_mod_script_dispatch(BW_SCRIPT_VM_BATTLE, &cmd, NULL, NULL));
    CHECK(bw_script_arg_u32(&cmd, 56) == 0xffffffffu);
    write_file("main.lua", "Mod.On('map.warp', function() end); Mod.Game.RunScript(1)");
    bw_lua_sync(12);
    CHECK(bw_mod_event_handler_count(BW_EVENT_MAP_WARP) == 1);
    CHECK(bw_mod_script_dispatch(BW_SCRIPT_VM_BATTLE, &cmd, NULL, NULL));
    write_file("main.lua", "Mod.On('map.warp', function(e) e.dest_x = e.dest_x + 1 end)");
    bw_lua_sync(24);
    CHECK(!bw_mod_script_dispatch(BW_SCRIPT_VM_BATTLE, &cmd, NULL, NULL));
    p.map_warp.dest_x = 0;
    bw_mod_event_fire(BW_EVENT_MAP_WARP, &p);
    CHECK(p.map_warp.dest_x == 1);
    /* Exercise publication, including every row past the old 64 KiB cap. */
    write_file("main.lua",
        "local Q = Mod.Quest()\n"
        "for i=1,512 do Q.define{id='test'..i,title='Survey '..i,description=string.rep('x',160),"
        "start={zone=i},objectives={{id='count',kind='catchSpecies',text='Find',count=2}}} end\n"
        "Q.register()");
    bw_lua_sync(36);
    CHECK(!bw_lua_error(0));
    CHECK(!bw_mod_event_fire(BW_EVENT_MENU_OPEN, &p));
    CHECK(!bw_lua_error(0));
    const char *journal = bw_lua_journal(0);
    CHECK(journal && !strcmp(journal, "JOURNAL"));
    const char *cursor = journal;
    for (int field = 0; field < 7 + 512 * 5; ++field) {
        CHECK(*cursor);
        if (field == 7 + 511 * 5 + 3) CHECK(!strcmp(cursor, "Survey 512"));
        cursor += strlen(cursor) + 1;
    }
    CHECK(!*cursor && cursor - journal > LUA_STORAGE_LIMIT);
    BwLuaRequest rejected = {.args={LUA_JOURNAL_LIMIT + 1}};
    CHECK(!bw_lua_service(0, LUA_JOURNAL, &rejected, ""));
    CHECK(bw_lua_journal(0) == journal);
    bw_mod_loader_stop_all();
    CHECK(!bw_mod_event_handler_count(BW_EVENT_MAP_WARP));
    bw_clear_mods();
    CHECK(!remove("main.lua") && !remove("eidos_mod.json"));
    return 0;
}
