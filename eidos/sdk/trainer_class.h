/* sdk/trainer_class.h -- trainer classes that mods add (docs/game-tables.md, trainer_classes.txt). */
#ifndef BW_TRAINER_CLASS_H
#define BW_TRAINER_CLASS_H

#include "types.h"

enum {
    BW_TRAINER_CLASSES = 105,       /* the game's own, 0 to 104 */
    BW_TRAINER_CLASS_LAST = 255,    /* the records hold a byte */
    BW_TRAINER_SPRITES = 95,        /* sprite sets of a/0/7/2, eight members each */
    BW_VS_MEMBERS = 44              /* members of a/1/8/0 */
};

/* One row of the game's name cut-in table (Fld3dCiNameRow, ov074). */
typedef struct BwNameRow { u32 sequence, picture, palette, name, layout; } BwNameRow;

/* A class of the game, or one a mod's table declares. */
int bw_trainer_class_valid(u32 trainer_class);

/* The class shown by the versus cut-in of the duel that starts, 0 when it ends. */
void bw_trainer_class_versus(u32 trainer_class);

/* The first of the two members of a/1/8/0 with that class's emblem, 0 when it has none. */
u32 bw_trainer_class_logo(void);

/* `row`, or the added class's own picture and name in its layout. */
const BwNameRow *bw_trainer_class_row(const BwNameRow *row);

#endif
