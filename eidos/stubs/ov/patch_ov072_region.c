/*
 * patches: src/game/ov072/townmap.c TOWNMAP_MapInit
 * keeps declarations
 *
 * symbols:
 *   TOWNMAP_GRH_GetHandle 0x021BB778 thumb ov072
 *   TOWNMAP_GRH_GetResourceIds 0x021BB790 thumb ov072
 *   TOWNMAP_TownInit 0x021BA86C thumb ov072
 *   TOWNMAP_MapFindTownById 0x021BA7F8 thumb ov072
 *   TOWNMAP_MapClearHighlight 0x021BA7D4 thumb ov072
 *   TOWNMAP_MarkerInit 0x021BAE9C thumb ov072
 *   GFL_HEAP_Alloc 0x02030734 arm
 *   BG_SYS_LoadTileData 0x02040B1C thumb
 *   BG_SYS_PushTileSource 0x020409E0 thumb
 *   GX_BeginLoadBGExtPltt 0x0207F308 arm
 *   GX_LoadBGExtPltt 0x0207F394 arm
 *   GX_EndLoadBGExtPltt 0x0207F428 arm
 */
#include "ov072/townmap_grh_types.h"
#include "region_limits.h"
struct Unit;
struct GameData;
extern struct Unit *TOWNMAP_GRH_GetHandle(TownMapGfx *, int);
extern void TOWNMAP_GRH_GetResourceIds(TownMapGfx *, int *, int *, int *);
extern void TOWNMAP_TownInit(TownMapTown *, TownMapInfoRow *, int, struct Unit *, int, int, int, void *, u16, int);
extern TownMapTown *TOWNMAP_MapFindTownById(TownMapMap *, u32, int);
extern void TOWNMAP_MapClearHighlight(TownMapMap *);
extern void TOWNMAP_MarkerInit(TownMapMarker *, TownMapTown *, struct Unit *, int, int, int, u16);
extern void *GFL_HEAP_Alloc(u32, u32, int, const char *, u16);
extern void BG_SYS_LoadTileData(int, const void *, u32, u32);
extern void BG_SYS_PushTileSource(u32, const void *, u32, u32);
extern void GX_BeginLoadBGExtPltt(void);
extern void GX_LoadBGExtPltt(const void *, u32, u32);
extern void GX_EndLoadBGExtPltt(void);
#include <string.h>

extern int bw_region_native_visit(int zone);
extern int bw_region_rows(int zone, u16 rows[][27]);
extern const u8 *bw_region_pixels(void);

/* Convert the mod's painting into the very same affine tile layers that
 * the overlay scrolls and zooms. Tile zero is transparent on both layers.
 * Group nearby tiles into the 16 extended palettes. */
static void region_ground(const u8 *src)
{
    static u16 palettes[16][256], screen[1024], empty[1024];
    static u8 tiles[673][64];
    int used[16] = {0};
    for (int tile = 0; tile < 672; ++tile) {
        int bank = tile / 42;
        u16 *pal = palettes[bank];
        screen[tile] = (bank << 12) | (tile + 1);
        for (int dot = 0; dot < 64; ++dot) {
            int x = (tile % 32)*8 + dot%8, y = (tile/32)*8 + dot/8;
            const u8 *p = src + (y*256+x)*4;
            int r = p[0]>>3, g = p[1]>>3, b = p[2]>>3;
            int best = 4000, index = 0;
            for (int j = 1; j <= used[bank]; ++j) {
                int dr = r-(pal[j]&31), dg = g-((pal[j]>>5)&31), db = b-(pal[j]>>10);
                int d = dr*dr+dg*dg+db*db;
                if (d < best) { best = d; index = j; }
                if (!d) break;
            }
            if (best > 1 && used[bank] < 255) {
                index = ++used[bank];
                pal[index] = r | (g<<5) | (b<<10);
            }
            tiles[tile+1][dot] = index;
        }
    }
    GX_BeginLoadBGExtPltt();
    GX_LoadBGExtPltt(palettes, 0x6000, sizeof palettes);
    GX_EndLoadBGExtPltt();
    BG_SYS_LoadTileData(3, tiles, sizeof tiles, 0);
    BG_SYS_PushTileSource(3, screen, sizeof screen, 0);
    BG_SYS_LoadTileData(2, tiles, 64, 0);
    BG_SYS_PushTileSource(2, empty, sizeof empty, 0);
}

void TOWNMAP_MapInit(TownMapMap *map, u16 townId, u16 sub, TownMapInfoRow *info,
                     TownMapGfx *gfx, struct GameData *data, u16 heap, int pick)
{
    int a, b, c;
    struct Unit *unit = TOWNMAP_GRH_GetHandle(gfx, 0);
    /* The original archive is owned by the overlay and has only 61 rows.
     * The additional rows live as long as this instance of the overlay. */
    static TownMapInfoRow places[BW_REGION_POINTS];
    int regional = pick ? 0 : bw_region_rows(townId, (u16 (*)[27])places);
    const u8 *pixels = regional ? bw_region_pixels() : NULL;
    if (regional) info = places;
    memset(map, 0, sizeof *map);
    map->pad04 = regional != 0;
    map->gameData = data;
    map->townCount = regional ? regional : 61;
    map->towns = GFL_HEAP_Alloc(heap, map->townCount * sizeof(*map->towns), 0, "townmap", 0);
    if (regional) region_ground(pixels);
    TOWNMAP_GRH_GetResourceIds(gfx, &a, &b, &c);
    for (u32 i = 0; i < map->townCount; ++i) {
        TownMapTown *town = &map->towns[i];
        TOWNMAP_TownInit(town, info, i, unit, a, b, c, data, heap, pick);
        if (!regional && !pick) {
            int visited = bw_region_native_visit(info[i].value[0]);
            if (visited >= 0) {
                town->visited = visited;
                town->selectable = visited && info[i].value[12] && info[i].value[0] != townId;
            }
        }
        if (regional) {
            town->selectable = info[i].value[12];
            town->visited = town->selectable || info[i].value[0] == townId;
        }
    }
    TownMapTown *start = TOWNMAP_MapFindTownById(map, townId, sub);
    TOWNMAP_MarkerInit(&map->marker, start, unit, a, b, c, heap);
    TOWNMAP_MapClearHighlight(map);
}
