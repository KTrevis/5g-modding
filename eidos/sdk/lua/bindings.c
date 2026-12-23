#include "bindings.h"
#include "game.h"
#include "map_regions.h"
#include "reward.h"
#include "mod_state.h"
#include "mod_loader.h"
#include <lauxlib.h>
#include <stdio.h>
#include <string.h>

_Static_assert(sizeof(BwMapRegion)*BW_REGION_MAX <= LUA_STORAGE_LIMIT, "registry exceeds Lua bridge");

typedef struct {
    const char *name;
    int offset, width, count, sign, writable;
} LuaField;
typedef struct {
    const char *name;
    int size, refusable;
    const LuaField *fields;
} LuaEvent;
typedef struct { const char *name; s64 value; } LuaConstant;
typedef struct { const char *name; int argc, bits[4], writes; } LuaCall;
#include "generated.inc"
#define COUNT(a) (sizeof(a) / sizeof((a)[0]))

static lua_Integer checked(lua_State *L, int index, int bits, int sign)
{
    lua_Integer n = luaL_checkinteger(L, index);
    if (bits < 64) {
        s64 limit = (s64)1 << (bits - sign);
        luaL_argcheck(L, n >= (sign ? -limit : 0) && n < limit, index, "integer out of range");
    }
    return n;
}

/* References live in Lua-owned userdata, never in the game's heap. */
static int mon_field(lua_State *L, int place, int write)
{
    u32 field = (u32)checked(L, 2, 32, 0);
    int known = 0;
    for (size_t j = 0; j < COUNT(constants); j++) {
        if (constants[j].value == field && !strncmp(constants[j].name, "MON_FIELD_", 10)) {
            known = 1;
            break;
        }
    }
    luaL_argcheck(L, known, 2, "unknown Pokemon field");
    if (place != BW_MON_BATTLE && field >= BW_MON_FIELD_STAGE_ATK) return 0;
    if (place == BW_MON_BOX && field >= BW_MON_FIELD_HP && field <= BW_MON_FIELD_SPDEF) return 0;
    if (!write) return 1;
    u32 value = (u32)checked(L, 3, 32, 0);
    switch (field) {
    case BW_MON_FIELD_LEVEL: return place != BW_MON_BOX && value >= 1 && value <= 100;
    case BW_MON_FIELD_HP:
    case BW_MON_FIELD_ITEM: return value <= 65535;
    case BW_MON_FIELD_EXP: return place != BW_MON_BATTLE;
    case BW_MON_FIELD_FRIENDSHIP:
    case BW_MON_FIELD_PP1: case BW_MON_FIELD_PP2:
    case BW_MON_FIELD_PP3: case BW_MON_FIELD_PP4:
        return place != BW_MON_BATTLE && value <= 255;
    case BW_MON_FIELD_MOVE1: case BW_MON_FIELD_MOVE2:
    case BW_MON_FIELD_MOVE3: case BW_MON_FIELD_MOVE4:
        return place != BW_MON_BATTLE && value <= 65535;
    default: return 0;
    }
}

static int watch_zones(lua_State *L)
{
    BwLuaBindings *b = lua_touserdata(L, lua_upvalueindex(1));
    if (b->live) return luaL_error(L, "register zone callbacks at load time");
    b->watch_zones = 1;
    return 0;
}

static int show_reward(lua_State *L)
{
    BwLuaBindings *b = lua_touserdata(L, lua_upvalueindex(1));
    if (!b->live) return luaL_error(L, "show rewards from a callback");
    size_t title_len, sub_len, pixels = 0;
    const char *title = luaL_checklstring(L, 2, &title_len);
    const char *sub = luaL_optlstring(L, 3, "", &sub_len);
    lua_Integer jingle = luaL_optinteger(L, 4, 1302); /* SEQ_ME_ITEM */
    luaL_argcheck(L, jingle == 0 || (jingle >= 1300 && jingle <= 1330), 4,
                  "expected 0 for silence or a jingle ID (1300..1330)");
    BwReward *reward = lua_newuserdatauv(L, sizeof *reward, 0);
    memset(reward, 0, offsetof(BwReward, pixels));
    luaL_argcheck(L, title_len && title_len < sizeof reward->title && !memchr(title, 0, title_len),
                  2, "expected 1..63 bytes without NUL");
    luaL_argcheck(L, sub_len < sizeof reward->subtitle && !memchr(sub, 0, sub_len),
                  3, "expected at most 63 bytes without NUL");
    reward->jingle = (u16)jingle;
    memcpy(reward->title, title, title_len);
    memcpy(reward->subtitle, sub, sub_len);
    if (lua_isinteger(L, 1)) {
        reward->kind = REWARD_ITEM;
        reward->id = (u16)checked(L, 1, 16, 0);
    } else if (lua_type(L, 1) == LUA_TSTRING && !strcmp(lua_tostring(L, 1), "pokedex")) {
        reward->kind = REWARD_POKEDEX;
    } else {
        luaL_checktype(L, 1, LUA_TTABLE);
        if (lua_getfield(L, 1, "species") != LUA_TNIL) {
            reward->kind = REWARD_POKEMON;
            reward->id = (u16)checked(L, -1, 16, 0);
        } else if (lua_getfield(L, 1, "badge") != LUA_TNIL) {
            reward->kind = REWARD_BADGE;
            reward->id = (u16)checked(L, -1, 3, 0);
        } else {
            reward->kind = REWARD_RGBA;
            lua_getfield(L, 1, "width");
            lua_getfield(L, 1, "height");
            lua_getfield(L, 1, "rgba");
            lua_Integer w = lua_tointeger(L, -3), h = lua_tointeger(L, -2);
            const char *rgba = lua_tolstring(L, -1, &pixels);
            luaL_argcheck(L, w > 0 && h > 0 && w <= REWARD_SIDE && h <= REWARD_SIDE &&
                          rgba && pixels == (size_t)(4 * w * h), 1, "invalid RGBA sprite");
            reward->width = (u8)w;
            reward->height = (u8)h;
            memcpy(reward->pixels, rgba, pixels);
        }
    }
    BwLuaRequest r = {.args = {offsetof(BwReward, pixels) + pixels}};
    lua_pushboolean(L, bw_lua_service(b->slot, LUA_SHOW_REWARD, &r, (char *)reward) && r.result);
    return 1;
}

