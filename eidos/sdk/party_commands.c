/*
 * sdk/party_commands.c -- the commands the port adds to the field menu's
 * party list (party_commands.h).
 */

#include <stddef.h>

#include "egg_menu.h"
#include "party_commands.h"

#define MOVE_FLY       19
#define SITE_PARTY     2
#define PARAM_SPECIES  0x05
#define PARAM_MOVE1    0x36
#define PARAM_EGG      0x4C
#define BANK_MOVES     203

extern u32 POKE_TOOL_GetPartyValue(void *pp, u32 paramId, __UINTPTR_TYPE__ arg) __attribute__((weak));
/* engine/ui/ui_lang.c, engine/ui/core/text.c: the words, in the game's language (UTF-8) */
extern const char *ui_tr(const char *en) __attribute__((weak));
extern const char *ui_game_text(int bank, int file, u32 index) __attribute__((weak));
/* sdk/mod_state.c, sdk/mod_event_v6.c, sdk/mod_field_service.c */
extern int bw_mod_state_party_slot(const void *mon) __attribute__((weak));
extern int bw_mod_state_can_relearn(const void *mon) __attribute__((weak));
extern int bw_mod_move_known_ask(int slot, int species, int move, int site, int known) __attribute__((weak));
extern int bw_lua_move_reminder(void) __attribute__((weak));

static int g_field;

void bw_party_commands_field(int open)
{
    g_field = open != 0;
}

int bw_party_commands_remember(const void *mon)
{
    return g_field && mon != NULL && bw_lua_move_reminder != NULL && bw_lua_move_reminder()
           && bw_mod_state_can_relearn != NULL && bw_mod_state_can_relearn(mon);
}

int bw_party_commands_fly(void *mon)
{
    u32 i;
    int slot;

    if (!g_field || mon == NULL || POKE_TOOL_GetPartyValue == NULL || bw_mod_state_party_slot == NULL
        || bw_mod_move_known_ask == NULL || POKE_TOOL_GetPartyValue(mon, PARAM_EGG, 0) != 0
        || (slot = bw_mod_state_party_slot(mon)) < 0) {
        return 0;
    }
    for (i = 0; i < 4; i++) {
        if (POKE_TOOL_GetPartyValue(mon, PARAM_MOVE1 + i, 0) == MOVE_FLY) {
            return 0;                   /* the game's own entry */
        }
    }
    return bw_mod_move_known_ask(slot, (int)POKE_TOOL_GetPartyValue(mon, PARAM_SPECIES, 0), MOVE_FLY, SITE_PARTY, 0);
}

int bw_party_commands_label(int id, u16 *units, int cap)
{
    const char *words = NULL;

    if (id == BW_PARTY_CMD_REMEMBER) {
        words = ui_tr != NULL ? ui_tr("REMEMBER") : "REMEMBER";
    } else if (id == BW_PARTY_CMD_FLY) {
        words = ui_game_text != NULL ? ui_game_text(2, BANK_MOVES, MOVE_FLY) : NULL;
        if (words == NULL || *words == '\0') {
            words = "Fly";
        }
    }
    return words != NULL ? bw_egg_menu_units(words, units, cap) : 0;
}
