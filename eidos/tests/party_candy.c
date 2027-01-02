/* Exercise the overlay's quantity and level transitions without a running game. */
#include <assert.h>
#include "../ov091/pokelist_types.h"

int bw_party_candy_left;
static int level, keys, single_screen = 1, final_uses;

static int bw_item_reusable(unsigned id) { return id == 677 || id == 678; }
static int PLIST_MENU_GetItemUseKind(int id) { return id == 678 ? 1 : 2; }
static int KEY_GetTrg(void) { return keys; }
static int KEY_GetRepeat(void) { return keys; }
static void POKELIST_ApplySelection(PokelistWork *work);
#define POKE_TOOL_GetPartyValue(...) level
#define PLIST_PLATE_SetMon(...) ((void)0)
#define POKELIST_SetupModeScreen(w) ((w)->inputStage = 0)
#define PLIST_DEMO_UseItemOnMon(...) (++level)
#include "party_candy.h"

int eidos_ui_enabled(void) { return single_screen; }

static void POKELIST_ApplySelection(PokelistWork *work)
{
    assert(!candy_choose(work));
    ++level;
    ++final_uses;
}

static void press(PokelistWork *work, int key)
{
    assert(work->phase == 22);
    keys = key;
    candy_input(work);
}

int main(void)
{
    PokelistArg arg = {.mode = 5, .itemId = 677};
    PokelistWork work = {.arg = &arg, .phase = 2};

    assert(bw_quantity_step(6, 5, 12, 0x20) == 5);
    assert(bw_quantity_step(6, 5, 12, 0x10) == 12);
    for (int start = 1; start < 100; ++start) {
        level = start;
        assert(candy_choose(&work));
        press(&work, 0x80);
        assert(work.inputStage == 1);
        press(&work, 0x10);
        assert(work.inputStage == (start > 89 ? 100 - start : 11));
        press(&work, 0x20);
        press(&work, 0x40);
        assert(work.inputStage == (start == 99 ? 1 : 2));
        press(&work, 2);
        assert(level == start && work.phase == 2);

        assert(candy_choose(&work));
        for (int i = 0; i < 10; ++i) press(&work, 0x10);
        assert(work.inputStage == 100 - start);
        press(&work, 1);
        assert(work.phase == 23);
        final_uses = 0;
        for (int i = start; i < 100; ++i) {
            arg.levelUpCursor = 7;
            candy_apply(&work);
            assert(level == i + 1 && arg.mode == 5);
            if (level < 100) {
                assert(work.phase == 13 && work.inputStage == 6 && arg.levelUpCursor == 0);
                /* The move screen reopens the party with a new argument. */
                arg = (PokelistArg){.mode = 8, .itemId = 677};
                work.phase = 23;
            }
        }
        assert(final_uses == 1 && bw_party_candy_left == 0);
        work.phase = 2;
    }
    arg.itemId = 50;
    assert(!candy_choose(&work));
    arg.itemId = 678;
    bw_party_candy_left = 3;
    assert(!candy_choose(&work) && bw_party_candy_left == 0);
    arg.itemId = 677;
    single_screen = 0;
    assert(!candy_choose(&work));
}
