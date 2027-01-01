/* Each slot owns one live Lua state. Build replacements off to the side,
 * including the optional UI, then swap only after the entry file returns. */
#include "runtime.h"
#include "bindings.h"
#include "game.h"
#include <lualib.h>
#include "mod_loader.h"
#include "mod_table.h"
#include "mod_strings.h"
#include "json_read.h"
#include "lua_imports.h"
#include <lauxlib.h>
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#ifdef _WIN32
#include <windows.h>
#else
#include <sys/stat.h>
#endif

#ifdef KANTO_REPORTS
#include "sha256.h"
extern void reports_lua(const char *, const char *, const char *, size_t);
extern void reports_context(int, int, int, int, const char *, int, const char *,
                            const char *, const char *, const char *);
extern void reports_game_event(unsigned, unsigned);
static int reported;

static int report_action(lua_State *L)
{
    int action = (int)lua_tointeger(L, 1);
    if (action >= 1 && action <= 5) reports_game_event(203, action);
    return 0;
}

static int report_context(lua_State *L)
{
    if (lua_isfunction(L, 9)) {
        lua_Debug info;
        lua_pushvalue(L, 9);
        if (lua_getinfo(L, ">S", &info) && info.source && info.source[0] == '@' && info.linedefined > 0) {
            lua_pushfstring(L, "%s:%d", info.source + 1, info.linedefined);
            lua_replace(L, 9);
        }
    }
    reports_context((int)lua_tointeger(L, 1), (int)lua_tointeger(L, 2), (int)lua_tointeger(L, 3),
                    (int)lua_tointeger(L, 4), lua_tostring(L, 5), lua_toboolean(L, 6), lua_tostring(L, 7),
                    lua_tostring(L, 8), lua_tostring(L, 9), lua_tostring(L, 10));
    return 0;
}

/* Keep hashes in the VM registry. Coroutines share it, while a failed
 * hot reload leaves the previous VM and its source hashes intact. */
static void remember_source(lua_State *L, const char *chunk, const char *hash)
{
    lua_getfield(L, LUA_REGISTRYINDEX, chunk);
    const char *previous = lua_tostring(L, -1);
    /* Debug metadata only identifies the basename. Never guess on a collision. */
    lua_pushstring(L, previous && strcmp(previous, hash) ? "-" : hash);
    lua_setfield(L, LUA_REGISTRYINDEX, chunk);
    lua_pop(L, 1);
}

static void report_stack(lua_State *L, lua_State *errors, int index)
{
    char trace[1536] = {0}, hashes[48 * 65 + 1] = {0};
    size_t written = 0;
    if (!lua_checkstack(errors, 1)) return;
    lua_Debug frame;
    size_t used = 0;
    for (int i = 0; i < 48 && lua_getstack(L, i, &frame); i++) {
        if (!lua_getinfo(L, "Sl", &frame) || frame.currentline < 1 || !frame.source || frame.source[0] != '@')
            continue;
        const char *file = frame.source + 1;
        size_t n = strlen(file);
        if (n < 5 || n > 100 || strcmp(file + n - 4, ".lua") ||
            strspn(file, "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_.-") != n)
            continue;
        if (used + n + 16 >= sizeof trace) break;
        lua_getfield(errors, LUA_REGISTRYINDEX, frame.source);
        const char *hash = lua_tostring(errors, -1);
        written += snprintf(hashes + written, sizeof hashes - written, "%s%s", used ? " " : "",
                            hash && strlen(hash) == 64 ? hash : "-");
        lua_pop(errors, 1);
        used +=
            snprintf(trace + used, sizeof trace - used, "%s%s:%d", used ? " " : "", file, frame.currentline);
    }
    if (used) {
        size_t length = 0;
        const char *message = lua_type(errors, index) == LUA_TSTRING ? lua_tolstring(errors, index, &length) : NULL;
        reports_lua(trace, hashes, message, length);
        reported = 1;
    }
}

static int error_handler(lua_State *L)
{
    if (!reported) report_stack(L, L, 1);
    return 1;
}
#endif

int bw_lua_call(lua_State *L, int args, int results)
{
#ifdef KANTO_REPORTS
    int base = lua_gettop(L) - args;
    lua_pushcfunction(L, error_handler);
    lua_insert(L, base);
    reported = 0;
    int status = lua_pcall(L, args, results, base);
    lua_remove(L, base);
    return status;
#else
    return lua_pcall(L, args, results, 0);
#endif
}

enum { MAX_FILES = 512, POLL_FILES = 32, MAX_BYTES = 65536 };
typedef struct {
    char path[1200];
    size_t root_len;
    u64 digest;
    int ref;
} Source;
typedef struct {
    Source *files;
    int count, capacity, cursor;
} Watch;

enum { MAX_PUBLICATIONS = 16, MAX_PUBLIC_BYTES = 256 * 1024 };
typedef struct {
    char topic[65];
    const char *data; /* Immutable string pinned by ref in its owner's registry. */
    size_t size;
    int ref;
} Publication;

typedef struct ExportTable {
    struct ExportTable *next;
    char name[BW_MOD_TABLE_NAME_MAX];
    int count;
    BwModTableRow rows[];
} ExportTable;
enum { MAX_EXPORTS = 32, MAX_ROWS = LUA_STORAGE_LIMIT / sizeof(BwModTableRow) };

typedef struct {
    lua_State *L;
    ExportTable *exports;
    size_t bytes;
    void *context;
    int callback, session, load, unload;
    int defer_reload;
    Publication publications[MAX_PUBLICATIONS];
    BwLuaBindings bindings;
    const BwModLua *mod;   /* only during initial evaluation */
    const BwModLua *importer; /* active source during nested require */
    Watch *watch;
} Instance;
typedef struct {
    Instance *live;
    Watch *watch;
    u64 generation;
    u32 last_poll;
    char language[3];
    int language_changed;
    char name[80];
    BwLuaError error;
} Slot;

