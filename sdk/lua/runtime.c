/* Each slot owns one live Lua state. Build replacements off to the side,
 * including the optional UI, then swap only after the entry file returns. */
#include "runtime.h"
#include "bindings.h"
#include "game.h"
#include <lualib.h>
#include "mod_loader.h"
#include "mod_strings.h"
#include "json_read.h"
#include <lauxlib.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#ifdef _WIN32
#include <windows.h>
#else
#include <sys/stat.h>
#endif

enum { MAX_FILES = 32, MAX_BYTES = 65536 };
typedef struct {
    char path[1200];
    u64 digest;
    int ref;
} Source;
typedef struct {
    Source files[MAX_FILES];
    int count;
} Watch;
typedef struct {
    lua_State *L;
    size_t bytes;
    void *context;
    int callback, session, load, unload;
    BwLuaBindings bindings;
    const BwModLua *mod;   /* only during initial evaluation */
    Watch *watch;
} Instance;
typedef struct {
    Instance *live;
    Watch *watch;
    u64 generation;
    u32 last_poll;
    char name[80];
    BwLuaError error;
} Slot;

static Slot slots[BW_MOD_LOADER_MAX];
static BwLuaAttach attach;
static void (*detach)(void *);
static u32 tick;

const BwLuaError *bw_lua_error(u32 slot)
{
    if (slot >= BW_MOD_LOADER_MAX || !slots[slot].error.title[0]) return NULL;
    return &slots[slot].error;
}

void bw_lua_report(u32 slot, lua_State *L, const char *phase)
{
    Slot *s = &slots[slot];
    const char *message = lua_type(L, -1) == LUA_TSTRING ? lua_tostring(L, -1) : "Lua error";
    snprintf(s->error.title, sizeof s->error.title, "Lua error | %s | %s", s->name, phase);
    snprintf(s->error.message, sizeof s->error.message, "%s", message);
    fprintf(stderr, "%s: %s\n", s->error.title, message);
}

void bw_lua_extension(BwLuaAttach init, void (*close)(void *))
{
    attach = init;
    detach = close;
}

void *bw_lua_context(u32 slot)
{
    return slot < BW_MOD_LOADER_MAX && slots[slot].live ? slots[slot].live->context : NULL;
}

/* Push the reason inside the protected call, even if a mod exhausted its heap. */
static int unloading(lua_State *L)
{
    Instance *i = lua_touserdata(L, 1);
    lua_rawgeti(L, LUA_REGISTRYINDEX, i->unload);
    lua_pushstring(L, lua_touserdata(L, 2));
    lua_call(L, 1, 0);
    return 0;
}

static void destroy(Instance *instance, const char *reason)
{
    if (!instance) return;
    if (instance->bindings.live && instance->unload != LUA_NOREF) {
        lua_State *L = instance->L;
        instance->bindings.busy = 1;
        instance->bindings.live = 0;
        bw_lua_budget(L);
        lua_pushcfunction(L, unloading);
        lua_pushlightuserdata(L, instance);
        lua_pushlightuserdata(L, (void *)reason);
        if (lua_pcall(L, 2, 0, 0))
            bw_lua_report(instance->bindings.slot, L, "OnUnload");
    }
    if (instance->bindings.patrol) {
        BwLuaRequest request = {0};
        bw_lua_service(instance->bindings.slot, LUA_PATROL_STOP, &request, NULL);
    }
    if (instance->context) detach(instance->context);
    if (instance->L) lua_close(instance->L);
    free(instance);
}

void bw_lua_stop(u32 slot)
{
    if (slot >= BW_MOD_LOADER_MAX) return;
    destroy(slots[slot].live, "stop");
    free(slots[slot].watch);
    slots[slot] = (Slot){0};
}

/* Lua supplies a type tag instead of the old size for new allocations. */
static void *limited_alloc(void *ud, void *ptr, size_t old, size_t size)
{
    size_t *used = ud;
    if (!ptr) old = 0;
    if (!size) {
        free(ptr);
        *used -= old;
        return NULL;
    }
    if (size > 4 * 1024 * 1024 - (*used - old)) return NULL;
    void *result = realloc(ptr, size);
    if (result) *used = *used - old + size;
    return result;
}

static void timeout(lua_State *L, lua_Debug *debug)
{
    (void)debug;
    luaL_error(L, "Lua script instruction limit");
}

void bw_lua_budget(lua_State *L)
{
    lua_sethook(L, timeout, LUA_MASKCOUNT, 200000);
}

BwLuaBindings *bw_lua_bindings(u32 slot)
{
    return slots[slot].live ? &slots[slot].live->bindings : NULL;
}

