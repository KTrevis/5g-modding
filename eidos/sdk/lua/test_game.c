/* Exercise the real SDK registries and loader without a renderer or game assets. */
#include "runtime.h"
#include "mod_event.h"
#include "mod_script.h"
#include "mod_loader.h"
#include "mod_table.h"
#include "vfs.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "game.h"
extern const char *bw_lua_pause_view(u32 slot);
extern u8 *bw_lua_water_texture(u32 slot);
extern int bw_lua_water_current(int start, int out[8]);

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
        "Mod.ExportTable('rod_weights',{[0x01bf01ac]=100})\n"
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
    /* Raw data never changes the Super Rod's odds without a picker. */
    CHECK(bw_fishing_pick_slot(447, 428, 17) == -1);
    /* A wrong-sized sheet uses the default. Changing the requested size
     * reloads it, and stopping the current releases the cached pixels. */
    char sheet[8*8*4+1];
    memset(sheet, 'a', sizeof sheet - 1);
    sheet[sizeof sheet - 1] = 0;
    write_file("water-current.rgba", sheet);
    BwLuaRequest flow = {.args={0,0,1,1 | (4 << 8) | (1 << 16)}};
    int channel[8];
    CHECK(bw_lua_service(0, LUA_WATER_CURRENT, &flow, NULL));
    CHECK(!bw_lua_water_texture(0) && bw_lua_water_current(0, channel) == 1);
    CHECK(channel[6] == 2 && channel[7] == 1);
    flow.args[3] = 1 | (4 << 8);
    CHECK(bw_lua_service(0, LUA_WATER_CURRENT, &flow, NULL));
    CHECK(bw_lua_water_texture(0) && bw_lua_water_texture(0)[255] == 'a');
    CHECK(!remove("water-current.rgba"));
    flow.args[2] = 0;
    CHECK(bw_lua_service(0, LUA_WATER_CURRENT, &flow, NULL));
    CHECK(!bw_lua_water_texture(0) && !bw_lua_water_current(0, channel));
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
        "Mod.OnPauseBuild(function()\n"
        " local fields={'SURVEYS','Title','','Y','Results','','',''}\n"
        " for i=1,512 do for _,v in ipairs({'1','','FFFFFF','Survey '..i,string.rep('x',160)}) do\n"
        " fields[#fields+1]=v end end return table.concat(fields,string.char(0))..string.char(0) end)\n");
    bw_lua_sync(36);
    CHECK(!bw_lua_error(0));
    CHECK(!bw_mod_event_fire(BW_EVENT_MENU_OPEN, &p));
    CHECK(!bw_lua_error(0));
    const char *view = bw_lua_pause_view(0);
    CHECK(view && !strcmp(view, "SURVEYS"));
    const char *cursor = view;
    for (int field = 0; field < 8 + 512 * 5; ++field) {
        if (field == 8 + 511 * 5 + 3) CHECK(!strcmp(cursor, "Survey 512"));
        cursor += strlen(cursor) + 1;
    }
    CHECK(!*cursor && cursor - view > LUA_STORAGE_LIMIT);
    BwLuaRequest rejected = {.args={LUA_TRANSFER_LIMIT + 1}};
    CHECK(!bw_lua_service(0, LUA_PAUSE_VIEW, &rejected, ""));
    CHECK(bw_lua_pause_view(0) == view);
    write_file("main.lua", "Mod.OnPauseBuild(function() end)");
    bw_lua_sync(48);
    CHECK(!bw_lua_pause_view(0));
    CHECK(!bw_mod_event_fire(BW_EVENT_MENU_OPEN, &p));
    CHECK(!bw_lua_error(0) && !bw_lua_pause_view(0));
    bw_mod_loader_stop_all();
    CHECK(!bw_mod_event_handler_count(BW_EVENT_MAP_WARP));
    bw_clear_mods();
#ifdef TEST_QOL
    CHECK(!bw_mod_normal_speed("bag"));
    CHECK(!bw_add_mod_root(TEST_QOL));
    bw_mod_loader_load_all();
    CHECK(bw_mod_normal_speed("bag") && bw_mod_normal_speed("@choice"));
    CHECK(!bw_mod_normal_speed("field"));
    bw_mod_loader_stop_all();
    bw_clear_mods();
    CHECK(!bw_mod_normal_speed("bag"));