static Slot slots[BW_MOD_LOADER_MAX];
/* All campaign VMs run on the game thread. A replacement VM must never
 * inherit a field lock held by the previous instance in the same slot. */
static Instance *scene_owner;

static void release_scene(Instance *i)
{
    if (scene_owner == i) scene_owner = NULL;
}

int bw_lua_scene_active(void) { return scene_owner != NULL; }

static int scene_lock(lua_State *L)
{
    Instance *i = lua_touserdata(L, lua_upvalueindex(1));
    luaL_checktype(L, 1, LUA_TBOOLEAN);
    if (!lua_toboolean(L, 1)) release_scene(i);
    else if (!scene_owner && i->bindings.live) scene_owner = i;
    else {
        lua_pushboolean(L, 0);
        return 1;
    }
    lua_pushboolean(L, 1);
    return 1;
}
static BwLuaAttach attach;
static void (*detach)(void *);
static u32 tick;

enum { LOG_CAPACITY = 256 };
static BwLuaLog entries[LOG_CAPACITY];
static unsigned next_entry, entry_count;

const BwLuaLog *bw_lua_log(unsigned age)
{
    if (age >= entry_count) return NULL;
    return &entries[(next_entry + LOG_CAPACITY - 1 - age) % LOG_CAPACITY];
}

const char *bw_lua_name(u32 slot)
{
    return slot < BW_MOD_LOADER_MAX && slots[slot].watch ? slots[slot].name : NULL;
}

static void record(u32 slot, int level, const char *context, const char *text)
{
    BwLuaLog *entry = &entries[next_entry];
    next_entry = (next_entry + 1) % LOG_CAPACITY;
    if (entry_count < LOG_CAPACITY) ++entry_count;
    entry->slot = slot;
    entry->level = level;
    snprintf(entry->name, sizeof entry->name, "%s", slots[slot].name);
    snprintf(entry->text, sizeof entry->text, "%s%s", context, text);
}

static void append(char *buf, size_t cap, const char *s)
{
    size_t n = strlen(buf);
    if (n < cap-1) snprintf(buf+n, cap-n, "%.*s", (int)(cap-n-1), s);
}

void (*bw_lua_test_marker)(const char *text);

static int console_print(lua_State *L)
{
    u32 slot = (u32)lua_tointeger(L, lua_upvalueindex(1));
    char buf[640] = {0};
    int count = lua_gettop(L);
    for (int j = 1; j <= count; ++j) {
        size_t len;
        const char *s = luaL_tolstring(L, j, &len);
        if (j > 1) {
            fputc('\t', stdout);
            append(buf, sizeof buf, "  ");
        }
        fwrite(s, 1, len, stdout);
        append(buf, sizeof buf, s);
        lua_pop(L, 1);
    }
    puts("");
    fflush(stdout);
    luaL_where(L, 1);
    if (bw_lua_test_marker && !strncmp(buf, "test:", 5)) bw_lua_test_marker(buf + 5);
    record(slot, BW_LUA_INFO, lua_tostring(L, -1), buf);
    return 0;
}

/* Show flat session values without following cycles or calling __tostring. */
static void value(lua_State *L, int index, char *out, size_t cap)
{
    int type = lua_type(L, index);
    if (type == LUA_TNUMBER || type == LUA_TSTRING) {
        lua_pushvalue(L, index);
        append(out, cap, lua_tostring(L, -1));
        lua_pop(L, 1);
    } else if (type == LUA_TBOOLEAN) {
        append(out, cap, lua_toboolean(L, index) ? "true" : "false");
    } else append(out, cap, lua_typename(L, type));
}

typedef struct {
    const char *source;
    char result[720];
} Command;

static int evaluate(lua_State *L)
{
    Command *cmd = lua_touserdata(L, 1);
    char expr[BW_LUA_INPUT + 8];
    snprintf(expr, sizeof expr, "return %s", cmd->source);
    int status = luaL_loadbufferx(L, expr, strlen(expr), "=console", "t");
    if (status == LUA_ERRSYNTAX) {
        lua_pop(L, 1);
        status = luaL_loadbufferx(L, cmd->source, strlen(cmd->source), "=console", "t");
    }
    if (status) return lua_error(L);
    lua_call(L, 0, LUA_MULTRET);
    luaL_checkstack(L, 4, "console");
    char *out = cmd->result;
    size_t cap = sizeof cmd->result;
    if (lua_gettop(L) == 1) append(out, cap, "OK");
    for (int j = 2; j <= lua_gettop(L) && strlen(out) < cap-1; ++j) {
        if (j > 2) append(out, cap, ", ");
        if (!lua_istable(L, j)) {
            value(L, j, out, cap);
            continue;
        }
        append(out, cap, "{");
        lua_pushnil(L);
        int n = 0;
        while (lua_next(L, j)) {
            if (++n > 32) {
                append(out, cap, ", ...");
                lua_pop(L, 2);
                break;
            }
            if (n > 1) append(out, cap, ", ");
            value(L, -2, out, cap);
            append(out, cap, "=");
            value(L, -1, out, cap);
            lua_pop(L, 1);
        }
        append(out, cap, "}");
    }
    return 0;
}

int bw_lua_eval(u32 slot, const char *source)
{
    if (slot >= BW_MOD_LOADER_MAX || !source || strlen(source) >= BW_LUA_INPUT) return 0;
    Instance *i = slots[slot].live;
    record(slot, BW_LUA_COMMAND, "> ", source);
    if (!i || i->bindings.busy) {
        record(slot, BW_LUA_ERROR, "console: ", "No available Lua state");
        return 0;
    }
    lua_State *L = i->L;
    Command cmd = {.source = source};
    i->bindings.busy = 1;
    bw_lua_budget(L);
    lua_pushcfunction(L, evaluate);
    lua_pushlightuserdata(L, &cmd);
    int status = lua_pcall(L, 1, 0, 0);
    i->bindings.busy = 0;
    if (status) {
        const char *s = lua_type(L, -1) == LUA_TSTRING ? lua_tostring(L, -1) : "Lua error";
        record(slot, BW_LUA_ERROR, "command: ", s);
        lua_pop(L, 1);
    } else record(slot, BW_LUA_COMMAND, "= ", cmd.result);
    return !status;
}

