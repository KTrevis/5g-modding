/*
 * patches: src/game/ov204/intro_graphic.c INTRO_GRAPHIC_CmdLoadPalette
 * keeps declarations
 *
 * The backdrop of a mod's own professor (sdk/new_game_professor.h): after the
 * game's own pictures are loaded, the mod's palette, tiles and map take the
 * place of the gradient on both displays, in video memory only. Without such
 * a mod this is the game's own function.
 *
 * symbols:
 *   ARC_TOOL_CreateHandle 0x020490F4 arm
 *   ARC_TOOL_DeleteHandle 0x02049238 arm
 *   ARC_UTIL_UploadPaletteFromHandleWhole 0x02049B68 arm
 *   ARC_UTIL_UploadBgCharFromHandle 0x02049658 arm
 *   ARC_UTIL_UploadBgPaletteFromHandle 0x020498F4 arm
 *   ARC_UTIL_LoadPaletteDataFromHandle 0x02049EF4 arm
 *   BG_SYS_LoadTileData 0x02040B1C arm
 *   BG_SYS_LoadPltt 0x02040E78 arm
 *   BG_SYS_DrawTileSub 0x020411E8 arm
 *   BG_SYS_MarkTileDirty 0x02041B6C arm
 *   GFL_HEAP_Free 0x020307B0 arm
 *   MIi_CpuCopy16 0x02082A60 arm
 */
typedef unsigned char u8;
typedef unsigned short u16;
typedef unsigned int u32;

/* sdk/new_game_professor.h, spelled out (docs/hooks.md). */
extern const u8 *bw_professor_backdrop(void);
#define BACKDROP_TILES 8
#define BACKDROP_SUB_TILES 160

extern void *ARC_TOOL_CreateHandle(u32 archive, u16 heap);
extern void ARC_TOOL_DeleteHandle(void *arc);
extern void ARC_UTIL_UploadPaletteFromHandleWhole(void *arc, u32 member, int kind, u32 dest, int size, u16 heap);
extern u32 ARC_UTIL_UploadBgCharFromHandle(void *arc, u32 member, u32 bg, u32 tile, u32 size, u32 heap, u16 flags);
extern void ARC_UTIL_UploadBgPaletteFromHandle(void *arc, u32 member, u32 bg, u32 dest, u32 size, u32 heap, u16 flags);
extern void *ARC_UTIL_LoadPaletteDataFromHandle(void *arc, u32 member, u32 heap, void **out, u16 flags);
extern void BG_SYS_LoadTileData(int bg, const void *src, u32 size, u32 tile);
extern void BG_SYS_LoadPltt(u32 bg, void *src, u16 size, u16 offset);
extern void BG_SYS_DrawTileSub(u32 bg, u8 dx, u8 dy, u8 cw, u8 ch, const void *src, u8 sx, u8 sy, u8 sw, u8 sh);
extern void BG_SYS_MarkTileDirty(u32 bg);
extern void GFL_HEAP_Free(void *p);
extern void MIi_CpuCopy16(const void *src, void *dest, u32 size);

/* src/game/ov204/intro_types.h, IntroCmdWork: the fields this reads. */
typedef struct IntroWorkData {
    u16 heapId;
    u8 unread[0xA6];
    u8 data[4096];                  /* 0xA8 */
} IntroWorkData;

static const u8 *show(u32 bg, const u8 *layer, u32 tiles)
{
    const u8 *map = layer + 32 + 32 * tiles;

    BG_SYS_LoadPltt(bg, (void *)layer, 32, 0);
    BG_SYS_LoadTileData((int)bg, layer + 32, 32 * tiles, 0);
    BG_SYS_DrawTileSub(bg, 0, 0, 32, 32, map, 0, 0, 32, 32);
    BG_SYS_MarkTileDirty(bg);
    return map + 2 * 32 * 32;
}

int INTRO_GRAPHIC_CmdLoadPalette(char *p, void *unused, int *state)
{
    IntroWorkData *work = (IntroWorkData *)p;
    const u8 *backdrop = bw_professor_backdrop();
    u16 heap = work->heapId;
    void *arc, *out, *buf;

    (void)unused;
    arc = ARC_TOOL_CreateHandle(0xAA, heap);
    ARC_UTIL_UploadPaletteFromHandleWhole(arc, 1, 0, 0, 64, heap);
    ARC_UTIL_UploadPaletteFromHandleWhole(arc, 1, 4, 0, 32, heap);
    ARC_UTIL_UploadBgCharFromHandle(arc, 0, 6, 0, 0, 0, heap);
    ARC_UTIL_UploadBgPaletteFromHandle(arc, 2, 6, 0, 0, 0, heap);
    ARC_UTIL_UploadBgCharFromHandle(arc, 0, 3, 0, 0, 0, heap);
    ARC_UTIL_UploadBgPaletteFromHandle(arc, 3, 3, 0, 0, 0, heap);
    if (*state == 1) {
        ARC_UTIL_UploadBgCharFromHandle(arc, 12, 2, 0, 0, 0, heap);
        buf = ARC_UTIL_LoadPaletteDataFromHandle(arc, 14, 0, (void **)&out, heap);
        MIi_CpuCopy16((char *)out + 12, work->data, 4096);
        GFL_HEAP_Free(buf);
    }
    ARC_TOOL_DeleteHandle(arc);
    if (backdrop != 0) {
        backdrop = show(3, backdrop, BACKDROP_TILES);
        (void)show(6, backdrop, BACKDROP_SUB_TILES);
    }
    return 1;
}
