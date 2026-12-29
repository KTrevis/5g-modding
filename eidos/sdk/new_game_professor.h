/*
 * sdk/new_game_professor.h -- a mod's own professor in the new game's intro.
 *
 * The file `new-game-professor.txt` of a mod names the trainer classes, the
 * Pokemon, the music, the text lines and the backdrop of the scenes
 * (docs/game-tables.md, "new-game-professor.txt").  The scenes are the game's
 * (overlay 204).  They run from copies of its command rows, so its tables,
 * lines and pictures stay as they are.  Without the file, or when it is not
 * valid, every function here leaves the game's own intro alone.
 */
#ifndef BW_PORT_NEW_GAME_PROFESSOR_H
#define BW_PORT_NEW_GAME_PROFESSOR_H

#include "types.h"

/* The backdrop file: for each display a palette, `tiles` tiles of 16 colours
 * and a map of 32 x 32 (updates/generators/intro.c). */
enum {
    BW_PROFESSOR_TILES = 8,         /* upper display */
    BW_PROFESSOR_SUB_TILES = 160,   /* lower display */
    BW_PROFESSOR_MAP = 32 * 32,
    BW_PROFESSOR_LAYER = 32 + 32 * BW_PROFESSOR_TILES + 2 * BW_PROFESSOR_MAP,
    BW_PROFESSOR_BACKDROP = BW_PROFESSOR_LAYER + 32 + 32 * BW_PROFESSOR_SUB_TILES + 2 * BW_PROFESSOR_MAP
};

/* The picture slots of the two friends and of the player: 0 and 1 are the professor's and the
 * Pokemon's. */
enum { BW_PROFESSOR_FRIEND_SLOT = 2, BW_PROFESSOR_RIVAL_SLOT = 3, BW_PROFESSOR_PLAYER_SLOT = 4 };

/* One row of the intro's scenes (ov204/intro_types.h, IntroCommand). */
typedef struct BwIntroRow {
    u32 tag;
    u32 data[4];
    u32 tail;
} BwIntroRow;

/* Read the file. The new game's intro calls it once, when it starts. */
void bw_professor_begin(void);

/* The intro is over: forget the file. */
void bw_professor_end(void);

/* Trainer classes of the professor and of the two friends on the band (left,
 * then right), the professor's size in percent and the Pokemon. 0 without a
 * mod's professor. */
u32 bw_professor_class(void);
u32 bw_professor_friend(void);
u32 bw_professor_rival(void);
u32 bw_professor_scale(void);
u32 bw_professor_pokemon(void);

/* BW_PROFESSOR_BACKDROP bytes, or NULL for the game's backdrop. */
const u8 *bw_professor_backdrop(void);

/* The rows of scenario `n` (0 to 10): `game` itself, or the mod's copy. */
const BwIntroRow *bw_professor_rows(u32 n, const BwIntroRow *game);

#endif
