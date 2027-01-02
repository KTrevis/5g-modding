/*
 * patches: src/game/ov091/pokelist.c POKELIST_GetFieldMoveMenuIndex
 * keeps declarations
 *
 * Both learned moves and extra commands use the same move-to-command
 * mapping and the regional move.known policy (sdk/party_moves.c).
 */
extern int bw_party_moves_index(void *mon, int moveSlot);

int POKELIST_GetFieldMoveMenuIndex(void *mon, int moveSlot)
{
    return bw_party_moves_index(mon, moveSlot);
}
