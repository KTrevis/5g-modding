#pragma once
#include "game.h"

int bw_lua_actor(u32 owner, BwLuaRequest *request);
void bw_lua_props_forget(void);
void bw_lua_actors_clear(u32 owner);
