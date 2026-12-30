#pragma once
#include "types.h"
#include <stddef.h>

struct lua_State;
/* Attach receives Mod at the top of the stack and must leave it there. */
typedef void *(*BwLuaAttach)(struct lua_State *, const char *root);
int bw_lua_read_asset(const char *root, const char *path, char *bytes, size_t capacity, size_t *size);
void bw_lua_extension(BwLuaAttach attach, void (*detach)(void *));
void *bw_lua_context(u32 slot);
void bw_lua_sync(u32 frame);
void bw_lua_tick(void);
/* Whether a mod's scene holds the field (Mod.SceneLock). */
int bw_lua_scene_active(void);
extern void (*bw_lua_test_marker)(const char *text);
void bw_lua_stop(u32 slot);

/* Owned by the runtime until the next successful reload or unload. */
typedef struct {
    char title[128];
    char message[512];
} BwLuaError;
const BwLuaError *bw_lua_error(u32 slot);

/* Game thread only. Log entries are borrowed until the next append. */
enum { BW_LUA_INFO = 1, BW_LUA_ERROR, BW_LUA_COMMAND, BW_LUA_INPUT = 512 };
typedef struct {
    u32 slot;
    int level;
    char name[80], text[768];
} BwLuaLog;
const BwLuaLog *bw_lua_log(unsigned age);
const char *bw_lua_name(u32 slot);
int bw_lua_eval(u32 slot, const char *source);
/* Replace the last SDK identifier with its longest unambiguous prefix. */
int bw_lua_complete(u32 slot, char input[BW_LUA_INPUT]);

/* Game thread, outside any callback. Reuse the normal atomic reload path. */
int bw_lua_reload(u32 slot);
const char *bw_lua_event_name(u32 kind);