#endif
#ifdef TEST_MODS
    /* The reader loads before the provider and still sees this opening's
     * snapshot. Removing the provider also removes the button next time. */
    write_file("eidos_mod.json", "{\"id\":\"logic\",\"name\":\"Logic\",\"lua\":\"main.lua\","
               "\"dependencies\":[\"scenario-kit\"]}");
    write_file("main.lua",
        "local Q = require('mods.scenario-kit.quest')\n"
        "for i=1,512 do Q.define{id='test'..i,title='Survey '..i,description=string.rep('x',160),"
        "start={zone=i},objectives={{id='count',kind='catchSpecies',text='Find',count=2}}} end\n"
        "Q.register()");
    CHECK(!bw_add_mod_root(TEST_MODS "/scenario-kit"));
    CHECK(!bw_add_mod_root(TEST_MODS "/ui-kit"));
    write_file("surveys/eidos_mod.json", "{\"id\":\"surveys\",\"name\":\"Surveys\",\"lua\":\"main.lua\","
               "\"dependencies\":[\"scenario-kit\",\"ui-kit\"]}");
    write_file("surveys/main.lua",
        "local codec = require('mods.scenario-kit.entries')\n"
        "require('mods.ui-kit.pause').register{label='SURVEYS',build=function()\n"
        " local packet = Mod.Published('quests')[1]\n"
        " if not packet then return end\n"
        " local rows = {}\n"
        " for i,q in ipairs(codec.decode(packet.data)) do rows[i]={title=q.title} end\n"
        " return {{label='Results',rows=rows}} end}");
    CHECK(!bw_add_mod_root("surveys"));
    CHECK(!bw_add_mod_root("."));
    CHECK(bw_mod_loader_load_all() == 4);
    CHECK(!bw_lua_error(2) && !bw_lua_error(3));
    CHECK(!bw_mod_event_fire(BW_EVENT_MENU_OPEN, &p));
    CHECK(!bw_lua_error(2) && !bw_lua_error(3));
    cursor = bw_lua_pause_view(2);
    CHECK(cursor && !strcmp(cursor, "SURVEYS") && !bw_lua_pause_view(3));
    for (int field = 0; field < 8 + 512 * 5; ++field) {
        if (field == 8 + 511 * 5 + 3) CHECK(!strcmp(cursor, "Survey 512"));
        cursor += strlen(cursor) + 1;
    }
    CHECK(!*cursor);
    bw_lua_stop(3);
    CHECK(!bw_mod_event_fire(BW_EVENT_MENU_OPEN, &p));
    CHECK(!bw_lua_pause_view(2));
    bw_mod_loader_stop_all();
    bw_clear_mods();
#endif
#ifdef TEST_ADVENTURE
    write_file("eidos_mod.json", "{\"id\":\"campaign\",\"name\":\"Campaign\",\"state\":\"world\",\"lua\":\"main.lua\","
               "\"dependencies\":[\"adventure\"],\"tables\":[\"members members.txt\"]}");
    write_file("members.txt", "0x0299ffff=1\n0x029901ac=228\ndefault=99\n");
    write_file("main.lua",
        "local members=assert(Mod.ReadTable('members')); assert(not members[0] and not Mod.ReadTable('missing'))\n"
        "require('mods.adventure.checkpoints')({"
        "[32768]={zone=430,town=428,x=0,z=6,onVisit=false,nurse=false},"
        "[33207]={zone=439,town=434,x=9,z=13,onVisit=true,nurse=true}},32768)\n"
        "require('mods.adventure.rods')({native=447,members=members,shortcuts={[26]=665},"
        "weights={[0x029901ac]=50 | (50 << 7)},pick=require('mods.adventure.fishing')})\n"
        "Mod.ExportTable('item_shortcuts',{[200]=676,[26]=676}); Mod.ExportTable('item_codes',{[676]=200})");
    CHECK(!bw_add_mod_root(TEST_ADVENTURE) && !bw_add_mod_root("."));
    CHECK(bw_mod_loader_load_all() == 2 && !bw_lua_error(1));
    int zone, town, x, z;
    CHECK(!bw_checkpoint_id(430) && bw_checkpoint_id(0) == 0x8000);
    CHECK(bw_checkpoint_read(0x8000, &zone, &town, &x, &z) == 2);
    CHECK(zone == 430 && town == 428 && x == 0 && z == 6);
    CHECK(bw_checkpoint_id(439) == (0x8000 | 439));
    CHECK(bw_checkpoint_read(0x8000 | 439, &zone, &town, &x, &z) == 1);
    CHECK(zone == 439 && town == 434 && x == 9 && z == 13);
    CHECK(bw_fishing_shortcut_item(26) == 665 && bw_mod_shortcut_code(665) == 26);
    CHECK(!bw_fishing_shortcut_item(25) && !bw_fishing_shortcut_item(255));
    /* A key item of a mod shares the save's codes, never a rod's. */
    CHECK(bw_mod_shortcut_code(676) == 200 && bw_mod_shortcut_item(200) == 676);
    CHECK(bw_field_shortcut_item(200) == 676 && !bw_fishing_shortcut_item(200));
    CHECK(!bw_field_shortcut_item(26) && bw_mod_shortcut_item(26) == 665 && !bw_mod_shortcut_item(201));
    CHECK(bw_mod_shortcut_code(447) == 25 && bw_mod_shortcut_code(666) == 25);
    CHECK(bw_fishing_is_rod(665) && !bw_fishing_is_rod(447) && !bw_fishing_is_rod(666));
    bw_fishing_select(665 + 65536);
    CHECK(bw_fishing_take_rod() == 447);
    bw_fishing_select(bw_fishing_shortcut_item(26));
    CHECK(bw_fishing_take_rod() == 665 && bw_fishing_take_rod() == 447);
    bw_fishing_select(665);
    CHECK(bw_fishing_take_rod() == 665 && bw_fishing_take_rod() == 447);
    CHECK(bw_fishing_member(665, 428) == 228);
    CHECK(bw_fishing_member(665, 429) == -1);
    CHECK(bw_fishing_pick_slot(665, 428, 49) == 0 && bw_fishing_pick_slot(665, 428, 50) == 1);
    CHECK(bw_fishing_pick_slot(665, 429, 50) == -1);
    CHECK(bw_fishing_pick_slot(665, 428, 100) == -1);
    bw_fishing_select(665);
    bw_mod_loader_stop_all();
    bw_clear_mods();
    CHECK(!bw_checkpoint_id(439) && !bw_fishing_shortcut_item(26));
    CHECK(bw_fishing_take_rod() == 447 && !bw_fishing_is_rod(665));
    CHECK(!remove("members.txt"));
#endif
    CHECK(!remove("main.lua") && !remove("eidos_mod.json"));
    return 0;
}