static int complete(lua_State *L)
{
    char *input = lua_touserdata(L, 1);
    char *start = input + strlen(input);
    while (start > input && strchr("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_.", start[-1])) --start;
    if (strncmp(start, "Mod.", 4)) {
        if (*start && !strncmp("Mod.", start, strlen(start)) && start-input+4 < BW_LUA_INPUT)
            strcpy(start, "Mod.");
        return 0;
    }
    lua_pushglobaltable(L);
    char *dot;
    while ((dot = strchr(start, '.'))) {
        lua_pushlstring(L, start, dot-start);
        if (lua_rawget(L, -2) != LUA_TTABLE) return 0;
        lua_remove(L, -2);
        start = dot+1;
    }
    char prefix[128] = {0}, choices[512] = {0};
    int matches = 0;
    lua_pushnil(L);
    while (lua_next(L, -2)) {
        if (lua_type(L, -2) == LUA_TSTRING) {
            const char *key = lua_tostring(L, -2);
            if (!strncmp(key, start, strlen(start)) && strlen(key) < sizeof prefix) {
                if (!matches++) strcpy(prefix, key);
                else {
                    size_t n = 0;
                    while (prefix[n] && prefix[n] == key[n]) ++n;
                    prefix[n] = 0;
                }
                append(choices, sizeof choices, key);
                append(choices, sizeof choices, "  ");
            }
        }
        lua_pop(L, 1);
    }
    if (matches && start-input+strlen(prefix) < BW_LUA_INPUT) strcpy(start, prefix);
    if (matches > 1) record((u32)lua_tointeger(L, 2), BW_LUA_COMMAND, "Tab: ", choices);
    return 0;
}

int bw_lua_complete(u32 slot, char input[BW_LUA_INPUT])
{
    Instance *i = slot < BW_MOD_LOADER_MAX ? slots[slot].live : NULL;
    if (!i || i->bindings.busy || !input) return 0;
    lua_State *L = i->L;
    lua_pushcfunction(L, complete);
    lua_pushlightuserdata(L, input);
    lua_pushinteger(L, slot);
    if (!lua_pcall(L, 2, 0, 0)) return 1;
    lua_pop(L, 1);
    return 0;
}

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
    char context[160];
    snprintf(context, sizeof context, "%s: ", phase);
    record(slot, BW_LUA_ERROR, context, message);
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
        if (bw_lua_call(L, 2, 0))
            bw_lua_report(instance->bindings.slot, L, "OnUnload");
    }
    if (instance->bindings.pause_view && reason) {
        BwLuaRequest request = {0};
        bw_lua_service(instance->bindings.slot, LUA_PAUSE_VIEW, &request, "");
    }
    if (instance->bindings.actors) {
        BwLuaRequest request = {0};
        bw_lua_service(instance->bindings.slot, LUA_ACTORS_CLEAR, &request, NULL);
    }
    release_scene(instance);
    if (instance->context) detach(instance->context);
    if (instance->L) lua_close(instance->L);
    free(instance);
}

void bw_lua_stop(u32 slot)
{
    if (slot >= BW_MOD_LOADER_MAX) return;
    destroy(slots[slot].live, "stop");
    if (slots[slot].watch) free(slots[slot].watch->files);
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
    if (size > 8 * 1024 * 1024 - (*used - old)) return NULL;
    void *result = realloc(ptr, size);
    if (result) *used = *used - old + size;
    return result;
}

static void timeout(lua_State *L, lua_Debug *debug)
{
    if (lua_getinfo(L, "Sl", debug) && debug->currentline > 0) {
        lua_pushfstring(L, "%s:%d: Lua script instruction limit", debug->short_src, debug->currentline);
        lua_error(L);
    }
    luaL_error(L, "Lua script instruction limit");
}

void bw_lua_budget(lua_State *L)
{
    lua_sethook(L, timeout, LUA_MASKCOUNT, 200000);
}

/* Infrequent operations can process large data sets. Keep frame callbacks bounded. */
void bw_lua_bulk_budget(lua_State *L)
{
    lua_sethook(L, timeout, LUA_MASKCOUNT, 1000000);
}

/* A campaign registers all its scenes and characters in one load. */
static void load_budget(lua_State *L)
{
    lua_sethook(L, timeout, LUA_MASKCOUNT, 4000000);
}

BwLuaBindings *bw_lua_bindings(u32 slot)
{
    return slots[slot].live ? &slots[slot].live->bindings : NULL;
}

/* Return only file and line metadata. Never expose stack values or the
 * debug library to mods. Level zero identifies the calling Lua line. */
static int source_location(lua_State *L)
{
    lua_Integer level = luaL_checkinteger(L, 1);
    luaL_argcheck(L, level >= 0 && level <= 32, 1, "expected level 0..32");
    lua_Debug frame;
    if (!lua_getstack(L, (int)level + 1, &frame) || !lua_getinfo(L, "Sl", &frame) ||
        frame.currentline <= 0 || !frame.source || frame.source[0] != '@') return 0;
    lua_pushfstring(L, "%s:%d", frame.source + 1, frame.currentline);
    return 1;
}

static int mod_string(lua_State *L)
{
    const char *key = luaL_checkstring(L, 1);
    const char *text = bw_mod_strings_get(lua_tostring(L, lua_upvalueindex(1)), key);
    lua_pushstring(L, text ? text : key);
    return 1;
}

