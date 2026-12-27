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
    int pause_view;
    int field_update, storage_blocked, fishing_roll;
    int live, busy, count, actors, update, watch_zones, reset_zone;
    BwLuaHook hooks[128];
} BwLuaBindings;

void bw_lua_bind(BwLuaBindings *b, lua_State *L, u32 slot);
BwLuaBindings *bw_lua_bindings(u32 slot);
/* Last supplying slot plus one, or zero if no VM exports this key. */
int bw_lua_lookup(const char *name, s32 key, s32 *out);
void bw_lua_budget(lua_State *L);
void bw_lua_bulk_budget(lua_State *L);
void bw_lua_report(u32 slot, lua_State *L, const char *phase);
int bw_lua_call(lua_State *L, int args, int results);
