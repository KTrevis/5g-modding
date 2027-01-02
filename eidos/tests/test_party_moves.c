/* The field menu combines learned moves, the campaign's Fly command and extra moves. */
#include "port_test.h"
#include "../stubs/ov/patch_ov091_plist_menu_egg.c"

extern void bw_party_commands_field(int open);
extern int bw_party_moves(void *mon, u16 *ids, int cap);

static u16 moves[4] = {15, 57, 0, 0};
static int fly_checks;

u32 POKE_TOOL_GetPartyValue(struct PokemonParam *mon, u32 param, PokeToolArg arg)
{
    (void)mon;
    (void)arg;
    if (param == 5) return 18;
    return param >= 0x36 && param < 0x3A ? moves[param - 0x36] : 0;
}

int bw_mod_state_party_slot(const void *mon) { return mon == moves ? 0 : -1; }
int bw_mod_state_can_relearn(const void *mon) { return mon == moves; }
int bw_lua_move_reminder(void) { return 1; }

/* The labels are opaque here. Inspect the IDs used for selection. */
void *gSpeciesNameBank;
struct Strbuf *MSGDATA_AllocString(void *bank, u32 index) { (void)bank; (void)index; return NULL; }
void *MSGDATA_CreateFromArchive(u32 resident, u32 arc, u16 file, u32 heap)
{
    (void)resident; (void)arc; (void)file; (void)heap;
    return NULL;
}
void MSGDATA_Delete(void *bank) { (void)bank; }
struct Strbuf *STRBUF_Create(u32 capacity, u32 heap) { (void)capacity; (void)heap; return NULL; }
void STRBUF_SetStringN(struct Strbuf *buf, const u16 *src, u32 count) { (void)buf; (void)src; (void)count; }
int PLIST_PLATE_GetLabelState(struct PlistPlate *plate) { (void)plate; return 0; }
struct Strbuf *PLIST_MENU_CreateCommandLabel(struct PokelistWork *work, PlistMenu *menu, int id)
{
    (void)work; (void)menu; (void)id;
    return NULL;
}
int bw_egg_menu_page(u16 *ids, u16 *species, int cap) { (void)ids; (void)species; (void)cap; return 0; }
int bw_egg_menu_offered(const void *mon) { (void)mon; return 0; }
int bw_egg_menu_label(int id, u16 *units, int cap) { (void)id; (void)units; (void)cap; return 0; }
int bw_egg_menu_units(const char *text, u16 *out, int cap)
{
    (void)text;
    (void)out;
    (void)cap;
    return 0;
}

int bw_mod_move_known_ask(int slot, int species, int move, int site, int known)
{
    if (slot != 0 || species != 18 || site != 2) return 0;
    if (move == 19) ++fly_checks;
    if (move == 57) return 0;
    return known || move == 19 || move == 70 || move == 148;
}

int main(void)
{
    /* Supply the selected mon and the mode at the two offsets the overlay reads. */
    union { void *align; unsigned char bytes[0x280 + sizeof(void *)]; } storage = {0};
    int args[0x34 / sizeof(int) + 1] = {0};
    struct PokelistWork *work = (struct PokelistWork *)storage.bytes;
    PlistMenu menu = {0};
    int items[] = {0, 1, 3, 4, CMD_CANCEL, ITEM_END};
    u16 ids[2] = {0};
    WORK_MON(work) = (struct PokemonParam *)moves;
    *(char **)(storage.bytes + 0x280) = (char *)args;
    bw_party_commands_field(1);
    PLIST_MENU_BuildCommandList(work, &menu, items);
    BW_CHECK_EQ("full menu", menu.count, MENU_MAX);
    BW_CHECK_EQ("learned Cut", menu.ids[1], 16);
    BW_CHECK_EQ("Surf requires a badge", POKELIST_GetFieldMoveMenuIndex(moves, 1), 0);
    BW_CHECK_EQ("untaught Fly", menu.ids[2], PARTY_FLY);
    BW_CHECK_EQ("Fly checked only once", fly_checks, 1);
    BW_CHECK_EQ("extra Strength", bw_party_moves_move(menu.ids[3]), 70);
    BW_CHECK_EQ("native commands retained", menu.ids[4], 3);
    BW_CHECK_EQ("Remember retained", menu.ids[6], PARTY_REMEMBER);
    BW_CHECK_EQ("Cancel retained", menu.ids[7], CMD_CANCEL);
    BW_CHECK_EQ("use first slot", bw_party_moves_chosen(menu.ids[3]), 16);
    BW_CHECK_EQ("dispatch selected Strength", POKELIST_GetFieldMoveMenuIndex(moves, 0), 14);
    PLIST_MENU_BuildCommandList(work, &menu, items);
    BW_CHECK_EQ("reopen after Strength", menu.ids[2], PARTY_FLY);
    BW_CHECK_EQ("ordinary choice", bw_party_moves_chosen(menu.ids[1]), 16);
    BW_CHECK_EQ("Cut restored", POKELIST_GetFieldMoveMenuIndex(moves, 0), 11);
    BW_CHECK_EQ("generic menu includes Fly", bw_party_moves(moves, ids, 2), 2);
    BW_CHECK_EQ("generic Fly", bw_party_moves_move(ids[1]), 19);
    moves[0] = 19;
    PLIST_MENU_BuildCommandList(work, &menu, items);
    BW_CHECK_EQ("no duplicate learned Fly", bw_party_moves_move(menu.ids[2]), 70);
    BW_CHECK_EQ("native Fly", POKELIST_GetFieldMoveMenuIndex(moves, 0), 15);
    BW_REPORT("party moves");
}
