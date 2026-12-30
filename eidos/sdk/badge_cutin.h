#pragma once
/* The game's own badge cut-in with a region's badges (sdk/badge_cutin.c). */
#include "types.h"
#include "badge_mesh.h"

/* The cut-in's badge (0 to 7) from its FLD3D_CI sequence, or -1. */
int bw_badge_of_sequence(int sequence);

/* Ready the case of `key` for badge `slot`, the badges of `owned` already in it. Returns the FLD3D_CI sequence to
 * play, or -1. Until bw_badge_cutin_end the archive of the cut-ins (a/1/1/5) opens with the new case. */
int bw_badge_cutin_begin(const char *key, int slot, u32 owned, int female);
void bw_badge_cutin_end(void);
int bw_badge_cutin_active(void);
/* The heap its models load in, of its own (sdk/mod_presentation_service.c makes it for the cut-in). */
enum { BW_BADGE_CUTIN_HEAP = 0xA0 };

/* The archive as it opens during the cut-in: a malloc'd image, or NULL. */
u8 *bw_badge_cutin_archive(const char *rel, u32 *size);

/* A texture of the new case for the 3D engine (engine/g3d/hw3d.c), by its address and palette as a polygon names
 * them. The field's texture memory can be full, so the case does not use it. Returns 0 when it is not the case's. */
int bw_badge_cutin_texture(u32 texture, u32 palette, u8 *texels, u32 size, u8 *colors, u32 color_size);

/* Rebuild one of the game's badge case models with other badges: a malloc'd model, or NULL when `model` is not one. */
u8 *bw_badge_case_model(const u8 *model, u32 length, const BwBadgeFace *faces, const u32 first[BW_REGION_BADGES + 1],
                        int slot, u32 owned, u32 *size);
