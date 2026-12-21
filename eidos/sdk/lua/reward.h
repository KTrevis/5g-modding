#pragma once
#include "types.h"

/* Identical layout in the Lua host and wasm32. Only the used pixels cross
 * the bridge. The game keeps its own copy until the field event ends. */
enum { REWARD_ITEM, REWARD_POKEDEX, REWARD_POKEMON, REWARD_RGBA, REWARD_BADGE };
enum { REWARD_SIDE = 96 };
typedef struct {
    u16 id, jingle;
    u8 kind, width, height;
    char title[64], subtitle[64];
    u8 pixels[REWARD_SIDE * REWARD_SIDE * 4];
} BwReward;
