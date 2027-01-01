#include "bindings.h"
#include "bind_access.h"
#include "game.h"
#include "reward.h"
#include "mod_state.h"
#include "mod_loader.h"
#include <lauxlib.h>
#include <stdio.h>
#include <string.h>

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
    case LUA_MON_FIELD_PP_UP1: case LUA_MON_FIELD_PP_UP2:
    case LUA_MON_FIELD_PP_UP3: case LUA_MON_FIELD_PP_UP4:
        return place != BW_MON_BATTLE && value <= 3;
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
        id != LUA_POSITION && id != LUA_PLAYER_NAME && id != LUA_PLAYER_SEX &&
        id != LUA_SEASONLESS && id != LUA_MOVE_REMINDER) /* static data, registered as the mod loads */
        return luaL_error(L, "modify the game from a callback");
    switch (id) {
    case LUA_PLAY_CRY:
    case LUA_FIELD_OVERLAY:
    case LUA_FIELD_PANEL:
    case LUA_WILD_TABLE:
    case LUA_WILD_SPOT:
    case LUA_CLOCK_HOUR:
    case LUA_CLOCK_DAY:
    case LUA_CLOCK_WEEKDAY:
    case LUA_LOOK:
    case LUA_LOOK_SHOWN:
    case LUA_FIELD_TIMER:
    case LUA_RECORD_BOARD:
    case LUA_PIXEL_SCREEN:
    case LUA_CHANGE_MUSIC:
    case LUA_PLAY_SE:
    case LUA_GAME_CLEAR:
    case LUA_MUSIC_BUSY:
    case LUA_FIELD_MUSIC:
    case LUA_WATER_CURRENT:
    case LUA_FIELD_MOVE_CUTIN:
    case LUA_RADIAL_LIGHT:
    case LUA_HOLD_DPAD:
    case LUA_WARP:
    case LUA_TELEPORT:
    case LUA_FIELD_READY:
        return bw_bind_field(L, b, id);
    case LUA_REGION_STATE:
    case LUA_MAP_ROAMERS:
    case LUA_MAP_MARKERS:
    case LUA_MAP_REGIONS:
    case LUA_DEX_REGIONS:
    case LUA_SEASONLESS:
    case LUA_CUSTOM_FLY:
    case LUA_TAKE_FLY:
        return bw_bind_regions(L, b, id);
    case LUA_ATTACH_BATTLE:
    case LUA_BATTLE_TURN:
    case LUA_WILD_BATTLE:
    case LUA_COPY_TRAINER:
    case LUA_DEFINE_TRAINER:
    case LUA_TRAINER_DUEL:
        return bw_bind_battle(L, b, id);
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
    case LUA_ITEM_HELD:
        r.args[0] = checked(L, 1, 16, 0);
        break;
    case LUA_ITEM_REMOVE:
        r.args[0] = checked(L, 1, 16, 0);
        r.args[1] = checked(L, 2, 16, 0);
        break;
    case LUA_SELECT_PARTY:
        r.args[0] = checked(L, 1, 1, 0);
        break;
    case LUA_REPEL: /* no item reads the steps left */
        r.args[0] = lua_isnoneornil(L, 1) ? 0 : checked(L, 1, 16, 0);
        break;
    case LUA_MOVE_REMINDER:
        luaL_checktype(L, 1, LUA_TBOOLEAN);
        r.args[0] = lua_toboolean(L, 1);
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
    case LUA_ABILITY_LABEL:
        r.args[2] = checked(L, 2, 8, 0);
        r.args[3] = checked(L, 3, 2, 0);
        /* fall through */
    case LUA_PLACE_NAME:
    case LUA_SEEN_SPECIES_NAME:
    case LUA_MOVE_LABEL:
    case LUA_ITEM_LABEL:
        bytes = text;
        r.args[0] = sizeof text;
        r.args[1] = checked(L, 1, 16, 0);
        break;
    case LUA_GIFT_EGG:
    case LUA_DEX_SIGHTING:
        r.args[0] = checked(L, 1, 16, 0);
        break;
    case LUA_PLAYER_SEX: break;
    case LUA_DEX_PAGE:
        r.args[0] = checked(L, 1, 16, 0);
        r.args[1] = checked(L, 2, 16, 0);
        break;
    case LUA_GIFT:
    case LUA_PARTY_ADD:
        r.args[0] = checked(L, 1, 16, 0);
        r.args[1] = checked(L, 2, 8, 0);
        break;
    case LUA_DAYCARE_DEPOSIT:
    case LUA_DAYCARE_WITHDRAW:
        r.args[0] = checked(L, 1, 32, 0);
        r.args[1] = checked(L, 2, 32, 0);
        r.args[2] = lua_toboolean(L, 3);
        if (id == LUA_DAYCARE_WITHDRAW) r.args[3] = checked(L, 4, 8, 0);
        break;
    case LUA_DAYCARE_EGG:
        r.args[2] = checked(L, 1, 8, 0);
        break;
    case LUA_DAYCARE_INFO:
        r.args[2] = lua_toboolean(L, 1);
        r.args[3] = checked(L, 2, 8, 0);
        break;
    case LUA_OPEN_PC:
    case LUA_STARTER_OPEN:
    case LUA_STARTER_RESULT:
    case LUA_GIVE_POKEDEX:
    case LUA_HEAL_PARTY:
    case LUA_POSITION: break;
    case LUA_PLAYER_NAME: bytes = text; break;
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
    if (id == LUA_DAYCARE_INFO && r.result == 1) {
        lua_pushinteger(L, r.result);
        for (int j = 0; j < 4; j++) lua_pushinteger(L, r.args[j]);
        lua_pushinteger(L, r.mon.personality);
        lua_pushinteger(L, r.daycare_compatibility);
        lua_createtable(L, 10, 0);
        for (int j = 0; j < 10 && r.daycare_name[j] && r.daycare_name[j] != 0xffff; ++j) {
            lua_pushinteger(L, r.daycare_name[j]);
            lua_seti(L, -2, j + 1);
        }
        return 8;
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
    } else if (id == LUA_ITEM_LABEL || id == LUA_MOVE_LABEL || id == LUA_SEEN_SPECIES_NAME ||
               id == LUA_ABILITY_LABEL || id == LUA_PLACE_NAME) lua_pushlstring(L, text, (size_t)r.result);
    else lua_pushinteger(L, r.result);
    return 1;
}