/* Recheck every directory below the mod root, including on hot reload. */
static int read_local(const Source *file, char *bytes, size_t capacity, size_t *size)
{
    const char *path = file->path;
    char dir[1200];
    size_t length = strlen(path);
    for (size_t j = file->root_len + 1; j < length; ++j) {
        if (path[j] != '/') continue;
        memcpy(dir, path, j);
        dir[j] = 0;
#ifdef _WIN32
        DWORD attr = GetFileAttributesA(dir);
        if (attr == INVALID_FILE_ATTRIBUTES || !(attr & FILE_ATTRIBUTE_DIRECTORY) ||
            (attr & FILE_ATTRIBUTE_REPARSE_POINT)) return 0;
#else
        struct stat parent;
        if (lstat(dir, &parent) || !S_ISDIR(parent.st_mode)) return 0;
#endif
    }
#ifdef _WIN32
    DWORD attrs = GetFileAttributesA(path);
    if (attrs == INVALID_FILE_ATTRIBUTES || (attrs & (FILE_ATTRIBUTE_DIRECTORY | FILE_ATTRIBUTE_REPARSE_POINT))) return 0;
#else
    struct stat st;
    if (lstat(path, &st) || !S_ISREG(st.st_mode)) return 0;
#endif
    FILE *f = fopen(path, "rb");
    if (!f) return 0;
    *size = fread(bytes, 1, capacity, f);
    int failed = ferror(f);
    fclose(f);
    return !failed && *size && *size < capacity;
}

int bw_lua_read_asset(const char *root, const char *path, char *bytes, size_t capacity, size_t *size)
{
    if (strpbrk(path, ":\\")) return 0;
    for (const char *part = path; part; ) {
        const char *slash = strchr(part, '/');
        size_t n = slash ? (size_t)(slash - part) : strlen(part);
        if (!n || part[0] == '.' || part[n-1] == '.' || part[n-1] == ' ') return 0;
        part = slash ? slash + 1 : NULL;
    }
    Source file = {.root_len = strlen(root)};
    int n = snprintf(file.path, sizeof file.path, "%s/%s", root, path);
    return n > 0 && (size_t)n < sizeof file.path && read_local(&file, bytes, capacity, size);
}

static u64 read_source(const Source *file, char *bytes, size_t *size)
{
    if (!read_local(file, bytes, MAX_BYTES + 1, size)) return 0;
    u64 hash = 14695981039346656037ULL;
    for (size_t i = 0; i < *size; ++i) hash = (hash ^ (u8)bytes[i]) * 1099511628211ULL;
    return hash;
}

static int load_source(lua_State *L, Instance *instance, const BwModLua *source, const char *path, int module)
{
    Watch *watch = instance->watch;
    const char *root = source->root;
    for (int i = 0; i < watch->count; i++) {
        Source *file = &watch->files[i];
        if (strcmp(file->path, path)) continue;
        if (!file->ref) return luaL_error(L, "cyclic require: %s", path);
        lua_rawgeti(L, LUA_REGISTRYINDEX, file->ref);
        return 1;
    }
    if (watch->count == MAX_FILES) return luaL_error(L, "too many Lua modules");
    if (watch->count == watch->capacity) {
        int capacity = watch->capacity ? watch->capacity * 2 : 8;
        Source *files = realloc(watch->files, sizeof(*files) * capacity);
        if (!files) return luaL_error(L, "out of memory");
        watch->files = files;
        watch->capacity = capacity;
    }
    /* A nested require can move files during lua_call. Keep the index. */
    int index = watch->count++;
    Source *file = &watch->files[index];
    *file = (Source){.root_len = strlen(root)};
    snprintf(file->path, sizeof file->path, "%s", path);
    size_t size;
    char *bytes = malloc(MAX_BYTES + 1);
    if (!bytes) return luaL_error(L, "out of memory");
    file->digest = read_source(file, bytes, &size);
    /* Lua truncates long chunk names before the filename. */
    const char *name = path;
    for (const char *c = path; *c; ++c)
        if (*c == '/' || *c == '\\') name = c + 1;
    char chunk[1202];
    snprintf(chunk, sizeof chunk, "@%s", name);
    int error = file->digest ? luaL_loadbufferx(L, bytes, size, chunk, "t") : 0;
#ifdef KANTO_REPORTS
    char hash[65];
    if (file->digest) {
        BwSha256 sha;
        u8 digest[32];
        bw_sha256_start(&sha);
        bw_sha256_add(&sha, bytes, size);
        bw_sha256_end(&sha, digest);
        bw_sha256_hex(digest, hash);
    }
#endif
    free(bytes);
    if (!file->digest) return luaL_error(L, "missing, empty or oversized Lua file: %s", path);
    if (error) {
#ifdef KANTO_REPORTS
        /* The compiler prefixes syntax errors with our basename and line. */
        const char *message = lua_tostring(L, -1);
        int line = 0;
        if (message && !strncmp(message, name, strlen(name)) &&
            sscanf(message + strlen(name), ":%d:", &line) == 1 && line > 0) {
            char trace[128];
            snprintf(trace, sizeof trace, "%.100s:%d", name, line);
            reports_lua(trace, hash, message, lua_rawlen(L, -1));
            reported = 1;
        }
#endif
        return lua_error(L);
    }
#ifdef KANTO_REPORTS
    remember_source(L, chunk, hash);
#endif
    if (module) lua_pushvalue(L, 1); /* Standard require passes the full module name. */
    /* Restore the caller even when a nested load fails in a coroutine. */
    const BwModLua *previous = instance->importer;
    instance->importer = source;
    int status = bw_lua_call(L, module, 1);
    instance->importer = previous;
    if (status != LUA_OK) return lua_error(L);
    if (lua_isnil(L, -1)) {
        lua_pop(L, 1);
        lua_pushboolean(L, 1);
    }
    lua_pushvalue(L, -1);
    watch->files[index].ref = luaL_ref(L, LUA_REGISTRYINDEX);
    return 1;
}

