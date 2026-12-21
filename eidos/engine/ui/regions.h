#pragma once
#include "map_regions.h"

const BwMapRegion *ui_region_registry(int *count);
int ui_region_available(void);
int ui_region_home(const BwMapRegion *maps, int count, int zone);
const UiImage *ui_region_load(const BwMapRegion *region);
const char *ui_region_here(int zone, int *x, int *y);
const char *ui_region_near(int *x, int *y);
