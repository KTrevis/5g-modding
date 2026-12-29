#pragma once
#include "map_regions.h"

const BwMapRegion *ui_region_registry(int *count);
const UiImage *ui_region_load(const BwMapRegion *region);
const char *ui_region_here(const BwMapRegion *region, int zone, int *x, int *y, int *small);
const char *ui_region_near(const BwMapRegion *region, int *x, int *y, int *small);
const BwMapRegion *ui_region_page(void);
/* The region of the Pokedex's active catalog, NULL for the cartridge's map. */
const BwMapRegion *ui_region_dex(int zone);
void ui_region_roamers(EidosUiCtx *c, const BwMapRegion *region, EidosUiRect area,
                       int zoom, int sx, int sy);
