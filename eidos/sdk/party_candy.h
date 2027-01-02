/* Included after the party overlay's declarations in the port copy of pokelist.c.
 * inputStage holds the quantity while choosing. The levels left stay in the SDK:
 * the move replacement screen reopens the party with a new PokelistArg. */
#ifndef EIDOS_PARTY_CANDY_H
#define EIDOS_PARTY_CANDY_H

#include "quantity_step.h"

extern int bw_party_candy_left;
extern int eidos_ui_enabled(void) __attribute__((weak));

static int candy_choose(PokelistWork *work)
{
    if (work->phase == 23) return 0;
    bw_party_candy_left = 0;
    if (!bw_item_reusable(work->arg->itemId) ||
        PLIST_MENU_GetItemUseKind(work->arg->itemId) != 2)
        return 0;
    if (!eidos_ui_enabled || !eidos_ui_enabled())
        return 0;

    work->phase = 22;
    work->inputStage = 1;
    return 1;
}

static void candy_input(PokelistWork *work)
{
    int keys = KEY_GetTrg();
    int repeat = KEY_GetRepeat();
    int limit = 100 - (int)POKE_TOOL_GetPartyValue(work->selectedMon, 0x9e, 0);
    int count = work->inputStage;

    if ((keys & 2) || !eidos_ui_enabled || !eidos_ui_enabled() || limit < 1) {
        work->phase = 2;
        POKELIST_SetupModeScreen(work);
        return;
    }
    if (keys & 1) {
        bw_party_candy_left = count;
        work->phase = 23;
        return;
    }
    work->inputStage = bw_quantity_step(count, 1, limit, repeat);
}

static void candy_apply(PokelistWork *work)
{
    work->arg->mode = 5;
    if (--bw_party_candy_left == 0) {
        POKELIST_ApplySelection(work);
        return;
    }

    /* Only the last level needs the stat windows. Enter the normal move
     * and evolution checks after each intermediate level. */
    PLIST_DEMO_UseItemOnMon(work->selectedMon, work->arg->itemId, 0,
                            work->arg->itemUseParam, work->heapId);
    PLIST_PLATE_SetMon(work, work->plates[work->selectedSlot], work->selectedMon, 0);
    work->arg->levelUpCursor = 0;
    work->phase = 13;
    work->inputStage = 6;
}
#endif
