#include "bind_access.h"
#include <string.h>

static void board_text(lua_State *L, int index, char *out, size_t cap)
{
    size_t size;
    const char *s = luaL_checklstring(L, index, &size);
    if (size >= cap || memchr(s, 0, size)) luaL_error(L, "invalid record board text");
    memcpy(out, s, size + 1);
}

int bw_bind_field(lua_State *L, BwLuaBindings *b, int id)
{
    BwLuaRequest r = {0};
    char *bytes = NULL;
    switch (id) {
    case LUA_PLAY_CRY:
        r.args[0] = checked(L, 1, 16, 0);
        break;
    case LUA_FIELD_OVERLAY: {
        size_t n;
        bytes = (char *)luaL_checklstring(L, 1, &n);
        luaL_argcheck(L, n <= 512*12 && n % 12 == 0, 1, "invalid field rectangles");
        r.args[0] = n;
        r.args[1] = lua_toboolean(L, 2);
        break;
    }
    case LUA_FIELD_PANEL: {
        size_t n;
        bytes = (char *)luaL_checklstring(L, 1, &n);
        luaL_argcheck(L, n <= PANEL_LIMIT, 1, "field panel is too large");
        r.args[0] = n;
        r.args[1] = checked(L, 2, 12, 0);
        if (!bw_lua_service(b->slot, id, &r, bytes)) return 0;
        lua_pushinteger(L, r.result);
        for (int j = 1; j < 4; j++) lua_pushinteger(L, r.args[j]);
        lua_pushinteger(L, r.position[0]);
        lua_pushinteger(L, r.position[1]);
        return 6;
    }
    case LUA_WILD_TABLE: {
        char data[WILD_TABLE_SIZE];
        r.args[0] = lua_isnoneornil(L, 1) ? 0 : checked(L, 1, 16, 0);
        if (!bw_lua_service(b->slot, id, &r, data) || r.result != sizeof data) return 0;
        lua_pushlstring(L, data, sizeof data);
        lua_pushinteger(L, r.args[1]);
        return 2;
    }
    case LUA_WILD_SPOT:
        r.args[0] = checked(L, 1, 8, 1);
        for (int j = 1; j < 4; j++) r.args[j] = lua_isnoneornil(L, j+1) ? 0 : checked(L, j+1, 31, 0);
        if (!bw_lua_service(b->slot, id, &r, NULL)) return 0;
        lua_pushboolean(L, r.result != 0);
        lua_pushinteger(L, r.position[0]);
        lua_pushinteger(L, r.position[2]);
        lua_pushinteger(L, r.args[1]);
        return 4;
    case LUA_LOOK: {
        size_t n;
        r.args[1] = checked(L, 1, 2, 0);
        luaL_argcheck(L, r.args[1] <= 2, 1, "expected a part 0..2");
        bytes = (char *)luaL_checklstring(L, 2, &n);
        luaL_argcheck(L, n <= LUA_STORAGE_LIMIT && n % 4 == 0, 2, "invalid look");
        r.args[0] = n;
        r.args[2] = lua_isnoneornil(L, 3) ? 0 : checked(L, 3, 16, 0);
        break;
    }
    case LUA_FIELD_TIMER:
        r.args[0] = checked(L, 1, 32, 0);
        r.args[1] = checked(L, 2, 8, 0);
        r.args[2] = checked(L, 3, 8, 0);
        luaL_argcheck(L, r.args[2] && r.args[1] <= r.args[2], 3, "invalid progress");
        break;
    case LUA_RECORD_BOARD: {
        BwLuaRecordBoard board = {0};
        board_text(L, 1, board.title, sizeof board.title);
        board_text(L, 2, board.subtitle, sizeof board.subtitle);
        luaL_checktype(L, 3, LUA_TTABLE);
        size_t n = lua_rawlen(L, 3);
        luaL_argcheck(L, n > 0 && n <= 4, 3, "expected one to four records");
        board.count = n;
        int rewards = !lua_isnoneornil(L, 4);
        if (rewards) {
            luaL_checktype(L, 4, LUA_TTABLE);
            luaL_argcheck(L, lua_rawlen(L, 4) == 4, 4, "expected four column headings");
            for (int col = 0; col < 4; col++) {
                lua_rawgeti(L, 4, col + 1);
                board_text(L, -1, board.headings[col], sizeof board.headings[col]);
                lua_pop(L, 1);
            }
            luaL_argcheck(L, board.headings[0][0], 4, "missing first heading");
        }
        for (size_t i = 0; i < n; ++i) {
            lua_rawgeti(L, 3, i + 1);
            luaL_checktype(L, -1, LUA_TTABLE);
            lua_getfield(L, -1, "label");
            board_text(L, -1, board.rows[i].label, sizeof board.rows[i].label);
            lua_pop(L, 1);
            lua_getfield(L, -1, "value");
            board_text(L, -1, board.rows[i].value, sizeof board.rows[i].value);
            lua_pop(L, 1);
            lua_getfield(L, -1, "status");
            board_text(L, -1, board.rows[i].status, sizeof board.rows[i].status);
            lua_pop(L, 1);
            if (rewards) {
                lua_getfield(L, -1, "bonusItem");
                board.rows[i].bonusItem = checked(L, -1, 16, 0);
                lua_pop(L, 1);
                lua_getfield(L, -1, "bonus");
                board_text(L, -1, board.rows[i].bonus, sizeof board.rows[i].bonus);
                lua_pop(L, 1);
                lua_getfield(L, -1, "claimed");
                board.rows[i].claimed = lua_toboolean(L, -1);
                lua_pop(L, 1);
                lua_getfield(L, -1, "bonusClaimed");
                board.rows[i].bonusClaimed = lua_toboolean(L, -1);
                lua_pop(L, 1);
            }
            lua_getfield(L, -1, "item");
            board.rows[i].item = checked(L, -1, 16, 0);
            lua_pop(L, 2);
        }
        r.args[0] = sizeof board;
        if (!bw_lua_service(b->slot, id, &r, (char *)&board)) return 0;
        lua_pushinteger(L, r.result);
        return 1;
    }
    case LUA_PIXEL_SCREEN: {
        size_t size;
        bytes = (char *)luaL_checklstring(L, 3, &size);
        r.args[1] = checked(L, 1, 16, 0);
        r.args[2] = checked(L, 2, 16, 0);
        luaL_argcheck(L, lua_screen_valid(size, r.args[1], r.args[2]), 3, "invalid indexed screen");
        r.args[0] = size;
        if (!bw_lua_service(b->slot, id, &r, bytes)) return 0;
        lua_pushinteger(L, r.result);
        lua_pushinteger(L, r.position[0]);
        lua_pushinteger(L, r.position[1]);
        return 3;
    }
    case LUA_CHANGE_MUSIC:
        r.args[1] = checked(L, 2, 16, 0);
        r.args[2] = checked(L, 3, 16, 0);
        /* fall through */
    case LUA_PLAY_SE:
        if (lua_type(L, 1) == LUA_TSTRING && !lua_isnumber(L, 1)) {
            size_t n;
            bytes = (char *)lua_tolstring(L, 1, &n);
            luaL_argcheck(L, n > 0 && n < 128 && !memchr(bytes, 0, n), 1, "invalid sound name");
            r.args[0] = n + 1;
            r.args[3] = 1;
        } else {
            r.args[0] = checked(L, 1, 16, 0);
        }
        break;
    case LUA_GAME_CLEAR:
    case LUA_MUSIC_BUSY:
    case LUA_FIELD_MUSIC: break;
    case LUA_WATER_CURRENT:
        for (int j = 0; j < 4; ++j) r.args[j] = checked(L, j+1, 6, 0);
        /* Low byte: height and direction. Then period, S and T size exponents. */
        r.args[3] |= checked(L, 5, 2, 0) << 6;
        r.args[3] |= checked(L, 6, 8, 0) << 8;
        r.args[3] |= checked(L, 7, 2, 0) << 16;
        r.args[3] |= checked(L, 8, 2, 0) << 18;
        break;
    case LUA_FIELD_MOVE_CUTIN:
        r.args[0] = checked(L, 1, 8, 0);
        luaL_argcheck(L, r.args[0] >= 1 && r.args[0] <= 6, 1, "expected party slot 1..6");
        --r.args[0];
        break;
    case LUA_RADIAL_LIGHT: {
        r.args[1] = checked(L, 1, 8, 0);
        r.args[2] = checked(L, 2, 8, 0);
        r.args[3] = checked(L, 3, 24, 0);
        if (!lua_isnoneornil(L, 5)) r.position[0] = (s16)checked(L, 5, 9, 1);
        if (!lua_isnoneornil(L, 6)) r.position[1] = (s16)checked(L, 6, 9, 1);
        luaL_argcheck(L, !r.args[2] || r.args[1] < r.args[2], 2, "expected inner < outer");
        size_t n = 0;
        bytes = (char *)luaL_checklstring(L, 4, &n);
        luaL_argcheck(L, n == (r.args[2] ? 257 : 0), 4, "expected 257 alpha samples or empty string to clear");
        r.args[0] = n;
        break;
    }
    case LUA_HOLD_DPAD:
        r.args[1] = lua_toboolean(L, 2);
        if (!lua_isnoneornil(L, 1)) r.args[0] = checked(L, 1, 2, 0) + 1;
        break;
    case LUA_WARP:
        r.args[0] = checked(L, 1, 16, 0);
        r.position[0] = (s16)checked(L, 2, 15, 0);
        r.position[2] = (s16)checked(L, 3, 15, 0);
        r.args[1] = checked(L, 4, 2, 0);
        if (!lua_isnoneornil(L, 5)) {
            r.args[2] = 1;
            r.position[1] = (s16)checked(L, 5, 16, 1);
        }
        break;
    case LUA_TELEPORT:
        r.args[0] = checked(L, 1, 16, 0);
        break;
    case LUA_FIELD_READY:
    case LUA_CLOCK_HOUR:
    case LUA_CLOCK_DAY:
    case LUA_CLOCK_WEEKDAY:
    case LUA_LOOK_SHOWN:
        break;
    default: return luaL_error(L, "unknown service");
    }
    if (!bw_lua_service(b->slot, id, &r, bytes)) lua_pushnil(L);
    else if (id == LUA_FIELD_OVERLAY || id == LUA_LOOK || id == LUA_LOOK_SHOWN || id == LUA_PLAY_CRY || id == LUA_RADIAL_LIGHT || id == LUA_WATER_CURRENT || id == LUA_FIELD_MOVE_CUTIN) {
        lua_pushboolean(L, r.result);
        return 1;
    }
    else lua_pushinteger(L, r.result);
    return 1;
}
