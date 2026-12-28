#pragma once
/* The meshes of a region's eight badges, `<region>.badges` (packed by maps/badges.py). */
#include "types.h"
#include "region_limits.h"

typedef struct { s16 xyz[9]; u8 rgb[3], metal; } BwBadgeFace;
enum { BW_BADGE_FACES = 16384 };

/* Fill `faces` (BW_BADGE_FACES of them) and where each badge begins. */
int bw_badge_load(const char *key, BwBadgeFace *faces, u32 first[BW_REGION_BADGES + 1]);

/* Draw a badge on a clear n x n RGBA picture: `scale` pixels to 12000 mesh units, (cx, cy) in mesh units at the
 * middle. `depth` is n x n floats of working space. */
void bw_badge_raster(const BwBadgeFace *faces, u32 count, int n, float scale, float cx, float cy,
                     float angle, float tilt, u8 *out, float *depth);
