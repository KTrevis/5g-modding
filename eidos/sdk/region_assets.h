#pragma once

#include "types.h"
#include "region_limits.h"

/* A leader pack has all 64x64 4-bpp textures followed by all RGB555 palettes. */
enum {
    BW_LEADER_TEXTURE = 64 * 64 / 2,
    BW_LEADER_PALETTE = 16 * 2,
    BW_LEADER_IMAGES = BW_REGION_BADGES * BW_LEADER_TEXTURE,
    BW_LEADER_BYTES = BW_LEADER_IMAGES + BW_REGION_BADGES * BW_LEADER_PALETTE
};

/* Borrow the packed portraits in an overlay 111 model, or NULL for a different layout. */
const u8 *bw_region_model_faces(const u8 *model, u32 length);
int bw_region_load_faces(const char *key, u8 *dest);

/* Acquire a transient, region-specific archive if one is needed. A zero
 * result leaves the caller on its normal VFS path. */
int bw_region_archive_acquire(const char *rel, const u8 **data, u32 *size, u32 *handle);
