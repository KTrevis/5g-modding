#include "bind_access.h"
#include <string.h>
#include "battle_profile.h"
#define COUNT(a) (sizeof(a) / sizeof((a)[0]))

/* A scripted menu is a bounded value, never a pointer into Lua storage.
 * Keep the copy on the Lua stack until the synchronous service returns. */
static void profile_text(lua_State *L, BwBattleText dst)
{
    size_t n;
    const char *text = luaL_optlstring(L, -1, "", &n);
    if (n >= sizeof(BwBattleText) || memchr(text, 0, n))
        luaL_error(L, "battle text exceeds 127 bytes or contains a NUL");
    memcpy(dst, text, n + 1);
    lua_pop(L, 1);
}

static void profile_lines(lua_State *L, int index, const char *name, BwBattleText *lines, size_t count)
{
    lua_getfield(L, index, name);
    luaL_checktype(L, -1, LUA_TTABLE);
    for (size_t i = 0; i < count; ++i) {
        lua_geti(L, -1, i + 1);
        profile_text(L, lines[i]);
    }
    lua_pop(L, 1);
}

static int profile_number(lua_State *L, int index, const char *name, int min, int max)
{
    lua_getfield(L, index, name);
    lua_Integer n = min == 0 ? luaL_optinteger(L, -1, 0) : luaL_checkinteger(L, -1);
    if (n < min || n > max) luaL_error(L, "invalid battle profile field %s", name);
    lua_pop(L, 1);
    return (int)n;
}

static int profile_bool(lua_State *L, int index, const char *name)
{
    lua_getfield(L, index, name);
    if (!lua_isnil(L, -1)) luaL_checktype(L, -1, LUA_TBOOLEAN);
    int value = lua_toboolean(L, -1);
    lua_pop(L, 1);
    return value;
}

/* The optional presentation, menu and turn handler describe the native
 * capabilities independently. No function or Lua pointer crosses the bridge. */
static char *battle_profile(lua_State *L, int index, int attaching)
{
    luaL_checktype(L, index, LUA_TTABLE);
    BwBattleProfile *p = lua_newuserdatauv(L, sizeof *p, 0);
    memset(p, 0, sizeof *p);
    p->mask = profile_number(L, index, "mask", 0, BW_TIMED_MASK);
    p->demo = profile_bool(L, index, "demo");
    p->instructor = profile_number(L, index, "instructor", 0, 255);
    p->trainer = profile_bool(L, index, "trainer");
    p->originalBackdrop = profile_bool(L, index, "originalBackdrop");
    p->markSeen = profile_bool(L, index, "markSeen");
    lua_getfield(L, index, "turn");
    p->interactive = !lua_isnil(L, -1);
    if (p->interactive) luaL_checktype(L, -1, LUA_TFUNCTION);
    lua_pop(L, 1);
    lua_getfield(L, index, "commands");
    p->commandsEnabled = !lua_isnil(L, -1);
    if (p->commandsEnabled) luaL_checktype(L, -1, LUA_TTABLE);
    lua_pop(L, 1);
    luaL_argcheck(L, !p->demo || (!p->mask && !p->commandsEnabled && !attaching), index,
                  "a demonstration cannot attach to or control another battle");
    luaL_argcheck(L, !p->instructor || (p->demo && p->trainer), index, "unexpected instructor skin");
    luaL_argcheck(L, !p->interactive || p->commandsEnabled, index, "turn requires commands");
    luaL_argcheck(L, p->mask != BW_FIXED_MASK || p->commandsEnabled, index, "fixed mask requires commands");
    luaL_argcheck(L, !p->trainer || p->demo || p->interactive, index, "trainer requires an interactive menu or demo");
    if (p->trainer) p->releaseFrame = profile_number(L, index, "releaseFrame", 1, 599);
    if (p->demo && p->trainer) {
        p->frames = profile_number(L, index, "frames", p->releaseFrame + 1, 600);
        p->ball = profile_number(L, index, "ball", 1, BW_BATTLE_LAST_BALL);
    }
    if (p->mask) {
        p->maskColor = profile_number(L, index, "maskColor", 0, 32767);
        if (p->mask == BW_TIMED_MASK) p->frames = profile_number(L, index, "frames", 1, 600);
    }
    if (p->mask || (p->demo && p->trainer))
        profile_lines(L, index, "intro", p->intro, COUNT(p->intro));
    if (!p->commandsEnabled) return (char *)p;
    p->stockCount = profile_number(L, index, "stockCount", 0, 255);
    p->release = profile_number(L, index, "release", 0, 65535);
    lua_getfield(L, index, "stock");
    profile_text(L, p->stock);
    profile_lines(L, index, "status", p->status, COUNT(p->status));
    lua_getfield(L, index, "commands");
    int canExit = 0, projectile = 0;
    for (int i = 0; i < BW_BATTLE_COMMANDS; ++i) {
        BwBattleCommand *command = &p->commands[i];
        lua_geti(L, -1, i + 1);
        luaL_checktype(L, -1, LUA_TTABLE);
        lua_getfield(L, -1, "label");
        profile_text(L, command->label);
        lua_getfield(L, -1, "message");
        profile_text(L, command->message);
        command->icon = profile_number(L, -1, "icon", 0, 65535);
        command->impact = profile_number(L, -1, "impact", 0, 65535);
        command->escape = profile_number(L, -1, "escape", 0, BW_OPPONENT_LEAVES);
        canExit |= command->escape;
        projectile |= command->icon;
        lua_pop(L, 1);
    }
    lua_pop(L, 1);
    luaL_argcheck(L, p->interactive || canExit, index, "scripted menu has no exit");
    if (projectile) {
        luaL_argcheck(L, p->trainer, index, "projectile requires a trainer");
        p->flightFrames = profile_number(L, index, "flightFrames", 1, 600);
        p->throwFrames = profile_number(L, index, "throwFrames", p->releaseFrame + p->flightFrames, 600);
    }
    return (char *)p;
}

