#pragma once
#include "types.h"
#include "map_regions.h"
#include "lua/game.h"

/* Runtime-owned storage. A service may retain data in its own slot only.
 * No host callbacks, VM, manifest or loader internals cross this boundary. */
typedef struct {
    int roamer_count;
    BwMapRoamer roamers[BW_MAP_ROAMERS];
    int region_count;
    BwMapRegion *regions;
    int fly_zone_plus_one, fly_slot_plus_one;
    u8 seasonless[0x10000 / 8]; /* zones whose region has no season cycle */
} BwRegionService;

typedef struct {
    int light_zone_plus_one, light[5];
    u8 light_ramp[257];
    int flow_zone_plus_one, flow[8];
    size_t flow_bytes;
    u8 *flow_rgba;
    int move_reminder; /* REMEMBER in the field menu's party list */
} BwFieldService;

typedef struct {
    char *pause_view;
    u32 choice_ticket;
    int choice_result;
} BwPresentationService;

BwRegionService *bw_mod_regions_at(u32 slot);
/* The zone belongs to a region with the season cycle off. */
int bw_region_seasonless(int zone);
BwFieldService *bw_mod_field_at(u32 slot);
BwPresentationService *bw_mod_presentation_at(u32 slot);
int bw_lua_field_zone(void);
int bw_service_regions(BwRegionService *m, int id, BwLuaRequest *r, char *bytes);
int bw_service_battle(u32 slot, const char *root, int id, BwLuaRequest *r, char *bytes);
int bw_service_presentation(BwPresentationService *m, const char *ns, int id, BwLuaRequest *r, char *bytes);
int bw_service_wild(u32 slot, int id, BwLuaRequest *r, char *bytes);
void bw_wild_service_unload(u32 owner);
int bw_service_field(BwFieldService *m, const char *root, int id, BwLuaRequest *r, char *bytes);