static int mod_string(lua_State *L)
{
    const char *key = luaL_checkstring(L, 1);
    const char *text = bw_mod_strings_get(lua_tostring(L, lua_upvalueindex(1)), key);
    lua_pushstring(L, text ? text : key);
    return 1;
}

/* Only regular, direct children of the mod directory. */
static u64 read_source(const char *path, char *bytes, size_t *size)
{
#ifdef _WIN32
    DWORD attrs = GetFileAttributesA(path);
    if (attrs == INVALID_FILE_ATTRIBUTES || (attrs & (FILE_ATTRIBUTE_DIRECTORY | FILE_ATTRIBUTE_REPARSE_POINT))) return 0;
#else
    struct stat st;
    if (lstat(path, &st) || !S_ISREG(st.st_mode)) return 0;
#endif
    FILE *f = fopen(path, "rb");
    if (!f) return 0;
    *size = fread(bytes, 1, MAX_BYTES + 1, f);
    int failed = ferror(f);
    fclose(f);
    if (failed || !*size || *size > MAX_BYTES) return 0;
    u64 hash = 14695981039346656037ULL;
    for (size_t i = 0; i < *size; ++i) hash = (hash ^ (u8)bytes[i]) * 1099511628211ULL;
    return hash;
}

static int load_source(lua_State *L, Watch *watch, const char *path)
{
    for (int i = 0; i < watch->count; i++) {
        Source *file = &watch->files[i];
        if (strcmp(file->path, path)) continue;
        if (!file->ref) return luaL_error(L, "cyclic require: %s", path);
        lua_rawgeti(L, LUA_REGISTRYINDEX, file->ref);
        return 1;
    }
    if (watch->count == MAX_FILES) return luaL_error(L, "too many Lua modules");
    Source *file = &watch->files[watch->count++];
    snprintf(file->path, sizeof file->path, "%s", path);
    size_t size;
    char *bytes = malloc(MAX_BYTES + 1);
    if (!bytes) return luaL_error(L, "out of memory");
    file->digest = read_source(path, bytes, &size);
    /* Lua truncates long chunk names before the filename. */
    const char *name = path;
    for (const char *c = path; *c; ++c)
        if (*c == '/' || *c == '\\') name = c + 1;
    char chunk[1202];
    snprintf(chunk, sizeof chunk, "@%s", name);
    int error = file->digest ? luaL_loadbufferx(L, bytes, size, chunk, "t") : 0;
    free(bytes);
    if (!file->digest) return luaL_error(L, "missing, empty or oversized Lua file: %s", path);
    if (error) return lua_error(L);
    lua_call(L, 0, 1);
    if (lua_isnil(L, -1)) {
        lua_pop(L, 1);
        lua_pushboolean(L, 1);
    }
    lua_pushvalue(L, -1);
    file->ref = luaL_ref(L, LUA_REGISTRYINDEX);
    return 1;
}

static int require_local(lua_State *L)
{
    Instance *i = lua_touserdata(L, lua_upvalueindex(1));
    size_t len;
    const char *name = luaL_checklstring(L, 1, &len);
    if (!i->mod || !len || len > 120 || strspn(name, "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_-") != len)
        return luaL_error(L, "require expects a local module name at load time");
    char path[1200];
    int n = snprintf(path, sizeof path, "%s/%s.lua", i->mod->root, name);
    if (n < 0 || (size_t)n >= sizeof path) return luaL_error(L, "path too long");
    return load_source(L, i->watch, path);
}

static int lifecycle(lua_State *L)
{
    Instance *i = lua_touserdata(L, lua_upvalueindex(1));
    int *ref = lua_toboolean(L, lua_upvalueindex(2)) ? &i->load : &i->unload;
    if (!i->mod || *ref != LUA_NOREF)
        return luaL_error(L, "register each lifecycle callback once at load time");
    luaL_checktype(L, 1, LUA_TFUNCTION);
    lua_pushvalue(L, 1);
    *ref = luaL_ref(L, LUA_REGISTRYINDEX);
    return 0;
}

static int on_frame(lua_State *L)
{
    Instance *i = lua_touserdata(L, lua_upvalueindex(1));
    luaL_checktype(L, 1, LUA_TFUNCTION);
    luaL_unref(L, LUA_REGISTRYINDEX, i->callback);
    lua_pushvalue(L, 1);
    i->callback = luaL_ref(L, LUA_REGISTRYINDEX);
    return 0;
}

