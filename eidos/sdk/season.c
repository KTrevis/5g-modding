/*
 * sdk/season.c -- a season a mod keeps whatever the clock says.
 *
 * The game derives the season from the month at a new game and at each
 * outdoor map change, and reads the last one from the save on Continue. The
 * two functions below replace those reads: with Mod.Game.FixSeason active,
 * every use (ground, sign, weather, encounters, battles) sees one season, so
 * no change is ever announced. With no mod asking they are the originals.
 *
 *   PLAYER_LOCATION_GetSeason               0x02008954  thumb
 *   COMM_PLAYER_SUPPORT_GetSeasonFromClock  0x0202E888  thumb
 */
#include "mod_domains.h"
#include "bw_limits.h"
#include "mod_loader.h"

typedef struct {
    u32 year, month, day, week;
} SeasonDate;

struct PlayerLocationData;
extern void GF_STANDARD_GetCachedDate(SeasonDate *date);

/* -1 follows the clock. */
static int fixed_season(void)
{
    for (u32 i = 0; i < BW_MOD_LOADER_MAX; ++i) {
        BwRegionService *m = bw_mod_regions_at(i);
        if (m && m->season_plus_one) return m->season_plus_one - 1;
    }
    return -1;
}

void PLAYER_LOCATION_GetSeason(const struct PlayerLocationData *location, u8 *out)
{
    int fixed = fixed_season();
    *out = fixed >= 0 ? (u8)fixed : ((const u8 *)location)[0x73]; /* save block 0x1C */
}

u8 COMM_PLAYER_SUPPORT_GetSeasonFromClock(void)
{
    SeasonDate date;
    int fixed = fixed_season();
    if (fixed >= 0) return (u8)fixed;
    GF_STANDARD_GetCachedDate(&date);
    return (u8)((date.month - 1) & 3);
}