static void name_units(lua_State *L, int index, u16 *dst, int limit)
{
    luaL_checktype(L, index, LUA_TTABLE);
    lua_Integer len = luaL_len(L, index);
    luaL_argcheck(L, len >= 1 && len <= limit, index, "invalid name length");
    for (int i = 0; i < len; ++i) {
        lua_rawgeti(L, index, i + 1);
        dst[i] = (u16)checked(L, -1, 16, 0);
        lua_pop(L, 1);
    }
    dst[len] = 0xffff;
}

static int access_call(lua_State *L)
{
    BwLuaBindings *b = lua_touserdata(L, lua_upvalueindex(1));
    int id = (int)lua_tointeger(L, lua_upvalueindex(2));
    int place = (int)lua_tointeger(L, lua_upvalueindex(3));
    BwLuaRequest r = {0};
    char text[LUA_TEXT_CAP];
    char *bytes = NULL;
    if (!b->live && id != LUA_MON_REF && id != LUA_MON_GET &&
        id != LUA_POSITION && id != LUA_PLAYER_NAME)
        return luaL_error(L, "modify the game from a callback");
    switch (id) {
    case LUA_PLAY_CRY:
        r.args[0] = checked(L, 1, 16, 0);
        break;
    case LUA_FIELD_OVERLAY: {
        size_t n;
        bytes = (char *)luaL_checklstring(L, 1, &n);
        luaL_argcheck(L, n <= 512*12 && n % 12 == 0, 1, "invalid field rectangles");
        r.args[0] = n;
        break;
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
        r.args[0] = checked(L, 1, 16, 0);
        break;
    case LUA_GAME_CLEAR:
    case LUA_MUSIC_BUSY:
    case LUA_FIELD_MUSIC: break;
    case LUA_REGION_STATE:
        r.args[0] = checked(L, 1, 8, 0);
        r.args[1] = lua_isnoneornil(L, 2) ? -1 : checked(L, 2, 32, 0);
        break;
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
    case LUA_ACTOR:
        for (int j = 0; j < 4; j++)
            r.args[j] = lua_isnoneornil(L, j+1) ? 0 : checked(L, j+1, 32, 0);
        r.position[0] = (s16)luaL_optinteger(L, 5, 0);
        r.position[2] = (s16)luaL_optinteger(L, 6, 0);
        b->actors = 1;
        break;
    case LUA_OPEN_SHOP:
        r.args[0] = checked(L, 1, 1, 0);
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
    case LUA_ITEM_REMOVE:
        r.args[0] = checked(L, 1, 16, 0);
        r.args[1] = checked(L, 2, 16, 0);
        break;
    case LUA_SELECT_PARTY:
        r.args[0] = checked(L, 1, 1, 0);
        break;
    case LUA_CATALOG: {
        size_t n;
        const char *stock = luaL_checklstring(L, 1, &n);
        if (!n || n > 240 || n % 6) return luaL_error(L, "invalid shop stock");
        memcpy(text, stock, n);
        r.args[0] = n;
        bytes = text;
        break;
    }
    case LUA_ITEM_LABEL:
        bytes = text;
        r.args[0] = sizeof text;
        r.args[1] = checked(L, 1, 16, 0);
        break;
    case LUA_TUTORIAL:
    case LUA_GHOST:
    case LUA_DEX_PAGE:
        if (id == LUA_TUTORIAL && !lua_isnoneornil(L, 3))
            r.args[2] = checked(L, 3, 8, 0);
        else if (id == LUA_GHOST) r.args[2] = lua_toboolean(L, 3);
        r.args[0] = checked(L, 1, 16, 0);
        r.args[1] = checked(L, 2, 16, 0);
        break;
    case LUA_SAFARI_FISHING:
        if (!b->fishing_roll) return 0;
        r.args[0] = checked(L, 1, 8, 0);
        break;
    case LUA_SAFARI:
        if (lua_gettop(L)) {
            for (int i=0; i<4; ++i) r.args[i] = checked(L, i+1, 8, 0);
        }
        break;
    case LUA_WILD_BATTLE:
        if (!lua_isnoneornil(L, 4)) r.args[3] = checked(L, 4, 16, 0);
        if (!lua_isnoneornil(L, 3)) r.args[2] = checked(L, 3, 8, 0);
        /* fall through */
    case LUA_GIFT:
    case LUA_PARTY_ADD:
        r.args[0] = checked(L, 1, 16, 0);
        r.args[1] = checked(L, 2, 8, 0);
        break;
    case LUA_DAYCARE_DEPOSIT:
    case LUA_DAYCARE_WITHDRAW:
        r.args[0] = checked(L, 1, 32, 0);
        r.args[1] = checked(L, 2, 32, 0);
        break;
    case LUA_WATER_CURRENT:
        for (int j = 0; j < 4; ++j) r.args[j] = checked(L, j+1, 6, 0);
        r.args[3] |= checked(L, 5, 2, 0) << 6;
        break;
    case LUA_FIELD_MOVE_CUTIN:
        r.args[0] = checked(L, 1, 8, 0);
        luaL_argcheck(L, r.args[0] >= 1 && r.args[0] <= 6, 1, "expected party slot 1..6");
        --r.args[0];
        break;
    case LUA_CUSTOM_FLY:
        luaL_checktype(L, 1, LUA_TBOOLEAN);
        r.args[0] = lua_toboolean(L, 1);
        break;
    case LUA_CAVE_DARKNESS:
        luaL_checktype(L, 1, LUA_TBOOLEAN);
        r.args[0] = lua_toboolean(L, 1);
        break;
    case LUA_TAKE_FLY:
    case LUA_DAYCARE_INFO:
    case LUA_OPEN_PC:
    case LUA_STARTER_OPEN:
    case LUA_STARTER_RESULT:
    case LUA_FIELD_READY:
    case LUA_GIVE_POKEDEX:
    case LUA_HEAL_PARTY:
    case LUA_POSITION: break;
    case LUA_HOLD_DPAD:
        r.args[1] = lua_toboolean(L, 2);
        if (!lua_isnoneornil(L, 1)) r.args[0] = checked(L, 1, 2, 0) + 1;
        break;
    case LUA_PLAYER_NAME: bytes = text; break;
    case LUA_DEFINE_TRAINER: {
        BwLuaTrainer t = {0};
        size_t n;
        const char *name = luaL_checklstring(L, 1, &n);
        luaL_argcheck(L, n && n < sizeof t.name && !memchr(name, 0, n), 1, "invalid trainer name");
        memcpy(t.name, name, n);
        t.type = (u8)checked(L, 2, 8, 0);
        luaL_checktype(L, 3, LUA_TTABLE);
        size_t count = lua_rawlen(L, 3);
        luaL_argcheck(L, count && count <= 6, 3, "expected 1..6 Pokemon");
        t.count = (u8)count;
        for (int i = 0; i < t.count; ++i) {
            lua_rawgeti(L, 3, i + 1);
            luaL_checktype(L, -1, LUA_TTABLE);
            for (int k = 0; k < 6; ++k) {
                lua_rawgeti(L, -1, k < 2 ? k+1 : k+2);
                if (k < 3 || !lua_isnil(L, -1)) t.party[i][k] = (u16)checked(L, -1, 16, 0);
                lua_pop(L, 1);
            }
            lua_pop(L, 1);
        }
        const char *defeat = luaL_checklstring(L, 4, &n);
        luaL_argcheck(L, n && n < sizeof t.defeat && !memchr(defeat, 0, n), 4, "invalid defeat line");
        memcpy(t.defeat, defeat, n);
        t.ai = (u8)checked(L, 5, 3, 0);
        t.rate = (u8)checked(L, 6, 8, 0);
        memcpy(text, &t, sizeof t);
        bytes = text;
        r.args[0] = sizeof t;
        break;
    }
    case LUA_TRAINER_DUEL: {
        size_t len;
        const char *name = luaL_checklstring(L, 2, &len);
        luaL_argcheck(L, len && len <= 48 && !memchr(name, 0, len), 2, "invalid trainer name");
        memcpy(text, name, len + 1);
        bytes = text;
        r.args[0] = len + 1;
        r.args[1] = checked(L, 1, 16, 0);
        if (!lua_isnoneornil(L, 3)) {
            r.args[2] = checked(L, 3, 8, 0);
            luaL_argcheck(L, r.args[2] <= 104, 3, "invalid trainer class");
        }
        break;
    }
    case LUA_TAKE_CHOICE:
        r.args[0] = checked(L, 1, 32, 0);
        break;
    case LUA_CHOOSE:
    case LUA_TEXT_INPUT:
    case LUA_MESSAGE:
    case LUA_ASK: {
        if (id == LUA_CHOOSE || id == LUA_TEXT_INPUT) luaL_checktype(L, 1, LUA_TSTRING);
        size_t len;
        const char *s = luaL_checklstring(L, 1, &len);
        luaL_argcheck(L, len && len < sizeof text && !memchr(s, 0, len), 1, "invalid message");
        memcpy(text, s, len + 1);
        bytes = text;
        r.args[0] = len + 1;
        if (id == LUA_ASK && !lua_isnoneornil(L, 2)) r.args[1] = checked(L, 2, 32, 0);
        if (id == LUA_TEXT_INPUT) {
            r.args[1] = checked(L, 2, 8, 0);
            r.args[2] = checked(L, 3, 8, 0);
            luaL_argcheck(L, r.args[1] >= 1 && r.args[1] <= 10, 2, "expected 1..10 units");
            luaL_argcheck(L, r.args[2] <= BW_TEXT_INPUT_LINK, 3, "invalid text input kind");
        }
        if (id == LUA_CHOOSE) {
            luaL_checktype(L, 2, LUA_TTABLE);
            lua_Integer count = luaL_len(L, 2);
            luaL_argcheck(L, count >= 1 && count <= 32, 2, "expected 1..32 options");
            r.args[1] = checked(L, 3, 8, 0);
            luaL_argcheck(L, r.args[1] >= 1 && r.args[1] <= count, 3, "invalid cursor");
            size_t used = len + 1;
            for (lua_Integer i = 1; i <= count; i++) {
                lua_geti(L, 2, i);
                luaL_checktype(L, -1, LUA_TSTRING);
                const char *label = lua_tolstring(L, -1, &len);
                luaL_argcheck(L, len && len < sizeof text - used &&
                              !memchr(label, 0, len) && !strpbrk(label, "\r\n"), 2,
                              "invalid label or menu exceeds 513 bytes");
                memcpy(text + used, label, len + 1);
                used += len + 1;
                lua_pop(L, 1);
            }
            r.args[0] = used;
        }
        break;
    }
    case LUA_MON_REF:
        r.mon.ref.place = (u8)place;
        r.mon.ref.slot = (u8)checked(L, place == BW_MON_PARTY ? 1 : 2, 8, 0);
        if (place == BW_MON_BOX) r.mon.ref.box = (u8)checked(L, 1, 8, 0);
        if (place == BW_MON_BATTLE) r.mon.ref.side = (u8)checked(L, 1, 8, 0);
        break;
    default:
        r.mon = *(BwLuaMon *)luaL_checkudata(L, 1, "Eidos.MonRef");
        if (place >= 0 && r.mon.ref.place != place) return 0;
        if (id == LUA_MON_GET || id == LUA_MON_SET) {
            if (!mon_field(L, r.mon.ref.place, id == LUA_MON_SET)) return 0;
            r.args[0] = lua_tointeger(L, 2);
            if (id == LUA_MON_SET) r.args[1] = lua_tointeger(L, 3);
        } else if (id == LUA_MON_NAME) {
            bytes = text;
        } else if (id == LUA_MON_RENAME || id == LUA_MON_TRADE) {
            BwLuaNames names = {0};
            if (id == LUA_MON_RENAME) {
                name_units(L, 2, names.nickname, 10);
            } else {
                r.args[1] = checked(L, 2, 16, 0);
                r.args[2] = checked(L, 3, 16, 0);
                r.args[3] = checked(L, 4, 32, 0);
                name_units(L, 5, names.trainer, 7);
                if (!lua_isnoneornil(L, 6)) name_units(L, 6, names.nickname, 10);
                if (!lua_isnoneornil(L, 7)) luaL_checktype(L, 7, LUA_TBOOLEAN);
                names.female = lua_toboolean(L, 7);
            }
            memcpy(text, &names, sizeof names);
            bytes = text;
            r.args[0] = sizeof names;
        } else if (id == LUA_TO_BOX) {
            r.args[0] = lua_isnoneornil(L, 2) ? -1 : checked(L, 2, 8, 0);
        }
    }
    if (!bw_lua_service(b->slot, id, &r, bytes)) {
        lua_pushnil(L);
        return 1;
    }
    if (id == LUA_FIELD_OVERLAY || id == LUA_PLAY_CRY || id == LUA_CAVE_DARKNESS || id == LUA_WATER_CURRENT || id == LUA_FIELD_MOVE_CUTIN) {
        lua_pushboolean(L, r.result);
        return 1;
    }
    if (id == LUA_DAYCARE_INFO && r.result == 1) {
        lua_pushinteger(L, r.result);
        for (int j = 0; j < 4; j++) lua_pushinteger(L, r.args[j]);
        lua_pushinteger(L, r.mon.personality);
        return 6;
    }
    if (id == LUA_ACTOR) {
        lua_pushinteger(L, r.result);
        for (int j = 1; j < 4; j++) lua_pushinteger(L, r.args[j]);
        for (int j = 0; j < 3; j++) lua_pushinteger(L, r.position[j]);
        return 7;
    }
    if (id == LUA_MON_REF) {
        BwLuaMon *ref = lua_newuserdatauv(L, sizeof *ref, 0);
        *ref = r.mon;
        luaL_setmetatable(L, "Eidos.MonRef");
    } else if (id == LUA_POSITION) {
        for (int j = 0; j < 3; j++) lua_pushinteger(L, r.position[j]);
        return 3;
    } else if (id == LUA_MON_NAME || id == LUA_PLAYER_NAME) {
        u16 units[11];
        int limit = id == LUA_PLAYER_NAME ? 7 : 10;
        if (r.result != (limit + 1) * (int)sizeof(u16)) return 0;
        memcpy(units, text, r.result);
        lua_createtable(L, limit, 0);
        for (int j = 0; j < limit && units[j] && units[j] != 0xffff; ++j) {
            lua_pushinteger(L, units[j]);
            lua_seti(L, -2, j + 1);
        }
    } else if (id == LUA_ITEM_LABEL) lua_pushlstring(L, text, (size_t)r.result);
    else lua_pushinteger(L, r.result);
    return 1;
}

static void bind_access(lua_State *L, BwLuaBindings *b)
{
    static const struct { const char *name; int id, place; } methods[] = {
        {"DaycareInfo", LUA_DAYCARE_INFO, -1},
        {"DaycareDeposit", LUA_DAYCARE_DEPOSIT, -1},
        {"DaycareWithdraw", LUA_DAYCARE_WITHDRAW, -1},
        {"SelectParty", LUA_SELECT_PARTY, -1}, {"Tutorial", LUA_TUTORIAL, -1},
        {"Catalog", LUA_CATALOG, -1}, {"DexPage", LUA_DEX_PAGE, -1},
        {"ItemLabel", LUA_ITEM_LABEL, -1}, {"Ghost", LUA_GHOST, -1},
        {"OpenPC", LUA_OPEN_PC, -1},
        {"OpenShop", LUA_OPEN_SHOP, -1},
        {"StarterOpen", LUA_STARTER_OPEN, -1}, {"StarterResult", LUA_STARTER_RESULT, -1},
        {"WildBattle", LUA_WILD_BATTLE, -1}, {"Safari", LUA_SAFARI, -1},
        {"SafariFishing", LUA_SAFARI_FISHING, -1},
        {"DefineTrainer", LUA_DEFINE_TRAINER, -1},
        {"TrainerDuel", LUA_TRAINER_DUEL, -1}, {"HealParty", LUA_HEAL_PARTY, -1},
        {"SetWaterCurrent", LUA_WATER_CURRENT, -1},
        {"SetCaveDarkness", LUA_CAVE_DARKNESS, -1},
        {"CustomFly", LUA_CUSTOM_FLY, -1}, {"TakeFly", LUA_TAKE_FLY, -1},
        {"StartFieldMoveCutIn", LUA_FIELD_MOVE_CUTIN, -1},
        {"FieldReady", LUA_FIELD_READY, -1}, {"GivePokedex", LUA_GIVE_POKEDEX, -1},
        {"RegionState", LUA_REGION_STATE, -1},
        {"SetMapRegions", LUA_MAP_REGIONS, -1},
        {"SetPokedexRegions", LUA_DEX_REGIONS, -1},
        {"FieldOverlay", LUA_FIELD_OVERLAY, -1}, {"PlayCry", LUA_PLAY_CRY, -1},
        {"PixelScreen", LUA_PIXEL_SCREEN, -1},
        {"HoldDpad", LUA_HOLD_DPAD, -1},
        {"Teleport", LUA_TELEPORT, -1}, {"Warp", LUA_WARP, -1},
        {"ItemRemove", LUA_ITEM_REMOVE, -1},
        {"Gift", LUA_GIFT, -1},
        {"GameClear", LUA_GAME_CLEAR, -1},
        {"PlaySound", LUA_PLAY_SE, -1}, {"ChangeMusic", LUA_CHANGE_MUSIC, -1},
        {"FieldMusic", LUA_FIELD_MUSIC, -1}, {"MusicBusy", LUA_MUSIC_BUSY, -1},
        {"PartyAdd", LUA_PARTY_ADD, -1},
        {"PartyRef", LUA_MON_REF, BW_MON_PARTY}, {"BoxRef", LUA_MON_REF, BW_MON_BOX},
        {"BattleRef", LUA_MON_REF, BW_MON_BATTLE},
        {"PartyGet", LUA_MON_GET, BW_MON_PARTY}, {"BoxGet", LUA_MON_GET, BW_MON_BOX},
        {"BattleGet", LUA_MON_GET, BW_MON_BATTLE},
        {"PartySet", LUA_MON_SET, BW_MON_PARTY}, {"BoxSet", LUA_MON_SET, BW_MON_BOX},
        {"BattleSet", LUA_MON_SET, BW_MON_BATTLE},
        {"MonName", LUA_MON_NAME, BW_MON_PARTY}, {"MonRename", LUA_MON_RENAME, BW_MON_PARTY},
        {"MonTrade", LUA_MON_TRADE, BW_MON_PARTY},
        {"MonRelease", LUA_MON_RELEASE, -1}, {"MonTakeItem", LUA_TAKE_ITEM, BW_MON_PARTY},
        {"MonRecalc", LUA_RECALC, BW_MON_PARTY}, {"MonToBox", LUA_TO_BOX, BW_MON_PARTY},
        {"MonWithdraw", LUA_WITHDRAW, BW_MON_BOX},
        {"Actor", LUA_ACTOR, -1},
        {"PlayerPos", LUA_POSITION, -1}, {"PlayerName", LUA_PLAYER_NAME, -1},
        {"Choose", LUA_CHOOSE, -1}, {"TakeChoice", LUA_TAKE_CHOICE, -1},
        {"TextInput", LUA_TEXT_INPUT, -1},
        {"Message", LUA_MESSAGE, -1}, {"ConfirmAsk", LUA_ASK, -1}
    };
    luaL_newmetatable(L, "Eidos.MonRef");
    lua_pop(L, 1);
    for (size_t j = 0; j < COUNT(methods); j++) {
        lua_pushlightuserdata(L, b);
        lua_pushinteger(L, methods[j].id);
        lua_pushinteger(L, methods[j].place);
        lua_pushcclosure(L, access_call, 3);
        lua_setfield(L, -2, methods[j].name);
    }
}

static int service(lua_State *L)
{
    BwLuaBindings *b = lua_touserdata(L, lua_upvalueindex(1));
    int id = (int)lua_tointeger(L, lua_upvalueindex(2));
    BwLuaRequest r = {0};
    if (id == LUA_IN_STEP) {
        if (!bw_lua_service(b->slot, id, &r, NULL) || r.result < 0) lua_pushnil(L);
        else lua_pushboolean(L, r.result);
    } else if (id == LUA_LOAD) {
        char *data = lua_newuserdatauv(L, LUA_STORAGE_LIMIT + 1, 0);
        if (!bw_lua_service(b->slot, id, &r, data)) return 0;
        lua_pushlstring(L, data, (size_t)r.result);
    } else if (id == LUA_STORE) {
        if (!b->live) return luaL_error(L, "store from a callback");
        size_t len;
        const char *bytes = luaL_checklstring(L, 1, &len);
        luaL_argcheck(L, len <= LUA_STORAGE_LIMIT, 1, "storage exceeds 64 KiB");
        r.args[0] = (s64)len;
        lua_pushboolean(L, bw_lua_service(b->slot, id, &r, (char *)bytes));
    } else {
        const LuaCall *call = &calls[id];
        if (!b->live && call->writes) return luaL_error(L, "call Mod.Game.%s from a callback", call->name);
        if (lua_gettop(L) != call->argc) return luaL_error(L, "expected %d arguments", call->argc);
        for (int j = 0; j < call->argc; j++) r.args[j] = checked(L, j + 1, call->bits[j], 0);
        if (!bw_lua_service(b->slot, id, &r, NULL)) return 0;
        lua_pushinteger(L, r.result);
    }
    return 1;
}

static int publish_journal(lua_State *L)
{
    BwLuaBindings *b = lua_touserdata(L, lua_upvalueindex(1));
    size_t size;
    const char *data = luaL_checklstring(L, 1, &size);
    BwLuaRequest r = {.args = {size}};
    if (!b->live || size > LUA_JOURNAL_LIMIT || !bw_lua_service(b->slot, LUA_JOURNAL, &r, (char *)data))
        return luaL_error(L, "cannot publish quest journal (limit 256 KiB)");
    return 0;
}

static int register_quest(lua_State *L)
{
    BwLuaBindings *b = lua_touserdata(L, lua_upvalueindex(1));
    if (b->live || b->quest_update || b->count + 2 > (int)COUNT(b->hooks))
        return luaL_error(L, "initialize one quest manager at load time");
    for (int i = 1; i <= 3; i++) luaL_checktype(L, i, LUA_TFUNCTION);
    for (int i = 0; i < 2; i++) {
        lua_pushvalue(L, i + 1);
        b->hooks[b->count++] = (BwLuaHook){-1, LUA_NPC_HIDE + i, luaL_ref(L, LUA_REGISTRYINDEX)};
    }
    lua_pushvalue(L, 3);
    b->quest_update = luaL_ref(L, LUA_REGISTRYINDEX);
    return 0;
}

static int subscribe(lua_State *L)
{
    BwLuaBindings *b = lua_touserdata(L, lua_upvalueindex(1));
    int script = lua_toboolean(L, lua_upvalueindex(2));
    if (b->live) return luaL_error(L, "subscribe during mod initialization");
    if (b->count == COUNT(b->hooks)) return luaL_error(L, "too many subscriptions");
    BwLuaHook hook = {-1, 0, 0};
    if (script) {
        static const char *const names[] = {"field", "battle", NULL};
        hook.vm = luaL_checkoption(L, 1, NULL, names);
        hook.key = (u32)checked(L, 2, 16, 0);
        BwLuaRequest r = {.args = {hook.vm, hook.key}};
        luaL_argcheck(L, bw_lua_service(b->slot, LUA_OPCODE, &r, NULL), 2, "unknown opcode");
    } else {
        const char *name = luaL_checkstring(L, 1);
        for (u32 j = 1; j < COUNT(events); j++)
            if (events[j].name && !strcmp(events[j].name, name)) { hook.key = j; break; }
        luaL_argcheck(L, hook.key, 1, "unknown SDK event");
    }
    luaL_checktype(L, 2 + script, LUA_TFUNCTION);
    lua_pushvalue(L, 2 + script);
    hook.ref = luaL_ref(L, LUA_REGISTRYINDEX);
    b->hooks[b->count++] = hook;
    return 0;
}

static int operand(lua_State *L)
{
    BwScriptCommand *cmd = luaL_checkudata(L, 1, "Eidos.Command");
    int width = (int)lua_tointeger(L, lua_upvalueindex(1));
    int write = lua_toboolean(L, lua_upvalueindex(2));
    u32 at = (u32)checked(L, 2, 16, 0);
    luaL_argcheck(L, at + width <= cmd->nargs, 2, "operand outside command");
    if (write) {
        u32 value = (u32)checked(L, 3, 8 * width, 0);
        if (width == 1) cmd->args[at] = (u8)value;
        else if (width == 2) bw_script_set_arg_u16(cmd, at, value);
        else bw_script_set_arg_u32(cmd, at, value);
        return 0;
    }
    lua_pushinteger(L, width == 1 ? cmd->args[at] : width == 2 ?
                    bw_script_arg_u16(cmd, at) : bw_script_arg_u32(cmd, at));
    return 1;
}

static int command_index(lua_State *L)
{
    BwScriptCommand *cmd = luaL_checkudata(L, 1, "Eidos.Command");
    const char *key = luaL_checkstring(L, 2);
    if (!strcmp(key, "opcode")) lua_pushinteger(L, cmd->opcode);
    else if (!strcmp(key, "pc")) lua_pushinteger(L, cmd->pc);
    else if (!strcmp(key, "nargs")) lua_pushinteger(L, cmd->nargs);
    else {
        luaL_getmetatable(L, "Eidos.Command");
        lua_getfield(L, -1, key);
    }
    return 1;
}

/* Only the private quest library may suspend the mod during recovery. */
static int storage_blocked(lua_State *L)
{
    BwLuaBindings *b = lua_touserdata(L, lua_upvalueindex(1));
    b->quest_blocked = lua_toboolean(L, 1);
    return 0;
}

void bw_lua_bind(BwLuaBindings *b, lua_State *L, u32 slot)
{
    b->L = L;
    b->slot = slot;
    luaL_newmetatable(L, "Eidos.Command");
    lua_pushcfunction(L, command_index);
    lua_setfield(L, -2, "__index");
    for (int w = 1; w <= 4; w *= 2) {
        for (int write = 0; write <= 1; write++) {
            char name[16];
            snprintf(name, sizeof name, "%sU%d", write ? "Set" : "Get", 8 * w);
            lua_pushinteger(L, w);
            lua_pushboolean(L, write);
            lua_pushcclosure(L, operand, 2);
            lua_setfield(L, -2, name);
        }
    }
    lua_pop(L, 1);
    for (int script = 0; script <= 1; script++) {
        lua_pushlightuserdata(L, b);
        lua_pushboolean(L, script);
        lua_pushcclosure(L, subscribe, 2);
        lua_setfield(L, -2, script ? "OnScript" : "On");
    }
    lua_newtable(L);
    static const struct { const char *name; int id; } storage[] = {
        {"Store", LUA_STORE}, {"Load", LUA_LOAD}, {"InStep", LUA_IN_STEP}
    };
    for (size_t j = 0; j < COUNT(storage); ++j) {
        int id = storage[j].id;
        lua_pushlightuserdata(L, b);
        lua_pushinteger(L, id);
        lua_pushcclosure(L, service, 2);
        lua_setfield(L, -2, storage[j].name);
    }
    lua_setfield(L, -2, "Storage");
    static const char objects[] =
#include "objects.inc"
    ;
    if (luaL_loadbufferx(L, objects, sizeof objects - 1, "@eidos/objects.lua", "t"))
        lua_error(L);
    lua_newtable(L);
    for (size_t j = 0; j < COUNT(constants); j++) {
        lua_pushinteger(L, constants[j].value);
        lua_setfield(L, -2, constants[j].name);
    }
    for (size_t j = 0; j < COUNT(calls); j++) {
        lua_pushlightuserdata(L, b);
        lua_pushinteger(L, j);
        lua_pushcclosure(L, service, 2);
        lua_setfield(L, -2, calls[j].name);
    }
    lua_pushlightuserdata(L, b);
    lua_pushcclosure(L, show_reward, 1);
    lua_setfield(L, -2, "ShowReward");
    /* Only the embedded library receives the raw reference accessors. */
    lua_newtable(L);
    bind_access(L, b);
#define CAPACITY(name) lua_pushinteger(L, BW_REGION_##name); lua_setfield(L, -2, "REGION_" #name)
    CAPACITY(MAX);
    CAPACITY(ZONES);
    CAPACITY(TOWNS);
    CAPACITY(BADGES);
#undef CAPACITY
    lua_pushlightuserdata(L, b);
    lua_pushcclosure(L, watch_zones, 1);
    lua_setfield(L, -2, "WatchZones");
    lua_getglobal(L, "setmetatable");
    lua_call(L, 3, 3); /* Game, actor update, private field access */
    lua_insert(L, -3);
    b->update = luaL_ref(L, LUA_REGISTRYINDEX);
    lua_setfield(L, -3, "Game");
    static const char quest[] =
#include "quest.inc"
    ;
    if (luaL_loadbufferx(L, quest, sizeof quest - 1, "@eidos/quest.lua", "t")) lua_error(L);
    lua_pushlightuserdata(L, b);
    lua_pushcclosure(L, register_quest, 1);
    lua_rotate(L, -3, -1); /* quest chunk, register, field */
    lua_pushlightuserdata(L, b);
    lua_pushcclosure(L, publish_journal, 1);
    static const char journal[] =
#include "journal.inc"
    ;
    if (luaL_loadbufferx(L, journal, sizeof journal - 1, "@eidos/journal.lua", "t")) lua_error(L);
    lua_call(L, 0, 1);
    lua_pushlightuserdata(L, b);
    lua_pushcclosure(L, storage_blocked, 1);
    lua_call(L, 5, 1);
    lua_setfield(L, -2, "Quest");
    lua_pushnil(L);
    lua_setglobal(L, "setmetatable");
}

static void push_value(lua_State *L, const LuaField *f, const u8 *ptr)
{
    if (f->width == sizeof(BwMonRef)) {
        BwMonRef mon;
        memcpy(&mon, ptr, sizeof mon);
        lua_createtable(L, 0, 5);
#define FIELD(k) lua_pushinteger(L, mon.k); lua_setfield(L, -2, #k)
        FIELD(handle); FIELD(place); FIELD(side); FIELD(box); FIELD(slot);
#undef FIELD
        return;
    }
    u32 value = 0;
    for (int j = 0; j < f->width; j++) value |= (u32)ptr[j] << (8 * j);
    s64 n = value;
    if (f->sign && (value >> (8 * f->width - 1))) n -= (s64)1 << (8 * f->width);
    lua_pushinteger(L, n);
}

typedef struct {
    BwLuaHook *hook;
    const LuaEvent *event;
    void *payload;
} Invocation;

/* Build arguments and validate changes inside the protected call. Keep
 * the Lua object rooted until validation ends, even if the script drops it. */
static int invoke(lua_State *L)
{
    Invocation *in = lua_touserdata(L, 1);
    const LuaEvent *e = in->event;
    u8 *data = in->payload;
    BwScriptCommand *copy = NULL;
    if (!e) {
        copy = lua_newuserdatauv(L, sizeof *copy, 0);
        memcpy(copy, data, sizeof *copy);
        luaL_setmetatable(L, "Eidos.Command");
    } else {
        lua_newtable(L);
        for (const LuaField *f = e->fields; f->name; f++) {
            if (f->count) {
                lua_createtable(L, f->count, 0);
                for (int j = 0; j < f->count; j++) {
                    push_value(L, f, data + f->offset + j * f->width);
                    lua_rawseti(L, -2, j + 1);
                }
            } else push_value(L, f, data + f->offset);
            lua_setfield(L, 2, f->name);
        }
    }
    lua_rawgeti(L, LUA_REGISTRYINDEX, in->hook->ref);
    lua_pushvalue(L, 2);
    lua_call(L, 1, 1);
    if (e) {
        for (const LuaField *f = e->fields; f->name; f++) {
            if (!f->writable) continue;
            lua_getfield(L, 2, f->name);
            if (f->count) luaL_checktype(L, -1, LUA_TTABLE);
            for (int k = 0; k < (f->count ? f->count : 1); k++) {
                if (f->count) lua_rawgeti(L, -1, k + 1);
                u32 value = (u32)checked(L, lua_gettop(L), 8 * f->width, f->sign);
                if (f->count) lua_pop(L, 1);
                for (int j = 0; j < f->width; j++)
                    data[f->offset + k * f->width + j] = (u8)(value >> (8 * j));
            }
            lua_pop(L, 1);
        }
    } else memcpy(data, copy, sizeof *copy);
    return 1;
}

static int dispatch(int vm, u32 key, const LuaEvent *e, void *payload, const char *ns)
{
    int result = 0;
    size_t size = e ? (size_t)e->size : sizeof(BwScriptCommand);
    u8 temp[512];
    if (size > sizeof temp) return 0;
    for (u32 j = 0; j < BW_MOD_LOADER_MAX; j++) {
        BwLuaBindings *b = bw_lua_bindings(j);
        if (!b) continue;
        if (ns) {
            BwModLua mod;
            if (!bw_mod_loader_lua(j, &mod) || !mod.ns || strcmp(ns, mod.ns)) continue;
        }
        if (payload && b->quest_blocked && vm == -1 && key == BW_EVENT_SAVE_BEGIN) {
            BwLuaRequest request = {0};
            bw_lua_service(j, LUA_SAVE_FAILED, &request, NULL);
        }
        lua_State *L = b->L;
        for (int k = 0; k < b->count; k++) {
            BwLuaHook *hook = &b->hooks[k];
            if (hook->vm != vm || hook->key != key || hook->ref == LUA_NOREF) continue;
            if (!payload) { result++; continue; }
            if (b->busy) continue; /* do not re-enter a running handler */
            if (b->quest_blocked && (vm != -1 || (key != BW_EVENT_SAVE_LOAD &&
                key != BW_EVENT_GAME_NEW && key != BW_EVENT_MENU_OPEN &&
                key != BW_EVENT_CONFIRM_DONE && key != LUA_NPC_INTERACT))) continue;
            memcpy(temp, payload, size);
            Invocation in = {hook, e, temp};
            if (vm == -1 && (key == BW_EVENT_MENU_OPEN || key == BW_EVENT_SAVE_BEGIN ||
                             key == BW_EVENT_SAVE_LOAD || key == BW_EVENT_GAME_NEW))
                bw_lua_bulk_budget(L);
            else
                bw_lua_budget(L);
            lua_pushcfunction(L, invoke);
            lua_pushlightuserdata(L, &in);
            b->busy = 1;
            if (vm == -1 && key == BW_EVENT_ENCOUNTER_WILD) {
                const BwEncounterWild *roll = payload;
                b->fishing_roll = roll->method == BW_ENCOUNTER_FISHING && roll->species && !roll->double_;
            }
            int error = lua_pcall(L, 1, 1, 0);
            b->fishing_roll = 0;
            b->busy = 0;
            if (error) {
                char phase[64];
                snprintf(phase, sizeof phase, "%s %u", e ? e->name : "opcode", key);
                bw_lua_report(j, L, phase);
                if (vm == -1 && key == BW_EVENT_SAVE_BEGIN) {
                    /* A failed store cannot acknowledge a completed save.
                     * Keep the handler for the player's next attempt. */
                    BwLuaRequest request = {0};
                    bw_lua_service(j, LUA_SAVE_FAILED, &request, NULL);
                } else {
                    luaL_unref(L, LUA_REGISTRYINDEX, hook->ref);
                    hook->ref = LUA_NOREF;
                }
            } else {
                memcpy(payload, temp, size);
                int refuse = lua_isboolean(L, -1) ? lua_toboolean(L, -1) :
                             lua_isinteger(L, -1) && lua_tointeger(L, -1) == 1;
                if (refuse && (!e || e->refusable)) result = 1;
                /* Only one quest may consume the press. Public SDK events
                 * still run every registered handler in load order. */
                if (result && vm == -1 && key == LUA_NPC_INTERACT) {
                    lua_pop(L, 1);
                    return 1;
                }
            }
            lua_pop(L, 1);
        }
    }
    return result;
}

int bw_lua_event(u32 kind, BwEvent *event)
{
    return bw_lua_event_for(kind, event, NULL);
}

int bw_lua_event_for(u32 kind, BwEvent *event, const char *ns)
{
    if (kind == LUA_TILE_INTERACT) {
        if (event && event->size != sizeof(BwPlayerStep)) return 0;
        /* Share the quest interaction hook and its first-consumer semantics.
         * The public player.step event remains non-refusable. */
        LuaEvent tile = events[BW_EVENT_PLAYER_STEP];
        tile.name = "tile interaction";
        tile.refusable = 1;
        return dispatch(-1, LUA_NPC_INTERACT, &tile, event, NULL);
    }
    if (kind == LUA_NPC_HIDE || kind == LUA_NPC_INTERACT) {
        if (event && event->size != sizeof(BwNpcTalk)) return 0;
        return dispatch(-1, kind, &events[BW_EVENT_NPC_TALK], event, NULL);
    }
    if (kind >= COUNT(events) || !events[kind].name ||
        (event && event->size != (u32)events[kind].size)) return 0;
    /* A save can replace the field without changing its zone number. */
    if (kind == BW_EVENT_SAVE_LOAD) {
        for (u32 j = 0; j < BW_MOD_LOADER_MAX; j++) {
            BwLuaBindings *b = bw_lua_bindings(j);
            if (!b || (!b->actors && !b->watch_zones)) continue;
            if (!event) return 1 + dispatch(-1, kind, &events[kind], NULL, NULL);
            b->reset_zone = 1;
            if (!b->actors) continue;
            BwLuaRequest request = {0};
            bw_lua_service(j, LUA_ACTORS_CLEAR, &request, NULL);
        }
    }
    return dispatch(-1, kind, &events[kind], event, ns);
}

int bw_lua_script(u32 vm, BwScriptCommand *cmd)
{
    if (vm > 1 || !cmd || cmd->nargs > BW_SCRIPT_ARGS_MAX) return 0;
    return dispatch((int)vm, cmd->opcode, NULL, cmd, NULL);
}

const char *bw_lua_event_name(u32 kind)
{
    return kind < COUNT(events) ? events[kind].name : NULL;
}