/* Session is deliberately flat. Never share Lua objects between generations. */
static void copy_session(lua_State *L, Instance *old)
{
    lua_newtable(L);
    if (!old) return;
    lua_State *src = old->L;
    lua_rawgeti(src, LUA_REGISTRYINDEX, old->session);
    lua_pushnil(src);
    while (lua_next(src, -2)) {
        if (lua_type(src, -2) == LUA_TSTRING) {
            size_t n;
            const char *s = lua_tolstring(src, -2, &n);
            lua_pushlstring(L, s, n);
            switch (lua_type(src, -1)) {
            case LUA_TSTRING:
                s = lua_tolstring(src, -1, &n);
                lua_pushlstring(L, s, n);
                break;
            case LUA_TNUMBER:
                if (lua_isinteger(src, -1)) lua_pushinteger(L, lua_tointeger(src, -1));
                else lua_pushnumber(L, lua_tonumber(src, -1));
                break;
            case LUA_TBOOLEAN: lua_pushboolean(L, lua_toboolean(src, -1)); break;
            default: lua_pushnil(L);
            }
            lua_rawset(L, -3);
        }
        lua_pop(src, 1);
    }
    lua_pop(src, 1);
}

/* JSON objects become fresh Lua tables. Do not let profile preferences
 * mutate the manifest or leak through a failed reload. */
static void push_json(lua_State *L, BwJson value)
{
    int kind = bw_json_kind(value);
    luaL_checkstack(L, 5, "JSON nesting");
    if (kind == BW_JSON_OBJECT || kind == BW_JSON_ARRAY) {
        const char *cursor = NULL;
        BwJson key, item;
        int n = 0;
        lua_newtable(L);
        while (bw_json_next(value, &cursor, &key, &item)) {
            if (kind == BW_JSON_OBJECT) push_json(L, key);
            else lua_pushinteger(L, ++n);
            push_json(L, item);
            lua_rawset(L, -3);
        }
    } else if (kind == BW_JSON_STRING || kind == BW_JSON_NUMBER) {
        size_t size = (size_t)(value.e - value.s);
        char *buf = lua_newuserdatauv(L, size + 1, 0);
        if (kind == BW_JSON_STRING) {
            if (bw_json_string(value, buf, size + 1)) luaL_error(L, "invalid manifest string");
            lua_pushstring(L, buf);
        } else {
            memcpy(buf, value.s, size);
            buf[size] = 0;
            if (!lua_stringtonumber(L, buf)) luaL_error(L, "invalid manifest number");
        }
        lua_remove(L, -2);
    } else if (kind == BW_JSON_TRUE || kind == BW_JSON_FALSE) {
        lua_pushboolean(L, kind == BW_JSON_TRUE);
    } else lua_pushnil(L);
}

static void bind_manifest(lua_State *L, const BwModLua *mod)
{
    BwJson manifest, defaults, overrides;
    if (mod->json && !bw_json_parse(mod->json, strlen(mod->json), &manifest)) {
        push_json(L, manifest);
        lua_setfield(L, -2, "Manifest");
        if (bw_json_member(manifest, "settings", &defaults) && bw_json_kind(defaults) == BW_JSON_OBJECT)
            push_json(L, defaults);
        else lua_newtable(L);
    } else {
        lua_newtable(L);
        lua_pushstring(L, mod->name);
        lua_setfield(L, -2, "name");
        lua_pushstring(L, mod->ns);
        lua_setfield(L, -2, "state");
        lua_setfield(L, -2, "Manifest");
        lua_newtable(L);
    }
    if (mod->preferences && !bw_json_parse(mod->preferences, strlen(mod->preferences), &overrides)) {
        const char *cursor = NULL;
        BwJson key, value;
        while (bw_json_next(overrides, &cursor, &key, &value)) {
            push_json(L, key);
            lua_pushvalue(L, -1);
            int expected = lua_rawget(L, -3);
            lua_pop(L, 1);
            push_json(L, value);
            if (expected != LUA_TNIL && expected == lua_type(L, -1))
                lua_rawset(L, -3);
            else lua_pop(L, 2);
        }
    }
    lua_setfield(L, -2, "Settings");
}

