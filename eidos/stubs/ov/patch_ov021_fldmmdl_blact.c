/*
 * patches: src/game/ov021/fldmmdl_blact.c FLDMMDL_BLACT_AddVramSlot FLDMMDL_BLACT_DeleteVramSlot FLDMMDL_BLACT_CreateResTable FLDMMDL_BLACT_AddRes
 * keeps declarations
 *
 * The sheets of the field's people (docs/field-vram.md).
 *
 * FLDMMDL_BLACT_AddVramSlot puts a sheet in VRAM and gives it an image
 * slot.  Here the memory behind the DS's banks is asked first
 * (sdk/field_vram.c), then the game's own manager, as in the game.
 * FLDMMDL_BLACT_DeleteVramSlot gives the sheet back to the one it is from,
 * and FLDMMDL_BLACT_CreateResTable starts a field with none held.  It also
 * makes the table of sheets 64 lines long for the game's 32: a field has 64
 * people and 64 image slots, and a sheet past the last line is never drawn.
 *
 * FLDMMDL_BLACT_AddRes lists the sheet for the people who wait for it.  With
 * no VRAM left the game lists it all the same, with slot 0xFFFF: the first
 * person drawn from it reads past the slots, and the field's end frees
 * whatever keys lie there, which breaks the VRAM manager's lists.  Here a
 * sheet that has no slot, or no line in the table, is dropped.  Its people
 * keep waiting, which the game knows how to do: they are not drawn, and
 * their end cancels the wait.
 */

typedef unsigned char u8;
typedef unsigned short u16;
typedef unsigned int u32;

struct BbActSys;
struct MmdlSys;
struct G3dResource;

/* BbImage (src/game/arm9/billboard_types.h) */
typedef struct BlactImage {
    struct G3dResource *handle;
    u8 size[8];
    u32 vramAddr;
    u32 plttAddr;
    u32 texFmt;                         /* 5: free */
    u32 sizeS;
    u32 sizeT;
    u32 texKey;
    u32 plttKey;
} BlactImage;

/* BbBoard, up to its images (src/game/arm9/billboard_types.h) */
typedef struct BbBoard {
    u16 heapId;
    u16 pad02;
    BlactImage *images;
} BbBoard;

/* fldmmdl_blact_types.h */
typedef struct BlactResIndex {
    u16 code;                           /* 0xFFFF: free */
    u16 slotIndex;
    u16 flags;
    u16 pad06;
} BlactResIndex;

typedef struct BlactResTable {
    int count;
    BlactResIndex *entries;
} BlactResTable;

typedef struct BlactSys {
    u8 entryHookFlag;
    u8 pad01;
    u16 resMax;
    struct BbActSys *bbdActSys;
    u16 slotBase;
    u8 pad0A[6];
    struct MmdlSys *mmdlSys;
    BlactResTable resTable;
} BlactSys;

#define RESBIT_TRANS 0x2                /* FLDMMDL_BLACT_RESBIT_TRANS */
#define SLOT_VRAM    (-1)               /* FLDMMDL_BLACT_SLOT_VRAM */

/* the head of a texture block (NNSG3dResTex): only its data offsets are read here */
extern void *G3D_SYSTEM_GetResourceTex(struct G3dResource *res);
extern void *G3D_SYSTEM_GetTexDataAddr(struct G3dResource *res);
extern void *G3D_SYSTEM_GetPlttDataAddr(struct G3dResource *res);
extern u32 NNS_G3dTexGetRequiredSize(void *tex);
extern u32 NNS_G3dTex4x4GetRequiredSize(void *tex);
extern u32 NNS_G3dPlttGetRequiredSize(void *tex);
extern int G3D_SYSTEM_TransVramTexture(struct G3dResource *res);
extern void G3D_SYSTEM_DeleteResource(struct G3dResource *res);
extern u32 G3D_SYSTEM_GetTexVramKey(struct G3dResource *res);
extern u32 G3D_SYSTEM_GetPlttVramKey(struct G3dResource *res);
extern struct BbBoard *BILLBOARD_ACT_GetBoard(struct BbActSys *sys);
extern u32 BILLBOARD_ACT_AddSlot(struct BbActSys *sys, u32 boardId, struct G3dResource *payload);
extern int BILLBOARD_ACT_DeleteSlot(struct BbActSys *sys, u32 slot);
extern u16 BILLBOARD_ACT_GetSlotBoardId(struct BbActSys *sys, int slotIndex);
extern int BILLBOARD_AddImageFromVramKeys(struct BbBoard *board, int texVramKey, int plttVramKey, int formatIndex,
                                          u32 sizeCode, u8 columns, u8 rows);
extern void BILLBOARD_ReleaseImageVram(struct BbBoard *board, int index);
extern u32 FLDMMDL_SysGetHeapId(const struct MmdlSys *sys);
extern void FLDMMDL_BLACT_InitResTable(BlactResTable *table, u32 count, u32 heapId);
extern u16 FLDMMDL_BLACT_AddResSlot(BlactSys *cont, int code, int mdlSize, int texSize, void *resHandle, int kind);
extern void FLDMMDL_BLACT_AddResIndex(BlactResTable *table, u16 code, u16 slotIndex, u16 flags);
extern u16 sBlactCellSize[][2];
extern u16 sBlactTexFmt[];