static void bind_access(lua_State *L, BwLuaBindings *b)
{
    static const struct { const char *name; int id, place; } methods[] = {
        {"GiftEgg", LUA_GIFT_EGG, -1}, {"DaycareEgg", LUA_DAYCARE_EGG, -1},
        {"DaycareInfo", LUA_DAYCARE_INFO, -1},
        {"DaycareDeposit", LUA_DAYCARE_DEPOSIT, -1},
        {"DaycareWithdraw", LUA_DAYCARE_WITHDRAW, -1},
        {"SelectParty", LUA_SELECT_PARTY, -1},
        {"Repel", LUA_REPEL, -1}, {"MoveReminder", LUA_MOVE_REMINDER, -1},
        {"PlayerSex", LUA_PLAYER_SEX, -1}, {"DexSighting", LUA_DEX_SIGHTING, -1},
        {"Catalog", LUA_CATALOG, -1}, {"DexPage", LUA_DEX_PAGE, -1},
        {"SeenSpeciesName", LUA_SEEN_SPECIES_NAME, -1},
        {"ItemLabel", LUA_ITEM_LABEL, -1}, {"MoveName", LUA_MOVE_LABEL, -1},
        {"OpenPC", LUA_OPEN_PC, -1},
        {"OpenShop", LUA_OPEN_SHOP, -1},
        {"StarterOpen", LUA_STARTER_OPEN, -1}, {"StarterResult", LUA_STARTER_RESULT, -1},
        {"WildBattle", LUA_WILD_BATTLE, -1}, {"BattleTurn", LUA_BATTLE_TURN, -1},
        {"AttachBattle", LUA_ATTACH_BATTLE, -1},
        {"CopyTrainer", LUA_COPY_TRAINER, -1},
        {"DefineTrainer", LUA_DEFINE_TRAINER, -1},
        {"TrainerDuel", LUA_TRAINER_DUEL, -1}, {"HealParty", LUA_HEAL_PARTY, -1},
        {"SetWaterCurrent", LUA_WATER_CURRENT, -1},
        {"SetRadialLight", LUA_RADIAL_LIGHT, -1},
        {"CustomFly", LUA_CUSTOM_FLY, -1}, {"TakeFly", LUA_TAKE_FLY, -1},
        {"StartFieldMoveCutIn", LUA_FIELD_MOVE_CUTIN, -1},
        {"FieldReady", LUA_FIELD_READY, -1}, {"GivePokedex", LUA_GIVE_POKEDEX, -1},
        {"RegionState", LUA_REGION_STATE, -1},
        {"SetMapRoamers", LUA_MAP_ROAMERS, -1},
        {"MapMarkers", LUA_MAP_MARKERS, -1},
        {"SetMapRegions", LUA_MAP_REGIONS, -1},
        {"SetPokedexRegions", LUA_DEX_REGIONS, -1},
        {"DisableSeasons", LUA_SEASONLESS, -1},
        {"FieldOverlay", LUA_FIELD_OVERLAY, -1}, {"FieldPanel", LUA_FIELD_PANEL, -1},
        {"WildTable", LUA_WILD_TABLE, -1}, {"WildSpot", LUA_WILD_SPOT, -1},
        {"AbilityLabel", LUA_ABILITY_LABEL, -1}, {"PlaceName", LUA_PLACE_NAME, -1}, {"PlayCry", LUA_PLAY_CRY, -1},
        {"PixelScreen", LUA_PIXEL_SCREEN, -1}, {"ClockHour", LUA_CLOCK_HOUR, -1}, {"ClockWeekday", LUA_CLOCK_WEEKDAY, -1}, {"ClockDay", LUA_CLOCK_DAY, -1}, {"SetLook", LUA_LOOK, -1}, {"LookShown", LUA_LOOK_SHOWN, -1},
        {"FieldTimer", LUA_FIELD_TIMER, -1}, {"RecordBoard", LUA_RECORD_BOARD, -1},
        {"HoldDpad", LUA_HOLD_DPAD, -1},
        {"Teleport", LUA_TELEPORT, -1}, {"Warp", LUA_WARP, -1},
        {"ItemHeld", LUA_ITEM_HELD, -1},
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

static int publish_pause(lua_State *L)
{
    BwLuaBindings *b = lua_touserdata(L, lua_upvalueindex(1));
    lua_pushvalue(L, lua_upvalueindex(2));
    lua_call(L, 0, 1);
    size_t size = 0;
    const char *data = lua_isnil(L, -1) ? "" : luaL_checklstring(L, -1, &size);
    BwLuaRequest r = {.args = {size}};
    if (!b->live || size > LUA_TRANSFER_LIMIT || !bw_lua_service(b->slot, LUA_PAUSE_VIEW, &r, (char *)data))
        return luaL_error(L, "invalid pause view or size above 256 KiB");
    b->pause_view = size != 0;
    return 0;
}

/* Second phase of menu.open, after every data provider has run. */
enum { PAUSE_BUILD = -2 };
static int register_pause(lua_State *L)
{
    BwLuaBindings *b = lua_touserdata(L, lua_upvalueindex(1));
    if (b->live || b->count == COUNT(b->hooks))
        return luaL_error(L, "register pause entries during initialization");
    luaL_checktype(L, 1, LUA_TFUNCTION);
    for (int j = 0; j < b->count; ++j)
        if (b->hooks[j].vm == PAUSE_BUILD) return luaL_error(L, "only one pause entry per mod");
    lua_pushlightuserdata(L, b);
    lua_pushvalue(L, 1);
    lua_pushcclosure(L, publish_pause, 2);
    b->hooks[b->count++] = (BwLuaHook){PAUSE_BUILD, BW_EVENT_MENU_OPEN, luaL_ref(L, LUA_REGISTRYINDEX)};
    return 0;
}

static int register_field(lua_State *L)
{
    BwLuaBindings *b = lua_touserdata(L, lua_upvalueindex(1));
    if (b->live || b->field_update || b->count + 2 > (int)COUNT(b->hooks))
        return luaL_error(L, "register one field handler at load time");
    for (int i = 1; i <= 3; i++) luaL_checktype(L, i, LUA_TFUNCTION);
    for (int i = 0; i < 2; i++) {
        lua_pushvalue(L, i + 1);
        b->hooks[b->count++] = (BwLuaHook){-1, LUA_NPC_HIDE + i, luaL_ref(L, LUA_REGISTRYINDEX)};
    }
    lua_pushvalue(L, 3);
    b->field_update = luaL_ref(L, LUA_REGISTRYINDEX);
    return 0;
}

static int on_private_event(lua_State *L)
{
    BwLuaBindings *b = lua_touserdata(L, lua_upvalueindex(1));
    if (b->live) return luaL_error(L, "subscribe during mod initialization");
    if (b->count == COUNT(b->hooks)) return luaL_error(L, "too many subscriptions");
    luaL_checktype(L, 1, LUA_TFUNCTION);
    lua_pushvalue(L, 1);
    b->hooks[b->count++] = (BwLuaHook){-1, (u32)lua_tointeger(L, lua_upvalueindex(2)), luaL_ref(L, LUA_REGISTRYINDEX)};
    return 0;
}

static const LuaEvent egg_shiny_roll = {
    "egg.shiny.roll", sizeof(BwLuaEggShinyRoll), 0, (const LuaField[]){
        {"playerId", offsetof(BwLuaEggShinyRoll, playerId), 4, 0, 0, 0},
        {"extraRolls", offsetof(BwLuaEggShinyRoll, extraRolls), 1, 0, 0, 1},
        {0}}
};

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
        if (!strcmp(name, egg_shiny_roll.name)) hook.key = LUA_EGG_SHINY_ROLL;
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

/* Suspend gameplay while a mod is recovering its own save state. */
static int storage_blocked(lua_State *L)
{
    BwLuaBindings *b = lua_touserdata(L, lua_upvalueindex(1));
    luaL_checktype(L, 1, LUA_TBOOLEAN);
    b->storage_blocked = lua_toboolean(L, 1);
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
    static const struct { const char *name; int id; } callbacks[] = {
        {"OnFishingSlot", LUA_FISHING_SLOT}, {"OnFieldItem", LUA_FIELD_ITEM}, {"OnRoamer", LUA_ROAMER}
    };
    for (size_t j = 0; j < COUNT(callbacks); ++j) {
        lua_pushlightuserdata(L, b);
        lua_pushinteger(L, callbacks[j].id);
        lua_pushcclosure(L, on_private_event, 2);
        lua_setfield(L, -2, callbacks[j].name);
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
    lua_pushlightuserdata(L, b);
    lua_pushcclosure(L, storage_blocked, 1);
    lua_setfield(L, -2, "SetBlocked");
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
    bw_bind_region_limits(L);
    lua_pushlightuserdata(L, b);
    lua_pushcclosure(L, watch_zones, 1);
    lua_setfield(L, -2, "WatchZones");
    lua_getglobal(L, "setmetatable");
    lua_call(L, 3, 3); /* Game, actor update, field access */
    lua_insert(L, -3);
    b->update = luaL_ref(L, LUA_REGISTRYINDEX);
    lua_setfield(L, -3, "Game");
    lua_pushlightuserdata(L, b);
    lua_pushcclosure(L, register_field, 1);
    lua_setfield(L, -2, "Register");
    lua_setfield(L, -2, "Field");
    lua_pushlightuserdata(L, b);
    lua_pushcclosure(L, register_pause, 1);
    lua_setfield(L, -2, "OnPauseBuild");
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
        if (e == &egg_shiny_roll) {
            BwLuaEggShinyRoll egg;
            memcpy(&egg, data, sizeof egg);
            lua_createtable(L, 2, 0);
            for (int i = 0; i < 2; ++i) {
                lua_createtable(L, 0, 4);
#define PARENT_FIELD(k) lua_pushinteger(L, egg.parents[i].k); lua_setfield(L, -2, #k)
                PARENT_FIELD(species); PARENT_FIELD(otId); PARENT_FIELD(language); PARENT_FIELD(item);
#undef PARENT_FIELD
                lua_rawseti(L, -2, i + 1);
            }
            lua_setfield(L, 2, "parents");
        }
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
        if (payload && b->storage_blocked && vm == -1 && key == BW_EVENT_SAVE_BEGIN) {
            BwLuaRequest request = {0};
            bw_lua_service(j, LUA_SAVE_FAILED, &request, NULL);
        }
        lua_State *L = b->L;
        for (int k = 0; k < b->count; k++) {
            BwLuaHook *hook = &b->hooks[k];
            if (hook->vm != vm || hook->key != key || hook->ref == LUA_NOREF) continue;
            if (!payload) { result++; continue; }
            if (b->busy) continue; /* do not re-enter a running handler */
            if (b->storage_blocked && (vm != -1 || (key != BW_EVENT_SAVE_LOAD &&
                key != BW_EVENT_GAME_NEW && key != BW_EVENT_MENU_OPEN &&
                key != BW_EVENT_CONFIRM_DONE && key != LUA_NPC_INTERACT))) continue;
            memcpy(temp, payload, size);
            Invocation in = {hook, e, temp};
            if (vm == PAUSE_BUILD || (vm == -1 && (key == BW_EVENT_MENU_OPEN || key == BW_EVENT_SAVE_BEGIN ||
                             key == BW_EVENT_SAVE_LOAD || key == BW_EVENT_GAME_NEW)))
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
            int error = bw_lua_call(L, 1, 1);
            b->fishing_roll = 0;
            b->busy = 0;
            if (error) {
                if (vm == PAUSE_BUILD && b->pause_view) {
                    BwLuaRequest clear = {0};
                    bw_lua_service(j, LUA_PAUSE_VIEW, &clear, "");
                    b->pause_view = 0;
                }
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
                /* Only one handler may consume the press. Public SDK events
                 * still run every registered handler in load order. */
                if (result && vm == -1 && (key == LUA_NPC_INTERACT || key == LUA_FIELD_ITEM)) {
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
    if (kind == LUA_TABLE_LOOKUP) {
        BwLuaTableLookup *query = (BwLuaTableLookup *)event;
        if (!event || event->size != sizeof *query || query->name[sizeof query->name-1]) return 0;
        return bw_lua_lookup(query->name, query->key, &query->value);
    }
    if (kind == LUA_EGG_SHINY_ROLL) {
        if (event && event->size != sizeof(BwLuaEggShinyRoll)) return 0;
        return dispatch(-1, kind, &egg_shiny_roll, event, ns);
    }
    if (kind == LUA_FIELD_ITEM) {
        static const LuaField fields[] = {{"item", offsetof(BwLuaFieldItem, item), 2, 0, 0, 0}, {0}};
        static const LuaEvent use = {"field item", sizeof(BwLuaFieldItem), 1, fields};
        if (event && event->size != sizeof(BwLuaFieldItem)) return 0;
        return dispatch(-1, kind, &use, event, NULL);
    }
    if (kind == LUA_ROAMER) {
#define ROAM_FIELD(k, write) {#k, offsetof(BwLuaRoamer, k), sizeof(((BwLuaRoamer *)0)->k), 0, 0, write}
        static const LuaField fields[] = {
            ROAM_FIELD(species, 0), ROAM_FIELD(finished, 0), ROAM_FIELD(roaming, 1),
            ROAM_FIELD(personality, 1), ROAM_FIELD(ivs, 1), ROAM_FIELD(nature, 1),
            ROAM_FIELD(hp, 1), ROAM_FIELD(status, 1), {0}
        };
#undef ROAM_FIELD
        static const LuaEvent roam = {"roamer", sizeof(BwLuaRoamer), 0, fields};
        if (event && event->size != sizeof(BwLuaRoamer)) return 0;
        return dispatch(-1, kind, &roam, event, NULL);
    }
    if (kind == LUA_FISHING_SLOT) {
        static const LuaField fields[] = {
            {"rod", offsetof(BwLuaFishingSlot, rod), 2, 0, 0, 0},
            {"zone", offsetof(BwLuaFishingSlot, zone), 2, 0, 0, 0},
            {"weights", offsetof(BwLuaFishingSlot, weights), 4, 0, 0, 0},
            {"roll", offsetof(BwLuaFishingSlot, roll), 1, 0, 0, 0},
            {"slot", offsetof(BwLuaFishingSlot, slot), 1, 0, 0, 1},
            {0}
        };
        static const LuaEvent pick = {"fishing slot", sizeof(BwLuaFishingSlot), 0, fields};
        if (!ns || (event && event->size != sizeof(BwLuaFishingSlot))) return 0;
        return dispatch(-1, kind, &pick, event, ns);
    }
    if (kind == LUA_TILE_INTERACT) {
        if (event && event->size != sizeof(BwPlayerStep)) return 0;
        /* Share the field interaction hook and its first-consumer semantics.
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
    int result = dispatch(-1, kind, &events[kind], event, ns);
    if (kind == BW_EVENT_MENU_OPEN && (!event || !result)) {
        int views = dispatch(PAUSE_BUILD, kind, &events[kind], event, ns);
        if (!event) result += views;
    }
    return result;
}

int bw_lua_script(u32 vm, BwScriptCommand *cmd)
{
    if (vm > 1 || !cmd || cmd->nargs > BW_SCRIPT_ARGS_MAX) return 0;
    return dispatch((int)vm, cmd->opcode, NULL, cmd, NULL);
}

const char *bw_lua_event_name(u32 kind)
{
    if (kind == LUA_EGG_SHINY_ROLL) return egg_shiny_roll.name;
    return kind < COUNT(events) ? events[kind].name : NULL;
}
