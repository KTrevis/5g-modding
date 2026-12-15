#pragma once
#include "mod_api.h"

/* Fixed-width, pointer-free messages shared by native and wasm32 builds. */
enum { LUA_STORAGE_LIMIT = 65536, LUA_LOAD = -1, LUA_STORE = -2, LUA_OPCODE = -3 };
enum {
    LUA_POSITION = -4, LUA_PLAYER_NAME = -5, LUA_MESSAGE = -6, LUA_ASK = -7,
    LUA_MON_REF = -8, LUA_MON_GET = -9, LUA_MON_SET = -10, LUA_MON_RELEASE = -11,
    LUA_TAKE_ITEM = -12, LUA_TO_BOX = -13, LUA_RECALC = -14, LUA_WITHDRAW = -15,
    LUA_PATROL = -16, LUA_PATROL_STOP = -17,
    LUA_TEXT_CAP = 513
};
typedef struct {
    BwMonRef ref;
    u32 personality;
} BwLuaMon;
typedef struct {
    s64 args[4], result;
    BwLuaMon mon;
    s16 position[3];
} BwLuaRequest;

int bw_lua_service(u32 slot, int id, BwLuaRequest *request, char *bytes);
/* A NULL payload queries the number of interested mods. */
int bw_lua_event(u32 kind, BwEvent *event);
int bw_lua_script(u32 vm, BwScriptCommand *cmd);