static s64 wild_traits(lua_State *L, int index)
{
    luaL_checktype(L, index, LUA_TTABLE);
    s64 traits = (s64)profile_number(L, index, "form", 0, 255) << WILD_FORM |
                 (s64)profile_bool(L, index, "shiny") << WILD_SHINY |
                 (s64)profile_number(L, index, "ability", 0, 3) << WILD_ABILITY;
    if (lua_getfield(L, index, "ivs") != LUA_TNIL) {
        luaL_checktype(L, -1, LUA_TTABLE);
        luaL_argcheck(L, lua_rawlen(L, -1) == 6, index, "expected six IVs");
        traits |= (s64)1 << WILD_HAS_IVS;
        for (int i = 0; i < 6; i++) {
            lua_rawgeti(L, -1, i + 1);
            traits |= (s64)checked(L, -1, 5, 0) << (WILD_IVS + 5*i);
            lua_pop(L, 1);
        }
    }
    lua_pop(L, 1);
    return traits;
}

int bw_bind_battle(lua_State *L, BwLuaBindings *b, int id)
{
    BwLuaRequest r = {0};
    char *bytes = NULL;
    char text[LUA_TEXT_CAP];
    switch (id) {
    case LUA_ATTACH_BATTLE:
        if (!b->fishing_roll) return 0;
        bytes = battle_profile(L, 1, 1);
        r.args[2] = sizeof(BwBattleProfile);
        break;
    case LUA_BATTLE_TURN:
        if (lua_gettop(L)) {
            luaL_argcheck(L, lua_gettop(L) == 2, 2, "expected a command and a turn result");
            r.args[0] = checked(L, 1, 8, 0);
            luaL_argcheck(L, r.args[0] >= 1 && r.args[0] <= BW_BATTLE_COMMANDS, 1, "invalid command");
            luaL_checktype(L, 2, LUA_TTABLE);
            r.args[1] = profile_bool(L, 2, "caught");
            r.args[2] = profile_number(L, 2, "shakes", 0, 3);
            r.args[3] = profile_number(L, 2, "state", 0, 3);
            r.stock = profile_number(L, 2, "stock", 0, 255);
            r.ball = profile_number(L, 2, "ball", 0, BW_BATTLE_LAST_BALL);
            r.escape = profile_number(L, 2, "escape", 0, BW_OPPONENT_LEAVES);
            luaL_argcheck(L, !r.args[1] || r.ball, 2, "capture requires a ball");
        }
        break;
    case LUA_WILD_BATTLE:
        if (!lua_isnoneornil(L, 4)) r.args[3] = checked(L, 4, 16, 0);
        if (!lua_isnoneornil(L, 3)) {
            bytes = battle_profile(L, 3, 0);
            r.args[2] = sizeof(BwBattleProfile);
        }
        r.args[0] = checked(L, 1, 16, 0);
        r.args[1] = checked(L, 2, 8, 0);
        if (!lua_isnoneornil(L, 5)) r.args[1] |= wild_traits(L, 5);
        break;
    case LUA_COPY_TRAINER: {
        /* Keep the buffer alive on the Lua stack across the service call. */
        int type = lua_isnoneornil(L, 5) ? 0 : checked(L, 5, 8, 0);
        int seed = lua_isnoneornil(L, 6) ? 0 : checked(L, 6, 16, 0);
        luaL_checktype(L, 3, LUA_TTABLE);
        luaL_checktype(L, 4, LUA_TTABLE);
        BwLuaTrainerCopy *copy = lua_newuserdatauv(L, sizeof *copy, 0);
        memset(copy, 0, sizeof *copy);
        size_t n;
        const char *name = luaL_checklstring(L, 1, &n);
        luaL_argcheck(L, n && n < sizeof copy->name && !memchr(name, 0, n), 1, "invalid trainer name");
        memcpy(copy->name, name, n);
        copy->source = checked(L, 2, 16, 0);
        copy->type = type;
        copy->seed = seed;
        n = lua_rawlen(L, 3);
        luaL_argcheck(L, n && n <= 6, 3, "expected 1..6 slots");
        copy->count = n;
        for (int i = 0; i < copy->count; i++) {
            lua_rawgeti(L, 3, i+1);
            copy->slots[i] = checked(L, -1, 8, 0);
            lua_pop(L, 1);
        }
        for (int i = 0; i < 4; i++) {
            lua_rawgeti(L, 4, bw_trainer_speech_kinds[i]);
            if (i == 3 || !lua_isnil(L, -1)) {
                const char *line = luaL_checklstring(L, -1, &n);
                luaL_argcheck(L, n && n < sizeof copy->lines[i] && !memchr(line, 0, n), 4, "invalid speech");
                memcpy(copy->lines[i], line, n);
            }
            lua_pop(L, 1);
        }
        bytes = (char *)copy;
        r.args[0] = sizeof *copy;
        break;
    }
    case LUA_DEFINE_TRAINER: {
        _Static_assert(sizeof(BwLuaTrainer) <= LUA_TEXT_CAP, "trainer exceeds service buffer");
        BwLuaTrainer t = {0};
        size_t n;
        const char *name = luaL_checklstring(L, 1, &n);
        luaL_argcheck(L, n && n < sizeof t.name && !memchr(name, 0, n), 1, "invalid trainer name");
        memcpy(t.name, name, n);
        t.type = (u8)checked(L, 2, 8, 0);
        luaL_checktype(L, 3, LUA_TTABLE);
        size_t count = lua_rawlen(L, 3);
        luaL_argcheck(L, count && count <= 6, 3, "expected 1..6 Pokemon");
        if (!lua_isnoneornil(L, 7)) {
            luaL_checktype(L, 7, LUA_TBOOLEAN);
            r.args[2] = lua_toboolean(L, 7);
            luaL_argcheck(L, !r.args[2] || count >= 2, 3, "double battles require two Pokemon");
        }
        t.count = (u8)count;
        for (int i = 0; i < t.count; ++i) {
            lua_rawgeti(L, 3, i + 1);
            luaL_checktype(L, -1, LUA_TTABLE);
            for (int k = 0; k < 6; ++k) {
                lua_rawgeti(L, -1, k < 2 ? k+1 : k+2);
                if (k < 3 || !lua_isnil(L, -1)) t.party[i][k] = (u16)checked(L, -1, 16, 0);
                lua_pop(L, 1);
            }
            lua_getfield(L, -1, "training");
            if (!lua_isnil(L, -1)) {
                luaL_checktype(L, -1, LUA_TTABLE);
                t.training[i].enabled = 1;
                for (int j = 0; j < 2; j++) {
                    lua_getfield(L, -1, j ? "evs" : "ivs");
                    luaL_checktype(L, -1, LUA_TTABLE);
                    luaL_argcheck(L, lua_rawlen(L, -1) == 6, 3, "expected six stats");
                    u8 *stats = j ? t.training[i].evs : t.training[i].ivs;
                    for (int k = 0; k < 6; k++) {
                        lua_rawgeti(L, -1, k + 1);
                        stats[k] = (u8)checked(L, -1, j ? 8 : 5, 0);
                        lua_pop(L, 1);
                    }
                    lua_pop(L, 1);
                }
                t.training[i].nature = profile_number(L, -1, "nature", 0, 24);
                t.training[i].friendship = profile_number(L, -1, "friendship", 0, 255);
                t.training[i].shiny = profile_bool(L, -1, "shiny");
            }
            lua_pop(L, 2);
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
        }
        if (!lua_isnoneornil(L, 4)) r.args[3] = checked(L, 4, 16, 0);
        if (!lua_isnoneornil(L, 5)) {
            BwRivalDuel duel = {0};
            memcpy(duel.name, name, len + 1);
            luaL_checktype(L, 5, LUA_TTABLE);
            luaL_argcheck(L, lua_rawlen(L, 5) == 2, 5, "expected Red and Blue");
            for (int i = 0; i < 2; ++i) {
                lua_rawgeti(L, 5, i + 1);
                luaL_checktype(L, -1, LUA_TTABLE);
                luaL_argcheck(L, lua_rawlen(L, -1) == 6, 5, "expected species, level and four moves");
                for (int j = 0; j < 6; ++j) {
                    lua_rawgeti(L, -1, j + 1);
                    u16 value = checked(L, -1, 16, 0);
                    luaL_argcheck(L, value && (j != 1 || value <= 100), 5, "invalid partner");
                    if (!j) duel.allies[i].species = value;
                    else if (j == 1) duel.allies[i].level = value;
                    else duel.allies[i].moves[j-2] = value;
                    lua_pop(L, 1);
                }
                lua_pop(L, 1);
            }
            lua_getfield(L, 5, "names");
            if (!lua_isnil(L, -1)) {
                luaL_checktype(L, -1, LUA_TTABLE);
                size_t count = lua_rawlen(L, -1);
                luaL_argcheck(L, count == 2 || count == 5, 5, "expected two partners and optionally three opponents");
                for (size_t i = 0; i < count; ++i) {
                    lua_rawgeti(L, -1, i + 1);
                    size_t n;
                    const char *label = luaL_checklstring(L, -1, &n);
                    luaL_argcheck(L, n && n < sizeof duel.vs.label[i] && !memchr(label, 0, n), 5, "invalid VS name");
                    memcpy(duel.vs.label[i], label, n);
                    lua_pop(L, 1);
                }
            }
            lua_pop(L, 1);
            memcpy(text, &duel, sizeof duel);
            r.args[0] = sizeof duel;
        }
        break;
    }
    default: return luaL_error(L, "unknown service");
    }
    if (!bw_lua_service(b->slot, id, &r, bytes)) lua_pushnil(L);
    else lua_pushinteger(L, r.result);
    return 1;
}
