#pragma once
#include "types.h"
#include <lua.h>

typedef struct {
    int vm; /* -1 for an event */
    u32 key;
    int ref;
} BwLuaHook;

typedef struct {
    lua_State *L;
    u32 slot;
    int quest_update, quest_blocked, fishing_roll;
    int live, busy, count, actors, update, watch_zones, reset_zone;
    BwLuaHook hooks[128];
} BwLuaBindings;

void bw_lua_bind(BwLuaBindings *b, lua_State *L, u32 slot);
BwLuaBindings *bw_lua_bindings(u32 slot);
void bw_lua_budget(lua_State *L);
void bw_lua_bulk_budget(lua_State *L);
void bw_lua_report(u32 slot, lua_State *L, const char *phase);
