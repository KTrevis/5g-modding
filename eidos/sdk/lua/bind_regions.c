#include "bind_access.h"
#include <string.h>
#include "map_regions.h"
#include "region_assets.h"

_Static_assert(sizeof(BwMapRegion)*BW_REGION_MAX <= LUA_STORAGE_LIMIT, "registry exceeds Lua bridge");

int bw_bind_regions(lua_State *L, BwLuaBindings *b, int id)
{
    BwLuaRequest r = {0};
    char *bytes = NULL;
    char text[LUA_TEXT_CAP];
    switch (id) {
    case LUA_REGION_STATE:
        r.args[0] = checked(L, 1, 8, 0);
        r.args[1] = lua_isnoneornil(L, 2) ? -1 : checked(L, 2, 32, 0);
        break;
    case LUA_MAP_MARKERS: {
        size_t length;
        const char *key = luaL_checklstring(L, 1, &length);
        luaL_argcheck(L, length && length < 24 && !memchr(key, 0, length), 1, "invalid map ID");
        memcpy(r.args, key, length);
        BwMarkerPosition points[BW_REGION_MARKERS];
        if (!bw_lua_service(b->slot, id, &r, (char *)points) || (u64)r.result > sizeof points) return 0;
        int count = (int)r.result / sizeof *points;
        lua_createtable(L, count, 0);
        for (int i = 0; i < count; ++i) {
            lua_createtable(L, 0, 3);
            lua_pushinteger(L, points[i].zone); lua_setfield(L, -2, "zone");
            lua_pushinteger(L, points[i].x); lua_setfield(L, -2, "x");
            lua_pushinteger(L, points[i].y); lua_setfield(L, -2, "y");
            lua_seti(L, -2, i+1);
        }
        return 1;
    }
    case LUA_MAP_ROAMERS: {
        luaL_checktype(L, 1, LUA_TTABLE);
        lua_Integer count = luaL_len(L, 1);
        luaL_argcheck(L, count >= 0 && count <= BW_MAP_ROAMERS, 1, "too many roamers");
        BwMapRoamer markers[BW_MAP_ROAMERS];
        for (int i = 0; i < count; ++i) {
            lua_geti(L, 1, i+1);
            luaL_checktype(L, -1, LUA_TTABLE);
            lua_getfield(L, -1, "zone");
            markers[i].zone = checked(L, -1, 16, 0);
            lua_pop(L, 1);
            lua_getfield(L, -1, "species");
            markers[i].species = checked(L, -1, 16, 0);
            lua_pop(L, 2);
        }
        r.args[0] = count * sizeof *markers;
        lua_pushboolean(L, bw_lua_service(b->slot, id, &r, (char *)markers));
        return 1;
    }
    case LUA_MAP_REGIONS: {
        size_t size;
        bytes = (char *)luaL_checklstring(L, 1, &size);
        luaL_argcheck(L, size <= LUA_STORAGE_LIMIT, 1, "map registry too large");
        size_t dex = checked(L, 2, 16, 0);
        luaL_argcheck(L, dex <= size && dex <= LUA_TEXT_CAP, 2, "invalid catalog length");
        r.args[0] = size; /* the host copies this many bytes, catalogs included */
        r.args[1] = dex;
        break;
    }
    case LUA_DEX_REGIONS: {
        size_t used = 0;
        luaL_checktype(L, 1, LUA_TTABLE);
        lua_Integer count = luaL_len(L, 1);
        luaL_argcheck(L, count > 0 && count <= BW_REGION_MAX, 1, "expected a list of regions");
        for (lua_Integer i = 1; i <= count; ++i) {
            size_t len;
            lua_geti(L, 1, i);
            luaL_checktype(L, -1, LUA_TSTRING);
            const char *key = lua_tolstring(L, -1, &len);
            luaL_argcheck(L, len && len < sizeof text - used && !memchr(key, 0, len), 1, "invalid region");
            memcpy(text + used, key, len + 1);
            used += len + 1;
            lua_pop(L, 1);
        }
        bytes = text;
        r.args[0] = used;
        break;
    }
    case LUA_SEASONLESS: {
        size_t used = 0;
        luaL_checktype(L, 1, LUA_TTABLE);
        lua_Integer count = luaL_len(L, 1);
        luaL_argcheck(L, count >= 0 && (size_t)count <= sizeof text / 2, 1, "too many zones");
        for (lua_Integer i = 1; i <= count; ++i) {
            lua_geti(L, 1, i);
            uint16_t zone = (uint16_t)checked(L, -1, 16, 0);
            memcpy(text + used, &zone, sizeof zone);
            used += sizeof zone;
            lua_pop(L, 1);
        }
        bytes = text;
        r.args[0] = used;
        break;
    }
    case LUA_CUSTOM_FLY:
        luaL_checktype(L, 1, LUA_TBOOLEAN);
        r.args[0] = lua_toboolean(L, 1);
        break;
    case LUA_TAKE_FLY:
        break;
    default: return luaL_error(L, "unknown service");
    }
    if (!bw_lua_service(b->slot, id, &r, bytes)) lua_pushnil(L);
    else lua_pushinteger(L, r.result);
    return 1;
}

void bw_bind_region_limits(lua_State *L)
{
#define CAPACITY(name) lua_pushinteger(L, BW_REGION_##name); lua_setfield(L, -2, "REGION_" #name)
    CAPACITY(MAX);
    CAPACITY(ZONES);
    CAPACITY(TOWNS);
    CAPACITY(MARKERS);
    CAPACITY(BADGES);
#undef CAPACITY
}