static int require_from(lua_State *L, Instance *i, const BwModLua *source, int arg)
{
    size_t len;
    const char *name = luaL_checklstring(L, arg, &len);
    if (!len || len > 120 || name[0] == '.' || name[len-1] == '.' ||
        strstr(name, "..") || strspn(name, "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_-.") != len)
        return luaL_error(L, "require expects a local module name at load time");
    char path[1200];
    char module[121];
    for (size_t j = 0; j < len; ++j) module[j] = name[j] == '.' ? '/' : name[j];
    module[len] = 0;
    int n = snprintf(path, sizeof path, "%s/%s.lua", source->root, module);
    if (n < 0 || (size_t)n >= sizeof path) return luaL_error(L, "path too long");
    return load_source(L, i, source, path, 1);
}

/* IDs may contain dots. Scope each nested import to the manifest of the
 * source being evaluated. The editable Mod.Manifest is never authoritative. */
static size_t import_prefix(const BwModLua *source, const char *path, int exact, BwJson *minimum)
{
    BwJson manifest, list, key, value;
    if (!source->json || bw_json_parse(source->json, strlen(source->json), &manifest)) return 0;
    size_t best = 0;
    char name[65];
    const char *cursor = NULL;
    if (bw_json_member(manifest, "dependencies", &list)) {
        while (bw_json_next(list, &cursor, &key, &value)) {
            if (bw_json_string(value, name, sizeof name)) continue;
            size_t n = strlen(name);
            if (n > best && !strncmp(name, path, n) && path[n] == (exact ? 0 : '.')) best = n;
        }
    }
    /* A source library may compose its own public modules. */
    if (bw_json_member(manifest, "library", &value) && bw_json_member(manifest, "id", &key)
        && !bw_json_string(key, name, sizeof name)) {
        size_t n = strlen(name);
        if (n > best && !strncmp(name, path, n) && path[n] == (exact ? 0 : '.')) best = n;
    }
    cursor = NULL;
    if (bw_json_member(manifest, "luaImports", &list)) {
        while (bw_json_next(list, &cursor, &key, &value)) {
            if (bw_json_string(key, name, sizeof name)) continue;
            size_t n = strlen(name);
            if (n >= best && !strncmp(name, path, n) && path[n] == (exact ? 0 : '.')) {
                best = n;
                *minimum = value;
            }
        }
    }
    return best;
}

static int compatible_release(BwJson manifest, BwJson minimum)
{
    if (!minimum.s) return 1;
    char version[20];
    unsigned need[3], have[3];
    BwJson v;
    if (bw_json_string(minimum, version, sizeof version)) return 0;
    if (!strcmp(version, "*")) return 1;
    if (!bw_lua_release(version, need) || !bw_json_member(manifest, "version", &v) ||
        bw_json_string(v, version, sizeof version) || !bw_lua_release(version, have)) return 0;
    return have[0] == need[0] && (have[1] > need[1] ||
        (have[1] == need[1] && have[2] >= need[2]));
}

static size_t find_import(lua_State *L, Instance *i, const char *path, int optional, BwModLua *provider)
{
    BwJson minimum = {0};
    size_t prefix = import_prefix(i->importer ? i->importer : i->mod, path, optional, &minimum);
    if (!prefix) return optional ? 0 : luaL_error(L, "undeclared Lua dependency: %s", path);
    char id[65];
    memcpy(id, path, prefix);
    id[prefix] = 0;
    for (u32 j = 0; j < i->bindings.slot; ++j) {
        BwJson manifest = {0}, value;
        char name[96];
        if (!bw_mod_loader_lua(j, provider)) continue;
        const char *candidate = provider->ns;
        if (provider->json && !bw_json_parse(provider->json, strlen(provider->json), &manifest) &&
            bw_json_member(manifest, "id", &value) && !bw_json_string(value, name, sizeof name))
            candidate = name;
        if (strcmp(candidate, id)) continue;
        if (compatible_release(manifest, minimum)) return prefix;
        return optional ? 0 : luaL_error(L, "incompatible Lua dependency: %s", id);
    }
    return optional ? 0 : luaL_error(L, "missing Lua dependency: %s", id);
}

static int has_library(lua_State *L)
{
    Instance *i = lua_touserdata(L, lua_upvalueindex(1));
    if (!i->mod) return luaL_error(L, "check libraries during initialization");
    BwModLua provider;
    size_t len;
    const char *id = luaL_checklstring(L, 1, &len);
    lua_pushboolean(L, strlen(id) == len && find_import(L, i, id, 1, &provider));
    return 1;
}

static int resolve_module(lua_State *L)
{
    Instance *i = lua_touserdata(L, lua_upvalueindex(1));
    if (!i->mod) return luaL_error(L, "require is only available at load time");
    size_t len;
    const char *path = luaL_checklstring(L, 1, &len);
    if (strncmp(path, "mods.", 5))
        return require_from(L, i, i->mod, 1);
    if (strlen(path) != len) return luaL_error(L, "invalid module name");
    path += 5;
    BwModLua provider;
    size_t prefix = find_import(L, i, path, 0, &provider);
    lua_pushstring(L, path + prefix + 1);
    return require_from(L, i, &provider, -1);
}

/* Keep loaded module exports available to in-game debug commands without
 * allowing any new file access after initialization. The private source
 * cache remains authoritative even if a script edits Mod.Loaded. */
static int require_module(lua_State *L)
{
    resolve_module(L);
    lua_pushvalue(L, 1);
    lua_pushvalue(L, -2);
    lua_rawset(L, lua_upvalueindex(2));
    return 1;
}

