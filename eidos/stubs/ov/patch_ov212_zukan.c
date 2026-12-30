/*
 * patches: src/game/ov212/zukan.c ZUKAN_LoadListAndSelection ZUKAN_IsNationalMode
 *
 * symbols:
 *   ZUKAN_FixLastViewedSpecies 0x021C92EC thumb ov212
 *   GFL_HEAP_Free 0x020307B0 arm
 *   ZUKAN_SEARCH_ENGINE_LoadSpeciesIds 0x021C976C thumb ov212
 *   ZUKAN_SAVE_GetViewMode 0x0200CA70 thumb
 *   ZUKAN_SAVE_SetViewMode 0x0200CA5C thumb
 *   ZUKAN_SAVE_IsNationalDexEnabled 0x0200CA38 thumb
 *   ZUKAN_SAVE_IsCaught 0x0200CED4 thumb
 *   ZUKAN_SAVE_IsSeen 0x0200D064 thumb
 *
 * A mod can grant the dex before any Unova encounter. StartProc209 skips
 * unseen Victini by subtracting one from the regional count. Returning
 * zero there gives the list 65535 rows. Handle this on every list load,
 * including old saves and switches back from the National view.
 */
#include "dex_data.h"
struct ZukanSave;
void ZUKAN_FixLastViewedSpecies(void *save, u16 *ids, u32 count);
u32 GFL_HEAP_Free(void *block);
u32 ZUKAN_SEARCH_ENGINE_LoadSpeciesIds(u32 mode, u16 heap, u16 **out);
u32 ZUKAN_SAVE_GetViewMode(struct ZukanSave *save);
void ZUKAN_SAVE_SetViewMode(struct ZukanSave *save, u32 mode);
u32 ZUKAN_SAVE_IsNationalDexEnabled(struct ZukanSave *save);
u32 ZUKAN_SAVE_IsCaught(struct ZukanSave *save, u16 species);
u32 ZUKAN_SAVE_IsSeen(struct ZukanSave *save, u16 species);

/* Only one wrapper is active. The original game assumes every
 * regional list starts with Victini, even with custom numbering. */
static int starts_with_victini;

u16 ZUKAN_LoadListAndSelection(struct ZukanSave *save, u16 **out, u16 heap)
{
    if (bw_dex_region_title()) {
        /* Old campaigns granted the National Dex. Keep the unlock bit,
         * but use regional numbering and filtering for this catalog. */
        ZUKAN_SAVE_SetViewMode(save, 0);
        u32 count = ZUKAN_SEARCH_ENGINE_LoadSpeciesIds(1, heap, out);
        starts_with_victini = count > 1 && (*out)[0] == 494;
        /* The wrapper only restores a known row on initial creation.
         * Select reloads the list without running that initialization. */
        ZUKAN_FixLastViewedSpecies(save, *out, count);
        return (u16)count;
    }
    u32 regional = ZUKAN_SAVE_GetViewMode(save) != 1;
    for (;;) {
        u32 count = ZUKAN_SEARCH_ENGINE_LoadSpeciesIds(regional, heap, out);
        starts_with_victini = count > 1 && (*out)[0] == 494;
        while (count) {
            u16 species = (*out)[count - 1];
            if (ZUKAN_SAVE_IsCaught(save, species) || ZUKAN_SAVE_IsSeen(save, species))
                return (u16)count;
            --count;
        }
        /* With no encounters, leave one unknown row after the Victini skip. */
        if (!regional || !ZUKAN_SAVE_IsNationalDexEnabled(save))
            return starts_with_victini ? 2 : 1;
        GFL_HEAP_Free(*out);
        ZUKAN_SAVE_SetViewMode(save, 1);
        regional = 0;
    }
}

/* StartProc209 uses this flag to decide whether to skip row zero.
 * Only Unova has an optional #000 (Victini). */
int ZUKAN_IsNationalMode(struct ZukanSave *save)
{
    return !starts_with_victini || ZUKAN_SAVE_GetViewMode(save) == 1 ||
           ZUKAN_SAVE_IsCaught(save, 494) || ZUKAN_SAVE_IsSeen(save, 494);
}
