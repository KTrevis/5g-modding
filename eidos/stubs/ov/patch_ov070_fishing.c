/*
 * patches: src/game/ov070/itemmenu.c ITEMMENU_FindUseRange
 * keeps declarations
 *
 * symbols:
 *   gItemMenuUseRanges  0x021BB9C4  data  a4
 *
 * Black dispatches Use through eight item ID ranges. Look up the Super
 * Rod handler for mod rods, keeping the actual item ID in the Bag result.
 */
#include "types.h"
typedef struct ItemUseRange {
    u16 firstItemId;
    u16 itemCount;
    void (*useHandler)(void *);
} ItemUseRange;
extern const ItemUseRange gItemMenuUseRanges[8];
extern int bw_fishing_lookup(const char *, u16, u16);

int ITEMMENU_FindUseRange(u16 itemId)
{
    if (bw_fishing_lookup("fishing_rods", itemId, 0xffff) == 1)
        itemId = 447;
    for (int i = 0; i < 8; ++i) {
        const ItemUseRange *range = &gItemMenuUseRanges[i];
        if (itemId >= range->firstItemId && itemId < range->firstItemId + range->itemCount)
            return i;
    }
    return -1;
}
