/* Included after the party overlay's declarations in the port copy of pokelist.c.
 * inputStage holds the quantity while choosing. The spare byte at 0x4F in
 * PokelistArg survives the round trip through the move replacement screen. */
#ifndef EIDOS_PARTY_CANDY_H
#define EIDOS_PARTY_CANDY_H

extern int eidos_ui_enabled(void) __attribute__((weak));

static int candy_choose(PokelistWork *work)
{
    if (work->phase == 23 || !bw_item_reusable(work->arg->itemId) ||
        PLIST_MENU_GetItemUseKind(work->arg->itemId) != 2)
        return 0;

    work->arg->pad4F = 0;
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
        work->arg->pad4F = count;
        work->phase = 23;
        return;
    }
    if (repeat & 0x40) count++;
    else if (repeat & 0x80) count--;
    else if (repeat & 0x10) count += 10;
    else if (repeat & 0x20) count -= 10;
    work->inputStage = count < 1 ? 1 : count > limit ? limit : count;
}

static void candy_apply(PokelistWork *work)
{
    work->arg->mode = 5;
    if (--work->arg->pad4F == 0) {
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