static const char *table_name(lua_State *L)
{
    size_t n;
    const char *name = luaL_checklstring(L, 1, &n);
    luaL_argcheck(L, n > 0 && n < BW_MOD_TABLE_NAME_MAX && strlen(name) == n, 1, "expected table name of 1..31 bytes");
    return name;
}

static int read_table(lua_State *L)
{
    Instance *i = lua_touserdata(L, lua_upvalueindex(1));
    BwLuaRequest r = {0};
    strcpy((char *)r.args, table_name(L));
    BwModTableRow *rows = lua_newuserdatauv(L, LUA_STORAGE_LIMIT, 0);
    if (!bw_lua_service(i->bindings.slot, LUA_TABLE_ROWS, &r, (char *)rows)) {
        lua_pushnil(L);
        return 1;
    }
    if (r.result < 0 || r.result > LUA_STORAGE_LIMIT || r.result % sizeof *rows)
        return luaL_error(L, "invalid table data");
    int count = (int)r.result / sizeof *rows;
    lua_createtable(L, 0, count);
    for (int j = 0; j < count; ++j) {
        lua_pushinteger(L, rows[j].value);
        lua_rawseti(L, -2, rows[j].key);
    }
    return 1;
}

static int compare_rows(const void *a, const void *b)
{
    s32 x = ((const BwModTableRow *)a)->key, y = ((const BwModTableRow *)b)->key;
    return (x > y) - (x < y);
}

static s32 table_integer(lua_State *L, int index)
{
    lua_Integer n = lua_tointeger(L, index);
    if (!lua_isinteger(L, index) || n < INT32_MIN || n > INT32_MAX)
        luaL_error(L, "table keys and values must be signed 32-bit integers");
    return (s32)n;
}

static int export_table(lua_State *L)
{
    Instance *i = lua_touserdata(L, lua_upvalueindex(1));
    if (!i->mod) return luaL_error(L, "export tables during initialization");
    const char *name = table_name(L);
    luaL_checktype(L, 2, LUA_TTABLE);
    int tables = 0;
    for (ExportTable *t = i->exports; t; t = t->next) {
        if (!strcmp(t->name, name)) return luaL_error(L, "duplicate table export: %s", name);
        ++tables;
    }
    if (tables == MAX_EXPORTS) return luaL_error(L, "too many exported tables");
    int count = 0;
    lua_pushnil(L);
    while (lua_next(L, 2)) {
        if (++count > MAX_ROWS) return luaL_error(L, "table exceeds 8192 entries");
        lua_pop(L, 1);
    }
    /* Pin the independent copy in this VM, charging its memory budget.
     * The native lookup never enters Lua, including during a nested host call. */
    ExportTable *t = lua_newuserdatauv(L, sizeof *t + count * sizeof *t->rows, 0);
    t->count = 0;
    strcpy(t->name, name);
    lua_pushnil(L);
    while (lua_next(L, 2)) {
        t->rows[t->count++] = (BwModTableRow){table_integer(L, -2), table_integer(L, -1)};
        lua_pop(L, 1);
    }
    qsort(t->rows, t->count, sizeof *t->rows, compare_rows);
    luaL_ref(L, LUA_REGISTRYINDEX);
    t->next = i->exports;
    i->exports = t;
    return 0;
}

int bw_lua_lookup(const char *name, s32 key, s32 *out)
{
    for (int j = BW_MOD_LOADER_MAX - 1; j >= 0; --j) {
        Instance *i = slots[j].live;
        if (!i) continue;
        for (const ExportTable *t = i->exports; t; t = t->next) {
            if (strcmp(t->name, name)) continue;
            const BwModTableRow *row = bw_mod_table_row(t->rows, t->count, key);
            if (row) { *out = row->value; return j + 1; }
            break;
        }
    }
    return 0;
}

static const char *publication_topic(lua_State *L)
{
    size_t len;
    const char *topic = luaL_checklstring(L, 1, &len);
    luaL_argcheck(L, len && len <= 64 && strlen(topic) == len, 1, "expected a topic of 1..64 bytes");
    return topic;
}

static int publish(lua_State *L)
{
    Instance *i = lua_touserdata(L, lua_upvalueindex(1));
    const char *topic = publication_topic(L);
    Publication *slot = NULL;
    for (int j = 0; j < MAX_PUBLICATIONS; ++j) {
        Publication *p = &i->publications[j];
        if (!p->ref && !slot) slot = p;
        if (!strcmp(p->topic, topic)) { slot = p; break; }
    }
    if (lua_isnil(L, 2)) {
        if (slot && slot->ref) {
            luaL_unref(L, LUA_REGISTRYINDEX, slot->ref);
            *slot = (Publication){0};
        }
        return 0;
    }
    if (!slot) return luaL_error(L, "too many publication topics");
    luaL_checktype(L, 2, LUA_TSTRING);
    size_t size;
    const char *data = lua_tolstring(L, 2, &size);
    luaL_argcheck(L, size <= MAX_PUBLIC_BYTES, 2, "publication exceeds 256 KiB");
    lua_pushvalue(L, 2);
    int ref = luaL_ref(L, LUA_REGISTRYINDEX);
    if (slot->ref) luaL_unref(L, LUA_REGISTRYINDEX, slot->ref);
    *slot = (Publication){.data = data, .size = size, .ref = ref};
    strcpy(slot->topic, topic);
    return 0;
}

static int published(lua_State *L)
{
    const char *topic = publication_topic(L);
    lua_newtable(L);
    int count = 0;
    /* Only the committed VM is visible. A failed reload cannot leak a partial
     * snapshot. Copy bytes in the reader's heap without entering the writer. */
    for (u32 j = 0; j < BW_MOD_LOADER_MAX; ++j) {
        Instance *i = slots[j].live;
        if (!i) continue;
        for (int k = 0; k < MAX_PUBLICATIONS; ++k) {
            const Publication *p = &i->publications[k];
            if (strcmp(p->topic, topic)) continue;
            BwModLua mod;
            if (!bw_mod_loader_lua(j, &mod)) break;
            lua_createtable(L, 0, 2);
            lua_pushstring(L, mod.ns);
            lua_setfield(L, -2, "source");
            lua_pushlstring(L, p->data, p->size);
            lua_setfield(L, -2, "data");
            lua_rawseti(L, -2, ++count);
            break;
        }
    }
    return 1;
}

