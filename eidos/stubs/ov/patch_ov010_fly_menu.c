/*
 * patches: src/game/ov010/event_field_proclink.c EVENT_FIELD_PROCLINK_ReturnPokeList
 * keeps declarations
 *
 * Keep the original menu return states. When a mod has registered its
 * own Fly picker, close the party screen instead of opening the Unova map.
 * REMEMBER (sdk/party_commands.h) goes on to the move relearner, a screen of
 * the port's in the field menu (patch_ov010_event_shortcut_menu.c).
 */
#include "ov010/field_event_types.h"

extern int bw_lua_custom_fly(int slot) __attribute__((weak));

int EVENT_FIELD_PROCLINK_ReturnPokeList(ProcLinkWork *work, PokeListParam *listResult)
{
    work->context->partySlot = listResult->selectedSlot;
    work->resultSlot = listResult->selectedSlot;
    if (work->linkMode == 1) {
        if (listResult->selectedSlot == 8)
            return 1;
        return 0;
    }
    switch (listResult->command) {
    case 0:
        if (listResult->listMode == 6 || work->context->originKind == 2) {
            work->nextState = 2;
            return 4;
        }
        if (listResult->selectedSlot == 8)
            return 1;
        return 0;
    case 1:
        work->nextState = 6;
        return 4;
    case 3:
        work->nextState = 2;
        return 4;
    case 10:
        work->nextState = 2;
        return 4;
    case 4:
    case 5:
        work->nextState = 6;
        work->resultValue = listResult->argValue;
        work->resultParam = listResult->resultParam;
        return 4;
    case 6:
    case 7:
        work->nextState = 9;
        return 4;
    case 8:
    case 9:
        work->nextState = 10;
        work->resultValue = listResult->argValue;
        return 4;
    case 11:
    case 12:
    case 13:
    case 14:
    case 16:
    case 17:
    case 18:
    case 19:
    case 20:
    case 21:
        work->context->command = listResult->command - 11;
        return 2;
    case 0x70:                          /* BW_PARTY_CMD_REMEMBER */
        work->nextState = 0x40;         /* PROC_RELEARN */
        return 4;
    case 15:
        if (bw_lua_custom_fly && bw_lua_custom_fly(listResult->selectedSlot)) return 1;
        work->nextState = 7;
        return 4;
    }
    return 1;
}
