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
    for (int j = 0; j < 11; j++) bw_lua_tick();
    CHECK(calls == 11 && !strcmp(last, "counter11"));
    write_file("step.lua", "Mod.Session.count = 999; return require('../external')");
    bw_lua_tick();
    CHECK(calls == 12 && !strcmp(last, "counter12"));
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