/* The image slots of the people's billboards (fieldmap.c, BILLBOARD_ACT_Create). */
#define SHEETS_MAX 64u

extern const u8 *bw_ow_wide_sheet(u32 code);
extern int eidos_field_vram_follower(u32 code, const u8 *atlas, u32 *tex, u32 *pal);

/* sdk/field_vram.c */
extern void eidos_field_vram_reset(void);
extern int eidos_field_vram_put(const void *tex, u32 texBytes, const void *pal, u32 palBytes, u32 *texKey, u32 *palKey);
extern int eidos_field_vram_free(u32 texKey, u32 palKey);
extern void eidos_field_vram_full(u32 code);

int FLDMMDL_BLACT_AddVramSlot(struct BbActSys *sys, void *res, u32 mdlSize, u32 texSize)
{
    void *tex = G3D_SYSTEM_GetResourceTex(res);
    u16 *cellSize = sBlactCellSize[mdlSize];
    u32 texKey, plttKey, image;

    if (tex == 0 || NNS_G3dTex4x4GetRequiredSize(tex) != 0
        || !eidos_field_vram_put(G3D_SYSTEM_GetTexDataAddr(res), NNS_G3dTexGetRequiredSize(tex),
                                 G3D_SYSTEM_GetPlttDataAddr(res), NNS_G3dPlttGetRequiredSize(tex),
                                 &texKey, &plttKey)) {
        if (G3D_SYSTEM_TransVramTexture(res) != 1) {
            return -1;
        }
        texKey = G3D_SYSTEM_GetTexVramKey(res);
        plttKey = G3D_SYSTEM_GetPlttVramKey(res);
    }
    image = BILLBOARD_AddImageFromVramKeys(BILLBOARD_ACT_GetBoard(sys), texKey, plttKey, 0, sBlactTexFmt[texSize],
                                           (u8)cellSize[0], (u8)cellSize[1]);
    G3D_SYSTEM_DeleteResource(res);
    return BILLBOARD_ACT_AddSlot(sys, image, 0);
}

void FLDMMDL_BLACT_DeleteVramSlot(struct BbActSys *sys, u32 slotIndex)
{
    u32 imageId = BILLBOARD_ACT_GetSlotBoardId(sys, slotIndex);
    struct BbBoard *board = BILLBOARD_ACT_GetBoard(sys);
    BlactImage *image = &board->images[imageId];

    BILLBOARD_ACT_DeleteSlot(sys, slotIndex);
    if (eidos_field_vram_free(image->texKey, image->plttKey)) {
        image->handle = 0;
        image->texFmt = 5;
        return;
    }
    BILLBOARD_ReleaseImageVram(board, imageId);
}

void FLDMMDL_BLACT_CreateResTable(BlactSys *cont, u32 count)
{
    eidos_field_vram_reset();
    if (count < SHEETS_MAX) {
        count = SHEETS_MAX;
        cont->resMax = SHEETS_MAX;
    }
    FLDMMDL_BLACT_InitResTable(&cont->resTable, count, FLDMMDL_SysGetHeapId(cont->mmdlSys));
}

void FLDMMDL_BLACT_AddRes(BlactSys *cont, void *resHandle, u16 code, u32 mdlSize, u8 texSize, u32 flags)
{
    int kind = flags & RESBIT_TRANS ? 2 : SLOT_VRAM;
    u16 slotIndex = 0xFFFF;
    int i;

    for (i = 0; i < cont->resTable.count; i++) {
        if (cont->resTable.entries[i].code == 0xFFFF) {
            const u8 *atlas = bw_ow_wide_sheet(code);
            if (atlas && kind == SLOT_VRAM) {
                u32 tex, pal;
                if (eidos_field_vram_follower(code, atlas, &tex, &pal)) {
                    struct BbActSys *sys = cont->bbdActSys;
                    int image = BILLBOARD_AddImageFromVramKeys(BILLBOARD_ACT_GetBoard(sys),
                                                               tex, pal, 0, 0x44, 96, 80);
                    slotIndex = BILLBOARD_ACT_AddSlot(sys, image, 0);
                    if (slotIndex != 0xFFFF) G3D_SYSTEM_DeleteResource(resHandle);
                }
            } else {
                slotIndex = FLDMMDL_BLACT_AddResSlot(cont, code, mdlSize, texSize, resHandle, kind);
            }
            break;
        }
    }
    if (slotIndex == 0xFFFF) {
        G3D_SYSTEM_DeleteResource(resHandle);
        eidos_field_vram_full(code);
        return;
    }
    FLDMMDL_BLACT_AddResIndex(&cont->resTable, code, slotIndex, (u16)flags);
}