static int defer_reload(lua_State *L)
{
    Instance *i = lua_touserdata(L, lua_upvalueindex(1));
    luaL_checktype(L, 1, LUA_TBOOLEAN);
    i->defer_reload = lua_toboolean(L, 1);
    return 0;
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
        else if (mod->preferences && bw_json_member(manifest, "settings", &defaults) &&
                 bw_json_kind(defaults) == BW_JSON_STRING &&
                 !bw_json_parse(mod->preferences, strlen(mod->preferences), &overrides)) {
            push_json(L, overrides);
            lua_setfield(L, -2, "Settings");
            return;
        } else lua_newtable(L);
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

/* Lua inherits the instruction hook when a thread is created, but its
 * counter otherwise accumulates across yields, including long walks. */
static int resume_coroutine(lua_State *L)
{
    lua_State *co = lua_tothread(L, 1);
    if (co && lua_status(co) == LUA_YIELD) bw_lua_budget(co);
    int argc = lua_gettop(L);
    lua_pushvalue(L, lua_upvalueindex(1));
    lua_insert(L, 1);
    lua_call(L, argc, LUA_MULTRET);
#ifdef KANTO_REPORTS
    if (co && !lua_toboolean(L, 1) && lua_status(co) > LUA_YIELD) report_stack(co, L, 2);
#endif
    return lua_gettop(L);
}

static int initialize(lua_State *L)
{
    Instance *i = lua_touserdata(L, 1);
    Instance *old = lua_touserdata(L, 2);
    static const luaL_Reg libraries[] = {
        {"_G", luaopen_base}, {"math", luaopen_math}, {"string", luaopen_string},
        {"table", luaopen_table}, {"utf8", luaopen_utf8},
        {"coroutine", luaopen_coroutine}, {NULL, NULL}
    };
    for (const luaL_Reg *lib = libraries; lib->name; lib++) {
        luaL_requiref(L, lib->name, lib->func, 1);
        lua_pop(L, 1);
    }
    lua_getglobal(L, "coroutine");
    lua_getfield(L, -1, "resume");
    lua_pushcclosure(L, resume_coroutine, 1);
    lua_setfield(L, -2, "resume");
    lua_pop(L, 1);
    const char *blocked[] = {"loadfile", "dofile", "load", "collectgarbage", "pcall", "xpcall",
                             "getmetatable", NULL};
    for (int j = 0; blocked[j]; j++) {
        lua_pushnil(L);
        lua_setglobal(L, blocked[j]);
    }
    lua_pushinteger(L, i->bindings.slot);
    lua_pushcclosure(L, console_print, 1);
    lua_setglobal(L, "print");
    lua_newtable(L);
    if (attach) i->context = attach(L, i->mod->root);
    lua_newtable(L);
    lua_pushlightuserdata(L, i);
    lua_pushvalue(L, -2);
    lua_pushcclosure(L, require_module, 2);
    lua_setglobal(L, "require");
    lua_setfield(L, -2, "Loaded");
    lua_pushlightuserdata(L, i);
    lua_pushcclosure(L, has_library, 1);
    lua_setfield(L, -2, "HasLibrary");
#ifdef KANTO_REPORTS
    if (!strcmp(i->mod->ns, "kanto-lab")) {
        lua_pushcfunction(L, report_context);
        lua_setfield(L, -2, "ReportContext");
        lua_pushcfunction(L, report_action);
        lua_setfield(L, -2, "ReportAction");
    }
#endif
    lua_pushcfunction(L, source_location);
    lua_setfield(L, -2, "SourceLocation");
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
    lua_pushlightuserdata(L, i);
    lua_pushcclosure(L, scene_lock, 1);
    lua_setfield(L, -2, "SceneLock");
    lua_pushlightuserdata(L, i);
    lua_pushcclosure(L, defer_reload, 1);
    lua_setfield(L, -2, "DeferReload");
    lua_pushlightuserdata(L, i);
    lua_pushcclosure(L, read_table, 1);
    lua_setfield(L, -2, "ReadTable");
    lua_pushlightuserdata(L, i);
    lua_pushcclosure(L, export_table, 1);
    lua_setfield(L, -2, "ExportTable");
    lua_pushlightuserdata(L, i);
    lua_pushcclosure(L, publish, 1);
    lua_setfield(L, -2, "Publish");
    lua_pushcfunction(L, published);
    lua_setfield(L, -2, "Published");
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
    load_source(L, i, i->mod, i->mod->path, 0);
    if (i->load != LUA_NOREF) {
        lua_rawgeti(L, LUA_REGISTRYINDEX, i->load);
        lua_pushstring(L, old ? "reload" : "load");
        lua_call(L, 1, 0);
        luaL_unref(L, LUA_REGISTRYINDEX, i->load);
    }
    return 0;
}

static int reload(Slot *slot, const BwModLua *mod)
{
    Instance *i = calloc(1, sizeof(*i));
    if (!i) return 0;
    lua_State *L = i->L = lua_newstate(limited_alloc, &i->bytes);
    if (!L) { free(i); return 0; }
    /* A campaign can retain several MiB in registered scenes. Collect
     * temporary screen buffers before a doubling would hit the VM cap. */
    lua_gc(L, LUA_GCINC, 115, 300, 13);
    i->callback = i->load = i->unload = LUA_NOREF;
    i->bindings.slot = (u32)(slot - slots);
    snprintf(slot->name, sizeof slot->name, "%s", mod->name);
    i->mod = mod;
    i->watch = slot->watch;
    i->watch->count = i->watch->cursor = 0;
    lua_pushcfunction(L, initialize);
    lua_pushlightuserdata(L, i);
    lua_pushlightuserdata(L, slot->live);
    load_budget(L);
    int error = bw_lua_call(L, 2, 0);
    if (slot->live) lua_settop(slot->live->L, 0);
    if (error) {
        bw_lua_report(i->bindings.slot, L, slot->live ? "Reload failed" : "Load failed");
        destroy(i, NULL);
        return 0;
    }
    slot->error = (BwLuaError){0};
    i->mod = NULL;
    i->watch = NULL;
    destroy(slot->live, "reload");
    i->bindings.live = 1;
    slot->live = i;
    return 1;
}

/* A removed mod directory is handled by the slower manifest poll. Keep
 * reporting missing scripts when the mod itself is still installed. */
static int missing_watched_root(const Source *file)
{
    const char *folder = getenv("EIDOS_WATCH_MODS");
    if (!folder || !*folder) return 0;
    size_t n = strlen(folder);
    if (file->root_len <= n || file->root_len >= sizeof file->path ||
        strncmp(file->path, folder, n) || file->path[n] != '/') return 0;
    char root[sizeof file->path];
    memcpy(root, file->path, file->root_len);
    root[file->root_len] = 0;
#ifdef _WIN32
    return GetFileAttributesA(root) == INVALID_FILE_ATTRIBUTES;
#else
    struct stat st;
    return stat(root, &st) != 0;
#endif
}

static int changed(Watch *watch)
{
    if (!watch->count) return 1;
    char bytes[MAX_BYTES + 1];
    size_t size;
    for (int j = 0; j < watch->count && j < POLL_FILES; ++j) {
        Source *s = &watch->files[watch->cursor++];
        if (watch->cursor == watch->count) watch->cursor = 0;
        u64 digest = read_source(s, bytes, &size);
        if (digest != s->digest && (digest || !missing_watched_root(s))) return 1;
    }
    return 0;
}

void bw_lua_sync(u32 frame)
{
    for (u32 j = 0; j < BW_MOD_LOADER_MAX; ++j) {
        BwModLua mod;
        Slot *slot = &slots[j];
        if (!bw_mod_loader_lua(j, &mod) || !*mod.path) {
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
        /* Explicit sync after closing Settings. Rebuild cached Lua labels via
         * the normal hot reload, preserving session data and other mods. */
        if (frame == 0 || !slot->language[0]) {
            const char *language = bw_catalog_language(mod.root);
            if (strcmp(language, slot->language)) {
                snprintf(slot->language, sizeof slot->language, "%s", language);
                slot->language_changed = slot->live != NULL;
            }
        }
        /* A suspended Lua stack cannot migrate to a new VM. */
        if (slot->live && slot->live->defer_reload) continue;
        if (slot->language_changed) {
            slot->language_changed = 0;
            reload(slot, &mod);
        } else if (frame - slot->last_poll >= 12) {
            slot->last_poll = frame;
#if defined(EIDOS_KANTO_CHANNEL) || defined(EIDOS_KANTO_PORTABLE)
            /* The launcher installs a complete revision before starting the game.
             * A transient read failure must not reload a running campaign. */
            if (slot->live && (strstr(mod.root, "/.mods/") || strstr(mod.root, "\\.mods\\") ||
                               !strncmp(mod.root, ".mods/", 6) || !strncmp(mod.root, ".mods\\", 6))) continue;
#endif
            if (changed(slot->watch)) reload(slot, &mod);
        }
    }
}

void bw_lua_tick(void)
{
    bw_lua_sync(++tick);
    for (u32 j = 0; j < BW_MOD_LOADER_MAX; ++j) {
        Instance *i = slots[j].live;
        if (!i) continue;
        lua_State *L = i->L;
        if (!i->bindings.storage_blocked && (i->bindings.actors || i->bindings.watch_zones)) {
            bw_lua_budget(L);
            lua_rawgeti(L, LUA_REGISTRYINDEX, i->bindings.update);
            i->bindings.busy = 1;
            lua_pushboolean(L, i->bindings.reset_zone);
            i->bindings.reset_zone = 0;
            if (bw_lua_call(L, 1, 0)) {
                bw_lua_report(j, L, "NPC");
                lua_pop(L, 1);
            }
            i->bindings.busy = 0;
        }
        if (i->bindings.field_update) {
            bw_lua_budget(L);
            lua_rawgeti(L, LUA_REGISTRYINDEX, i->bindings.field_update);
            i->bindings.busy = 1;
            if (bw_lua_call(L, 0, 0)) {
                i->defer_reload = 0;
                release_scene(i);
                bw_lua_report(j, L, "Field");
                lua_pop(L, 1);
            }
            i->bindings.busy = 0;
        }
        if (i->bindings.storage_blocked || i->callback == LUA_NOREF) continue;
        bw_lua_budget(L);
        lua_rawgeti(L, LUA_REGISTRYINDEX, i->callback);
        lua_pushinteger(L, tick);
        i->bindings.busy = 1;
        int error = bw_lua_call(L, 1, 0);
        i->bindings.busy = 0;
        if (error) {
            i->defer_reload = 0;
            bw_lua_report(j, L, "OnFrame");
            lua_pop(L, 1);
            luaL_unref(L, LUA_REGISTRYINDEX, i->callback);
            i->callback = LUA_NOREF;
        }
    }
}

int bw_lua_reload(u32 slot)
{
    BwModLua mod;
    if (slot >= BW_MOD_LOADER_MAX || !slots[slot].watch ||
        !bw_mod_loader_lua(slot, &mod)) return 0;
    return reload(&slots[slot], &mod);
}
