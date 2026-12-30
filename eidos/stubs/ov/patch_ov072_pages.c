/*
 * patches: src/game/ov072/townmap.c TOWNMAP_Update
 * keeps declarations
 *
 * symbols:
 *   BMP_WIN_Create 0x020450F0 arm
 *   BMP_WIN_Delete 0x020452E8 arm
 *   BMP_WIN_GetBmp 0x02045770 arm
 *   BMP_GetPixels 0x020437D4 arm
 *   BMP_WIN_TransferChars 0x02045334 arm
 *   BMP_WIN_MakeScreen 0x02045374 arm
 *   BG_SYS_MarkTileDirty 0x02041B6C arm
 *   TOWNMAP_GRH_GetBgId 0x021BB764 thumb ov072
 *   KEY_GetTrg 0x020362DC arm
 *   TOWNMAP_GRH_DrawSprites 0x021BB758 thumb ov072
 */
#include "ov072/townmap_grh_types.h"
extern void TOWNMAP_ProcRun(TownMapProc *proc);
extern void TOWNMAP_ProcSetStep(TownMapProc *proc, TownMapStepFunc step);
#include "ov072/townmap.h"
struct BmpWin;
struct Bmp;
extern struct BmpWin *BMP_WIN_Create(u32, u32, u32, u8, u8, u8, u8);
extern u32 BMP_WIN_Delete(struct BmpWin *);
extern struct Bmp *BMP_WIN_GetBmp(struct BmpWin *);
extern void *BMP_GetPixels(const struct Bmp *);
extern void BMP_WIN_TransferChars(struct BmpWin *);
extern void BMP_WIN_MakeScreen(struct BmpWin *);
extern void BG_SYS_MarkTileDirty(u32);
extern u8 TOWNMAP_GRH_GetBgId(TownMapGfx *, u32);
extern const char *bw_region_label(int);
extern void bw_region_hint_tiles(u8 *, const char *);
extern u32 KEY_GetTrg(void);
extern void TOWNMAP_GRH_DrawSprites(TownMapGfx *);
extern int bw_region_cycle(int zone, int direction, int fly);

int TOWNMAP_Update(int taskArg, int unusedA, int unusedB, TownMapWork *work)
{
    /* Reopen through the overlay's normal fade and allocation lifecycle.
     * Keep the original argument block: the player marker belongs only
     * on the origin page and a cancel must return to the original caller. */
    static int switching;
    static struct BmpWin *hint;
    TownMapArgs *args = work->args;
    if (!hint && args->mode != 2 && work->proc.call == TOWNMAP_StepBrowse) {
        const char *label = bw_region_label(args->mode == 0);
        if (label) {
            u8 bg = TOWNMAP_GRH_GetBgId(work->gfx, 1);
            hint = BMP_WIN_Create(bg, 11, 21, 10, 2, 14, 0);
            if (hint) {
                bw_region_hint_tiles(BMP_GetPixels(BMP_WIN_GetBmp(hint)), label);
                BMP_WIN_TransferChars(hint);
                BMP_WIN_MakeScreen(hint);
                BG_SYS_MarkTileDirty(bg);
            }
        }
    }
    if (args->mode != 2 && work->proc.call == TOWNMAP_StepBrowse) {
        u32 keys = KEY_GetTrg() & 0x300;
        if ((keys == 0x100 || keys == 0x200) &&
            bw_region_cycle(args->townId, keys == 0x100 ? 1 : -1, args->mode == 0)) {
            switching = 1;
            TOWNMAP_ProcSetStep(&work->proc, TOWNMAP_StepFadeOut);
        }
    }
    TOWNMAP_ProcRun(&work->proc);
    TOWNMAP_GRH_DrawSprites(work->gfx);
    if (!TOWNMAP_ProcIsFinished(&work->proc)) return 0;
    if (hint) {
        BMP_WIN_Delete(hint);
        hint = 0;
    }
    if (!switching) {
        bw_region_cycle(0, 0, 0);
        return 1;
    }
    switching = 0;
    void *task = (void *)(uptr)taskArg;
    TOWNMAP_Destroy(task, unusedA, unusedB, work);
    TOWNMAP_Create(task, 0, args);
    return 0;
}
