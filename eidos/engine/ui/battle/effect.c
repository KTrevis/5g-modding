/*
 * engine/ui/battle/effect.c -- a move's matchup against the foe, on the move
 * menu and the target choice (the Move matchups option).
 *
 * Only what the player can know is shown: a species registered as seen
 * before this battle began (sdk/mod_state.c keeps the Pokedex of that
 * moment), under Illusion the species it looks like, and never an ability.
 * A matchup this screen cannot tell for sure is left out: a status move, a
 * move whose type or damage the battle decides, an immunity something on the
 * field may lift.
 */

#include "battle.h"
#include "../../platform/settings.h"

extern u32 POKE_TOOL_GetPartyValue(struct PokemonParam *mon, u32 param, u32 arg) __attribute__((weak));
/* sdk/mod_state.c */
extern int bw_battle_species_known(u32 species) __attribute__((weak));
extern int bw_battle_type_class(u32 atk, u32 def1, u32 def2) __attribute__((weak));

/* The classes of the game's type affinity (ov093/btl_calc.c). */
enum { EFF_NONE, EFF_QUARTER, EFF_HALF, EFF_NEUTRAL, EFF_DOUBLE, EFF_FOUR };

#define PARAM_TYPE1  0xAE
#define PARAM_TYPE2  0xAF
#define TYPE_NORMAL   0
#define TYPE_FIGHTING 1
#define TYPE_GROUND   4
#define ABILITY_NORMALIZE 96
#define ABILITY_SCRAPPY   113
#define SICK_FORESIGHT    0x11
#define SICK_INGRAIN      0x15
#define SICK_SMACKED_DOWN 0x1F

static int in_list(int move, const u16 *list, int n)
{
    int i;

    for (i = 0; i < n; i++) {
        if (list[i] == move) {
            return 1;
        }
    }
    return 0;
}

/* BtlPokeParam.sickCont: the kind in the low three bits, 0 none. */
static int sick(const u8 *poke, int id)
{
    return (rd32(poke, 0x1C + (u32)id * 4u) & 7u) != 0;
}

/* The class (0 to 5) of `move`, of the game's type `type`, used by `user` on `foe`; -1 when there is none to show. */
int bt_move_effect(const u8 *user, int move, int type, int status, u8 *foe)
{
    /* Hidden Power, Weather Ball, Natural Gift, Judgment, Techno Blast: the type is the battle's */
    static const u16 k_type_varies[] = { 237, 311, 363, 449, 546 };
    /* a set amount of damage or a knockout: only an immunity counts */
    static const u16 k_fixed[] = { 12, 32, 49, 68, 69, 82, 90, 101, 117, 149, 162, 243, 283, 329, 368, 515 };
    MonView shown;
    u8 *looks;
    u32 t1, t2;
    int eff;

    if (eidos_settings_get(EIDOS_OPT_MOVE_MATCHUPS) == 0 || user == NULL || foe == NULL || move == 0 || status
        || rd16(foe, 0x10) == 0 || bw_battle_type_class == NULL || bw_battle_species_known == NULL
        || in_list(move, k_type_varies, (int)(sizeof k_type_varies / sizeof *k_type_varies))) {
        return -1;
    }
    bt_mon_view(foe, &shown);
    if (!bw_battle_species_known((u32)shown.species)) {
        return -1;
    }
    t1 = foe[0xF8];
    t2 = foe[0xF9];
    looks = rdp(foe, 0x04);
    if ((foe[0x1B] & 0x40u) != 0 && gptr_ok(looks) && POKE_TOOL_GetPartyValue != NULL) {
        t1 = POKE_TOOL_GetPartyValue((struct PokemonParam *)looks, PARAM_TYPE1, 0);
        t2 = POKE_TOOL_GetPartyValue((struct PokemonParam *)looks, PARAM_TYPE2, 0);
    }
    if (rd16(user, 0x13C) == ABILITY_NORMALIZE) {
        type = TYPE_NORMAL;
    }
    eff = bw_battle_type_class((u32)type, t1, t2);
    if (eff == EFF_NONE
        && ((type <= TYPE_FIGHTING && rd16(user, 0x13C) == ABILITY_SCRAPPY) || sick(foe, SICK_FORESIGHT)
            || (type == TYPE_GROUND && (sick(foe, SICK_INGRAIN) || sick(foe, SICK_SMACKED_DOWN))))) {
        return -1;
    }
    if (eff != EFF_NONE && in_list(move, k_fixed, (int)(sizeof k_fixed / sizeof *k_fixed))) {
        return -1;
    }
    return eff;
}

/* The move menu's one answer: the foe's (a rotation's is the front one), or in a double or triple battle the class
 * the move has on every foe standing; -1 when they differ (the target choice shows each) or one is not known. */
int bt_move_effect_all(const Bt *b, const u8 *user, int move, int type, int status)
{
    int vp, all = -1, last = b->rule == 1 ? 5 : b->rule == 2 ? 7 : 3;

    for (vp = 3; vp <= last; vp += 2) {
        u8 *foe = bt_poke_at_view(b, vp);
        int eff;

        if (foe == NULL || rd16(foe, 0x10) == 0) {
            continue;
        }
        eff = bt_move_effect(user, move, type, status, foe);
        if (eff < 0 || (all >= 0 && eff != all)) {
            return -1;
        }
        all = eff;
    }
    return all;
}

/* The words and their colour on a dark ground; NULL for a plain hit. */
const char *bt_effect_words(int eff, u32 *col)
{
    static const u32 colours[6] = { 0xC0C4C8u, 0xFF9A6Bu, 0xFF9A6Bu, 0u, 0x5FE08Au, 0x5FE08Au };

    if (eff < EFF_NONE || eff > EFF_FOUR || eff == EFF_NEUTRAL) {
        return NULL;
    }
    *col = colours[eff];
    return eff == EFF_NONE ? ui_tr("No effect") : eff > EFF_NEUTRAL ? ui_tr("Super effective")
                                                                   : ui_tr("Not very effective");
}

/* "x4"; NULL for a plain hit. */
const char *bt_effect_times(int eff)
{
    static const char *const words[6] = { "x0", "x1/4", "x1/2", NULL, "x2", "x4" };

    return eff >= EFF_NONE && eff <= EFF_FOUR ? words[eff] : NULL;
}
