/*
 * patches: src/game/ov091/pokelist.c POKELIST_GetFieldMoveMenuIndex
 * keeps declarations
 *
 * symbols:
 *   POKE_TOOL_GetPartyValue 0x02017E1C thumb
 *
 * Keep the field-command IDs in the order used by POKELIST. The list
 * builder and the selected command both ask for this mapping. Only a
 * learned field move can supply a menu label, so mods may suppress a
 * command here but cannot add a move to an empty slot.
 */
extern unsigned int POKE_TOOL_GetPartyValue(void *, unsigned int, __UINTPTR_TYPE__);
extern int bw_mod_state_party_slot(const void *);
extern int bw_mod_move_known_ask(int slot, int species, int move, int site, int known);

int POKELIST_GetFieldMoveMenuIndex(void *mon, int moveSlot)
{
    static const unsigned short moves[] = {
        15, 57, 127, 70, 19, 148, 100, 91, 230, 448, 291, 208, 135
    };
    unsigned int move = POKE_TOOL_GetPartyValue(mon, 0x36 + moveSlot, 0);
    for (unsigned int i = 0; i < sizeof moves / sizeof moves[0]; ++i) {
        if (moves[i] != move) continue;
        int slot = bw_mod_state_party_slot(mon);
        if (slot >= 0 && !POKE_TOOL_GetPartyValue(mon, 0x4c, 0) &&
            !bw_mod_move_known_ask(slot, POKE_TOOL_GetPartyValue(mon, 5, 0), move, 2, 1))
            return 0;
        return 11 + i;
    }
    return 0;
}