static int initialize(lua_State *L)
{
    Instance *i = lua_touserdata(L, 1);
    Instance *old = lua_touserdata(L, 2);
    static const luaL_Reg libraries[] = {
        {"_G", luaopen_base}, {"math", luaopen_math}, {"string", luaopen_string},
        {"table", luaopen_table}, {"utf8", luaopen_utf8}, {NULL, NULL}
    };
    for (const luaL_Reg *lib = libraries; lib->name; lib++) {
        luaL_requiref(L, lib->name, lib->func, 1);
        lua_pop(L, 1);
    }
    const char *blocked[] = {"loadfile", "dofile", "load", "collectgarbage", "pcall", "xpcall",
                             "getmetatable", NULL};
    for (int j = 0; blocked[j]; j++) {
        lua_pushnil(L);
        lua_setglobal(L, blocked[j]);
    }
    lua_pushlightuserdata(L, i);
    lua_pushcclosure(L, require_local, 1);
    lua_setglobal(L, "require");
    lua_newtable(L);
    if (attach) i->context = attach(L);
    lua_pushstring(L, i->mod->name);
    lua_setfield(L, -2, "name");
    lua_pushstring(L, i->mod->ns);
    lua_setfield(L, -2, "namespace");
    lua_pushstring(L, i->mod->root);
    lua_pushcclosure(L, mod_string, 1);
    lua_setfield(L, -2, "GetString");
    lua_pushlightuserdata(L, i);
    lua_pushcclosure(L, on_frame, 1);
    lua_setfield(L, -2, "OnFrame");
    for (int load = 0; load <= 1; ++load) {
        lua_pushlightuserdata(L, i);
        lua_pushboolean(L, load);
        lua_pushcclosure(L, lifecycle, 2);
        lua_setfield(L, -2, load ? "OnLoad" : "OnUnload");
    }
    bw_lua_bind(&i->bindings, L, i->bindings.slot);
    bind_manifest(L, i->mod);
    copy_session(L, old);
    lua_pushvalue(L, -1);
    i->session = luaL_ref(L, LUA_REGISTRYINDEX);
    lua_setfield(L, -2, "Session");
    lua_setglobal(L, "Mod");
    load_source(L, i->watch, i->mod->path);
    if (i->load != LUA_NOREF) {
        lua_rawgeti(L, LUA_REGISTRYINDEX, i->load);
        lua_pushstring(L, old ? "reload" : "load");
        lua_call(L, 1, 0);
        luaL_unref(L, LUA_REGISTRYINDEX, i->load);
    }
    return 0;
}

static void reload(Slot *slot, const BwModLua *mod)
{
    Instance *i = calloc(1, sizeof(*i));
    if (!i) return;
    lua_State *L = i->L = lua_newstate(limited_alloc, &i->bytes);
    if (!L) { free(i); return; }
    i->callback = i->load = i->unload = LUA_NOREF;
    i->bindings.slot = (u32)(slot - slots);
    snprintf(slot->name, sizeof slot->name, "%s", mod->name);
    i->mod = mod;
    i->watch = slot->watch;
    memset(i->watch, 0, sizeof(Watch));
    lua_pushcfunction(L, initialize);
    lua_pushlightuserdata(L, i);
    lua_pushlightuserdata(L, slot->live);
    bw_lua_budget(L);
    int error = lua_pcall(L, 2, 0, 0);
    if (slot->live) lua_settop(slot->live->L, 0);
    if (error) {
        bw_lua_report(i->bindings.slot, L, slot->live ? "Reload failed" : "Load failed");
        destroy(i, NULL);
        return;
    }
    slot->error = (BwLuaError){0};
    i->mod = NULL;
    i->watch = NULL;
    destroy(slot->live, "reload");
    i->bindings.live = 1;
    slot->live = i;
}

static int changed(Watch *watch)
{
    if (!watch->count) return 1;
    char bytes[MAX_BYTES + 1];
    size_t size;
    for (int j = 0; j < watch->count; ++j) {
        Source *s = &watch->files[j];
        if (read_source(s->path, bytes, &size) != s->digest) return 1;
    }
    return 0;
}

void bw_lua_sync(u32 frame)
{
    for (u32 j = 0; j < BW_MOD_LOADER_MAX; ++j) {
        BwModLua mod;
        Slot *slot = &slots[j];
        if (!bw_mod_loader_lua(j, &mod)) {
            if (slot->watch) bw_lua_stop(j);
            continue;
        }
        if (slot->generation != mod.generation) {
            bw_lua_stop(j);
            slot->watch = calloc(1, sizeof(Watch));
            if (!slot->watch) continue;
            slot->generation = mod.generation;
            slot->last_poll = frame - 12;
        }
        if (frame - slot->last_poll >= 12) {
            slot->last_poll = frame;
            if (changed(slot->watch)) reload(slot, &mod);
        }
    }
}

void bw_lua_tick(void)
{
    bw_lua_sync(++tick);
    for (u32 j = 0; j < BW_MOD_LOADER_MAX; ++j) {
        Instance *i = slots[j].live;
        if (!i || i->callback == LUA_NOREF) continue;
        lua_State *L = i->L;
        bw_lua_budget(L);
        lua_rawgeti(L, LUA_REGISTRYINDEX, i->callback);
        lua_pushinteger(L, tick);
        i->bindings.busy = 1;
        int error = lua_pcall(L, 1, 0, 0);
        i->bindings.busy = 0;
        if (error) {
            bw_lua_report(j, L, "OnFrame");
            lua_pop(L, 1);
            luaL_unref(L, LUA_REGISTRYINDEX, i->callback);
            i->callback = LUA_NOREF;
        }
    }
}
