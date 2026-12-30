#pragma once
#include "bindings.h"
#include "game.h"
#include <lauxlib.h>

static inline lua_Integer checked(lua_State *L, int index, int bits, int sign)
{
    lua_Integer n = luaL_checkinteger(L, index);
    if (bits < 64) {
        s64 limit = (s64)1 << (bits - sign);
        luaL_argcheck(L, n >= (sign ? -limit : 0) && n < limit, index, "integer out of range");
    }
    return n;
}

int bw_bind_battle(lua_State *L, BwLuaBindings *b, int id);
int bw_bind_regions(lua_State *L, BwLuaBindings *b, int id);
int bw_bind_field(lua_State *L, BwLuaBindings *b, int id);
void bw_bind_region_limits(lua_State *L);
