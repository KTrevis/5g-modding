#include "runtime.h"
#include "mod_loader.h"
#include "game.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define CHECK(x) do { if (!(x)) { fprintf(stderr, "line %d: %s\n", __LINE__, #x); exit(1); } } while (0)
static int calls, with_library;
static char last[64];

int bw_mod_loader_lua(u32 slot, BwModLua *out)
{
    if (with_library && slot == 0) {
        *out = (BwModLua){2, "", ".", "Core", "core-state",
            "{\"id\":\"core\",\"library\":\"lua\"}", NULL};
        return 1;
    }
    if (with_library && slot == 1) {
        *out = (BwModLua){2, "./second.lua", ".", "Second", "second",
            "{\"id\":\"consumer\",\"dependencies\":[\"core\"]}", NULL};
        return 1;
    }
    if (slot == 1) {
        *out = (BwModLua){1, "./second.lua", ".", "Second", "second", NULL, NULL};
        return 1;
    }
    if (slot) return 0;
#ifdef EIDOS_KANTO_PORTABLE
    *out = (BwModLua){1, "./.mods/demo/main.lua", "./.mods/demo", "Demo", "demo", NULL, NULL};
#else
    *out = (BwModLua){1, "./main.lua", ".", "Counter", "counter",
        "{\"id\":\"clock\",\"settings\":{\"step\":3,\"enabled\":false},\"dependencies\":[\"core\"]}",
        "{\"step\":1}"};
#endif
    return 1;
}

static const char *catalog = "en";
const char *bw_catalog_language(const char *root) { (void)root; return catalog; }
const char *bw_mod_strings_get(const char *root, const char *key)
{
    CHECK(!strcmp(root, "."));
    snprintf(last, sizeof last, "%s", key);
    calls++;
    return key;
}

static void write_file(const char *name, const char *text)
{
    FILE *f = fopen(name, "wb");
    CHECK(f && fputs(text, f) >= 0 && !fclose(f));
}

