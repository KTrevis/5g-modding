#pragma once
#include "types.h"
#include "map_regions.h"
#include "region_assets.h"

/* One bit a marker of the region's map index (bw_region_labels), set where the
 * species can be met in the wild. NULL without an index. Read once a region. */
const u8 *bw_region_wild(const BwMapRegion *region, u32 species);

/* How the AREA page lights a marker: its small disc, a town's large one, or
 * the road of a route through points. */
enum { BW_AREA_SPOT, BW_AREA_TOWN, BW_AREA_ROAD, BW_AREA_POINTS = 8 };
typedef struct { u8 kind, points, at[BW_AREA_POINTS][2]; } BwAreaShape;
/* One a marker, from <region>_area.txt. Call bw_region_wild first. */
const BwAreaShape *bw_region_shapes(void);
/* The marker of a zone, or -1. Call bw_region_wild first: it reads the zones
 * that borrow another one's marker. */
int bw_region_marker(const BwMapLabel *labels, int count, u32 zone);
