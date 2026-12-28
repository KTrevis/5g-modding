#pragma once
/* The game's emblem cut-in with a trainer class's own emblem (sdk/logo_cutin.c). */
#include "types.h"

/* Redraw one of the two models of the emblem cut-in in place. `picture` is a
 * 128 x 128 image of 16 colours (RGCN, tiled), `palette` its RLCN. Returns 0
 * and leaves the model alone when something in it is not as expected. */
int bw_logo_cutin_model(u8 *model, u32 length, const u8 *picture, u32 picture_size, const u8 *palette,
                        u32 palette_size);

/* The archive as it opens while a class with an emblem starts a duel: a malloc'd image, or NULL. */
u8 *bw_logo_cutin_archive(const char *rel, u32 *size);