#ifdef EIDOS_KANTO_PORTABLE
int main(void)
{
    /* A packaged campaign stays on one revision throughout play. Simulate
     * an unavailable import at two successive source polling boundaries. */
    write_file("./.mods/demo/main.lua", "require('services')\nrequire('eon_intro'); generation = 1");
    write_file("./.mods/demo/services.lua", "return true");
    write_file("./.mods/demo/eon_intro.lua", "\n\n\nreturn require('config')");
    write_file("./.mods/demo/config.lua", "return 42");
    write_file("second.lua", "return true");
    bw_lua_sync(0);
    CHECK(!bw_lua_error(0) && bw_lua_eval(0, "assert(generation == 1)"));
    CHECK(!remove("./.mods/demo/services.lua"));
    bw_lua_sync(2538468);
    int entry_error = bw_lua_error(0) != NULL;
    write_file("./.mods/demo/services.lua", "return true");
    CHECK(!remove("./.mods/demo/config.lua"));
    bw_lua_sync(2538480);
    CHECK(!entry_error && !bw_lua_error(0));
    write_file("./.mods/demo/config.lua", "return 42");
    write_file("./.mods/demo/main.lua", "require('eon_intro'); generation = 2");
    write_file("second.lua", "personal = 2");
    bw_lua_sync(2538492);
    CHECK(bw_lua_eval(1, "assert(personal == 2)"));
    CHECK(bw_lua_eval(0, "assert(generation == 1)"));
    catalog = "it";
    bw_lua_sync(0);
    CHECK(bw_lua_eval(0, "assert(generation == 2)"));
    bw_lua_stop(0);
    bw_lua_stop(1);
    CHECK(!remove("./.mods/demo/main.lua") && !remove("second.lua"));
    CHECK(!remove("./.mods/demo/eon_intro.lua") && !remove("./.mods/demo/config.lua") && !remove("./.mods/demo/services.lua"));
    return 0;
}
#else
int main(void)
{
    write_file("second.lua", "Mod.Session.count = 42\nprint('ready', Mod.Session.count)");
    write_file("main.lua", "assert(not Game and not SDK and not UIParent and not CreateFrame and not Mod.UI)\n"
        "local step = require('step') * Mod.Settings.step\n"
        "if Mod.Manifest.settings.step ~= 3 or Mod.Settings.enabled ~= false or "
        "Mod.Manifest.dependencies[1] ~= 'core' or Mod.Manifest.id ~= 'clock' then return end\n"
        "Mod.OnFrame(function(t)\n"
        "  assert(math.floor(1.1) == 1 and string.upper('a') == 'A' and not io and not os and not loadfile)\n"
        "  assert(Mod.Game.RunScript(42) == 123 and Mod.Storage.Load() == 'abc')\n"
        "  assert(Mod.Storage.Store('xyz'))\n"
        "  local s = Mod.Session\n"
        "  s.count = (s.count or 0) + step\n"
        "  Mod.GetString(Mod.namespace .. s.count)\n"
        "end)\n");
    write_file("step.lua", "return 1");
    bw_lua_sync(0);
    CHECK(bw_lua_log(0)->slot == 1 && strstr(bw_lua_log(0)->text, "second.lua:2: ready  42"));
    CHECK(bw_lua_eval(1, "Mod.Session") && strstr(bw_lua_log(0)->text, "{count=42}"));
    CHECK(bw_lua_eval(0, "Mod.Session.count, false, 3") && !strcmp(bw_lua_log(0)->text, "= nil, false, 3"));
    CHECK(bw_lua_eval(0, "Mod.Session.pending = 7; cached = true"));
    catalog = "it";
    bw_lua_sync(0);
    CHECK(bw_lua_eval(0, "assert(cached == nil and Mod.Session.pending == 7); Mod.Session.pending = nil"));
    CHECK(bw_lua_eval(1, "Mod.Session.count = 43"));
    CHECK(bw_lua_eval(1, "return Mod.Session.count") && !strcmp(bw_lua_log(0)->text, "= 43"));
    CHECK(bw_lua_eval(0, "assert(not os and not io and not debug and not load and not pcall)"));
    CHECK(bw_lua_eval(0, "local co = coroutine.create(function() "
                         "for i=1,3 do for j=1,110000 do end; coroutine.yield(i) end end); "
                         "for i=1,3 do local ok,n=coroutine.resume(co); assert(ok and n==i) end"));
    CHECK(bw_lua_eval(0, "local co = coroutine.create(function() while true do end end); "
                         "local ok,err=coroutine.resume(co); assert(not ok and err:find('instruction limit'))"));
    CHECK(!bw_lua_eval(0, "local =") && strstr(bw_lua_log(0)->text, "console:1:"));
    CHECK(!bw_lua_eval(0, "while true do end") && strstr(bw_lua_log(0)->text, "console:1: Lua script instruction limit"));
    CHECK(!bw_lua_eval(0, "string.rep('x', 5000000)") && bw_lua_log(0)->level == BW_LUA_ERROR);
    CHECK(!bw_lua_error(0) && bw_lua_eval(0, "2+2") && !strcmp(bw_lua_log(0)->text, "= 4"));
    CHECK(!bw_lua_reload(BW_MOD_LOADER_MAX));
    CHECK(!bw_lua_scene_active());
    CHECK(bw_lua_eval(0, "assert(Mod.SceneLock(true))"));
    CHECK(bw_lua_scene_active());
    CHECK(bw_lua_eval(1, "assert(not Mod.SceneLock(true)); Mod.SceneLock(false)"));
    CHECK(bw_lua_eval(1, "assert(not Mod.SceneLock(true))"));
    CHECK(bw_lua_eval(0, "Mod.SceneLock(false)"));
    CHECK(bw_lua_eval(1, "assert(Mod.SceneLock(true))"));
    CHECK(bw_lua_eval(0, "Mod.Publish('quests', 'a'..string.char(0)..'b')"));
    CHECK(bw_lua_eval(1, "Mod.Publish('quests', '42'); local t=Mod.Published('quests'); "
                         "assert(#t==2 and t[1].source=='counter' and t[1].data=='a'..string.char(0)..'b'); "
                         "assert(t[2].source=='second' and t[2].data=='42'); t[1].data='changed'"));
    CHECK(bw_lua_eval(0, "assert(#Mod.Published('quests')[1].data==3); Mod.Publish('quests', nil)"));
    CHECK(!bw_lua_eval(1, "Mod.Publish('quests', string.rep('x', 262145))"));
    CHECK(!bw_lua_eval(1, "Mod.Publish('quests', {})"));
    CHECK(bw_lua_eval(0, "assert(#Mod.Published('quests')==1 and Mod.Published('quests')[1].data=='42')"));
    write_file("second.lua", "Mod.Publish('quests','bad'); error('rejected')");
    CHECK(!bw_lua_reload(1) && bw_lua_error(1));
    CHECK(bw_lua_eval(0, "assert(Mod.Published('quests')[1].data=='42')"));
    CHECK(bw_lua_eval(1, "assert(Mod.Session.count == 43)"));
    write_file("second.lua", "assert(Mod.Session.count == 43)");
    CHECK(bw_lua_eval(0, "assert(not Mod.SceneLock(true))"));
    CHECK(bw_lua_reload(1) && !bw_lua_error(1));
    CHECK(bw_lua_eval(0, "assert(Mod.SceneLock(true)); Mod.SceneLock(false)"));
    CHECK(bw_lua_eval(0, "assert(#Mod.Published('quests')==0)"));
    CHECK(bw_lua_eval(0, "assert(not Mod.Game.Move and not Mod.Game.SpawnNPC and Mod.Game.Actor)"));
    CHECK(!bw_lua_eval(0, "Mod.Game.Actor('camera', 0)"));
    CHECK(!bw_lua_eval(0, "Mod.Game.Actor('face', 1, 9)"));
    CHECK(!bw_lua_eval(0, "Mod.Game.Actor('step', 1, 0, 0, -1, 0)"));
    char input[BW_LUA_INPUT] = "print(Mod.Game.Mov";
    CHECK(bw_lua_complete(0, input) && !strcmp(input, "print(Mod.Game.Move"));
    for (int j = 0; j < 11; j++) bw_lua_tick();
    CHECK(calls == 11 && !strcmp(last, "counter11"));
    write_file("step.lua", "Mod.Session.count = 999; return require('../external')");
    bw_lua_tick();
    CHECK(calls == 12 && !strcmp(last, "counter12"));
    CHECK(bw_lua_eval(0, "Mod.Session.count") && !strcmp(bw_lua_log(0)->text, "= 12"));
    CHECK(bw_lua_error(0) && strstr(bw_lua_log(2)->text, "Reload failed: step.lua:1:"));
    write_file("step.lua", "return 5");
    for (int j = 0; j < 12; j++) bw_lua_tick();
    CHECK(calls == 24 && !strcmp(last, "counter28"));
    CHECK(!bw_lua_error(0));
    write_file("main.lua", "Mod.OnFrame(function() error('frame failed') end)");
    for (int j = 0; j < 12; ++j) bw_lua_tick();
    CHECK(bw_lua_error(0) && strstr(bw_lua_error(0)->message, "main.lua:1: frame failed"));
    bw_lua_stop(0);
    calls = 0;
    write_file("main.lua", "Mod.OnLoad(function(r) assert(r=='load'); Mod.Session.n=7 end)\n"
        "Mod.OnUnload(function(r) Mod.GetString(r); error('cleanup error') end)\n"
        "Mod.OnFrame(function() Mod.GetString('old') end)");
    bw_lua_tick();
    CHECK(calls == 1 && !strcmp(last, "old"));
    write_file("main.lua", "Mod.OnUnload(function() Mod.GetString('rejected') end)\n"
        "Mod.OnLoad(function() error('reject') end)");
    for (int j = 0; j < 12; ++j) bw_lua_tick();
    CHECK(calls == 13 && !strcmp(last, "old") && bw_lua_error(0));
    write_file("main.lua", "Mod.OnLoad(function(r) assert(r=='reload' and Mod.Session.n==7) end)\n"
        "Mod.OnUnload(function(r) Mod.GetString(r) end)");
    for (int j = 0; j < 12; ++j) bw_lua_tick();
    CHECK(calls == 25 && !strcmp(last, "reload"));
    CHECK(bw_lua_error(0) && strstr(bw_lua_error(0)->title, "OnUnload"));
    bw_lua_stop(0);
    bw_lua_stop(0);
    CHECK(calls == 26 && !strcmp(last, "stop") && !bw_lua_error(0));
    CHECK(bw_lua_eval(1, "Mod.DeferReload(true)"));
    write_file("second.lua", "Mod.Session.count = 44");
    bw_lua_sync(120);
    CHECK(bw_lua_eval(1, "assert(Mod.Session.count == 43); Mod.DeferReload(false)"));
    bw_lua_sync(121);
    CHECK(bw_lua_eval(1, "assert(Mod.Session.count == 44)"));
    bw_lua_stop(1);
    CHECK(!bw_lua_eval(1, "42"));
    /* Grow during a nested require. The last module is outside the first
     * polling batch. A failed reload must leave the previous VM usable. */
    char path[40];
    for (int n = 1; n <= 64; ++n) {
        snprintf(path, sizeof path, "part%d.lua", n);
        write_file(path, "return 1");
    }
    write_file("main.lua", "Mod.Session.sum = require('step') + require('step')");
    write_file("step.lua", "local n=0 for j=1,64 do n=n+require('part'..j) end return n");
    bw_lua_sync(200);
    CHECK(bw_lua_eval(0, "assert(Mod.Session.sum == 128)"));
    write_file("part64.lua", "return require('step')");
    for (int n = 1; n <= 3; ++n) bw_lua_sync(200 + n * 12);
    CHECK(bw_lua_error(0) && strstr(bw_lua_error(0)->message, "cyclic require"));
    CHECK(bw_lua_eval(0, "assert(Mod.Session.sum == 128)"));
    write_file("part64.lua", "return 2");
    for (int n = 4; n <= 6; ++n) bw_lua_sync(200 + n * 12);
    CHECK(!bw_lua_error(0) && bw_lua_eval(0, "assert(Mod.Session.sum == 130)"));
    bw_lua_stop(0);
    bw_lua_stop(1);
    for (int n = 1; n <= 64; ++n) {
        snprintf(path, sizeof path, "part%d.lua", n);
        CHECK(!remove(path));
    }
    /* A menu built by an earlier mod sees the data from this opening.
     * The provider owns no menu entry and can withdraw the data on unload. */
    write_file("main.lua", "Mod.OnPauseBuild(function() "
        "local score=Mod.Published('score')[1]; Mod.Session.score=score and score.data; "
        "end)");
    write_file("second.lua", "local n=0; Mod.On('menu.open', function() "
        "n=n+1; Mod.Publish('score', tostring(n)) end)");
    bw_lua_sync(288);
    BwMenuOpen menu = {.h={sizeof menu, BW_EVENT_MENU_OPEN}};
    CHECK(!bw_lua_event(BW_EVENT_MENU_OPEN, &menu.h));
    CHECK(bw_lua_eval(0, "assert(Mod.Session.score=='1')"));
    CHECK(!bw_lua_event(BW_EVENT_MENU_OPEN, &menu.h));
    CHECK(bw_lua_eval(0, "assert(Mod.Session.score=='2')"));
    bw_lua_stop(1);
    CHECK(!bw_lua_event(BW_EVENT_MENU_OPEN, &menu.h));
    CHECK(bw_lua_eval(0, "assert(Mod.Session.score==nil)"));
    bw_lua_stop(0);
    write_file("main.lua", "Mod.OnFieldItem(function(e) return e.item==674 end); "
        "Mod.OnRoamer(function(e) assert(e.species==244 and e.finished==0); "
        "e.roaming=1; e.personality=4294967295; e.ivs=1073741823; e.nature=12; e.hp=19; e.status=5 end)");
    write_file("second.lua", "Mod.OnFieldItem(function(e) assert(e.item~=674) end)");
    bw_lua_sync(293);
    BwLuaFieldItem use = {.h={sizeof use, LUA_FIELD_ITEM}, .item=674};
    CHECK(bw_lua_event(LUA_FIELD_ITEM, &use.h)==1 && !bw_lua_error(1));
    use.item=447;
    CHECK(!bw_lua_event(LUA_FIELD_ITEM, &use.h));
    BwLuaRoamer roam = {.h={sizeof roam, LUA_ROAMER}, .species=244};
    CHECK(bw_lua_event(LUA_ROAMER, NULL)==1);
    bw_lua_event(LUA_ROAMER, &roam.h);
    CHECK(roam.roaming && roam.personality==0xffffffffu && roam.ivs==0x3fffffffu &&
          roam.nature==12 && roam.hp==19 && roam.status==5);
    bw_lua_stop(1);
    bw_lua_stop(0);
    /* Exported snapshots belong to committed instances. The latest explicit
     * key wins, but an absent key retains the earlier provider's value. */
    write_file("main.lua", "local t={[-2]=17,[8]=4}; Mod.ExportTable('tiles', t); t[-2]=9; "
               "for n=1,31 do Mod.ExportTable('empty'..n, {}) end");
    write_file("second.lua", "Mod.ExportTable('tiles',{[8]=0})");
    bw_lua_sync(294);
    BwLuaTableLookup query = {.h={sizeof query, LUA_TABLE_LOOKUP}, .name="tiles", .key=-2};
    CHECK(bw_lua_event(LUA_TABLE_LOOKUP, &query.h) == 1 && query.value == 17);
    query.key = 8;
    CHECK(bw_lua_event(LUA_TABLE_LOOKUP, &query.h) == 2 && query.value == 0);
    CHECK(!bw_lua_eval(1, "Mod.ExportTable('late', {})"));
    write_file("second.lua", "for n=1,33 do Mod.ExportTable('extra'..n, {}) end");
    CHECK(!bw_lua_reload(1) && strstr(bw_lua_error(1)->message, "too many exported tables"));
    write_file("second.lua", "Mod.ExportTable('a',{}); Mod.ExportTable('a',{})");
    CHECK(!bw_lua_reload(1) && strstr(bw_lua_error(1)->message, "duplicate table export"));
    write_file("second.lua", "Mod.ExportTable('tiles',{[8]=12}); Mod.ExportTable('invalid',{[0]=2147483648})");
    CHECK(!bw_lua_reload(1));
    CHECK(bw_lua_event(LUA_TABLE_LOOKUP, &query.h) == 2 && query.value == 0);
    bw_lua_stop(1);
    CHECK(bw_lua_event(LUA_TABLE_LOOKUP, &query.h) == 1 && query.value == 4);
    bw_lua_stop(0);
    CHECK(!bw_lua_event(LUA_TABLE_LOOKUP, &query.h));
    /* A source-only dependency has no VM. The consumer owns the imported
     * module, its cache and its reload boundary. */
    with_library = 1;
    write_file("step.lua", "assert((...)=='mods.core.step'); return {owner=Mod.namespace, version=1}");
    write_file("second.lua", "assert(Mod['Import']==nil); local step=require('mods.core.step'); "
        "assert(step.owner=='second' and step==require('mods.core.step')); "
        "Mod.Session.version=step.version");
    bw_lua_sync(300);
    CHECK(!bw_lua_name(0) && !bw_lua_error(1));
    CHECK(bw_lua_eval(1, "assert(Mod.Session.version==1 and Mod.Loaded['mods.core.step'].version==1 and Mod['Quest']==nil)"));
    CHECK(!bw_lua_eval(1, "require('mods.core.step')"));
    write_file("step.lua", "return {owner=Mod.namespace, version=2}");
    bw_lua_sync(312);
    CHECK(bw_lua_eval(1, "assert(Mod.Session.version==2 and Mod.Loaded['mods.core.step'].version==2)"));
    write_file("second.lua", "Mod.Manifest.dependencies[2]='other'; require('mods.other.step')");
    CHECK(!bw_lua_reload(1) && strstr(bw_lua_error(1)->message, "undeclared Lua dependency"));
    write_file("second.lua", "require('mods.core.../step')");
    CHECK(!bw_lua_reload(1) && strstr(bw_lua_error(1)->message, "local module name"));
    write_file("second.lua", "require('mods.core.')");
    CHECK(!bw_lua_reload(1) && strstr(bw_lua_error(1)->message, "local module name"));
    write_file("second.lua", "require('mods.core.step' .. string.char(0) .. 'x')");
    CHECK(!bw_lua_reload(1) && strstr(bw_lua_error(1)->message, "invalid module name"));
    CHECK(bw_lua_eval(1, "assert(Mod.Session.version==2 and Mod.Loaded['mods.core.step'].version==2)"));
    bw_lua_stop(1);
    CHECK(!remove("second.lua"));
    CHECK(!remove("main.lua") && !remove("step.lua"));
    return 0;
}

#endif

int bw_lua_service(u32 slot, int id, BwLuaRequest *r, char *bytes)
{
    CHECK(slot == 0);
    if (id == LUA_OPCODE) return r->args[1] == 42;
    if (id == LUA_LOAD) {
        memcpy(bytes, "abc", 3);
        r->result = 3;
        return 1;
    }
    if (id == LUA_STORE) return r->args[0] == 3 && !memcmp(bytes, "xyz", 3);
    r->result = 123;
    return 1;
}
