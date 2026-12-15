#pragma once
#include "types.h"

struct lua_State;
/* Attach receives Mod at the top of the stack and must leave it there. */
typedef void *(*BwLuaAttach)(struct lua_State *);
void bw_lua_extension(BwLuaAttach attach, void (*detach)(void *));
void *bw_lua_context(u32 slot);
void bw_lua_sync(u32 frame);
void bw_lua_tick(void);
void bw_lua_stop(u32 slot);

/* Owned by the runtime until the next successful reload or unload. */
typedef struct {
    char title[128];
    char message[512];
} BwLuaError;
const BwLuaError *bw_lua_error(u32 slot);
