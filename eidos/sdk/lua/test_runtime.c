#include "runtime.h"
#include "mod_loader.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define CHECK(x) do { if (!(x)) { fprintf(stderr, "line %d: %s\n", __LINE__, #x); exit(1); } } while (0)
static int calls;
static char last[64];

int bw_mod_loader_lua(u32 slot, BwModLua *out)
{
    if (slot == 1) {
        *out = (BwModLua){1, "./second.lua", ".", "Second", "second", NULL, NULL};
        return 1;
    }
    if (slot) return 0;
    *out = (BwModLua){1, "./main.lua", ".", "Counter", "counter",
        "{\"id\":\"clock\",\"settings\":{\"step\":3,\"enabled\":false},\"dependencies\":[\"core\"]}",
        "{\"step\":1}"};
    return 1;
}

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
    write_file("second.lua", "local =");
    CHECK(!bw_lua_reload(1) && bw_lua_error(1));
    CHECK(bw_lua_eval(1, "assert(Mod.Session.count == 43)"));
    write_file("second.lua", "assert(Mod.Session.count == 43)");
    CHECK(bw_lua_reload(1) && !bw_lua_error(1));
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
    CHECK(!remove("second.lua"));
    CHECK(!remove("main.lua") && !remove("step.lua"));
    return 0;
}

#include "game.h"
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
