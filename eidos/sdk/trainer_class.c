/*
 * sdk/trainer_class.c -- trainer classes that mods add.
 *
 * The game has 105 trainer classes and looks each one up in fixed tables:
 * its pictures, its kind (Gym Leader, Champion...), its versus cut-in, its
 * gender. A mod adds classes 105 to 255 in eidos/tables/trainer_classes.txt
 * (docs/game-tables.md) instead of drawing over the game's:
 *
 *   105 = 10 vs
 *
 * Class 105 behaves as class 10 (music, cut-in, prize kind). Its pictures are
 * its own, past the end of the game's archives. For class 105 + n:
 *   a/0/7/2  members 760 + 8n to 767 + 8n, the battle picture
 *   a/1/8/0  members 44 + 2n and 45 + 2n, the versus picture and its palette
 *   bank 191 line 105 + n, the class name; bank 176 the same line, the name
 *            on the versus cut-in
 *
 * With `logo` instead of `vs`, the two members of a/1/8/0 hold an emblem,
 * which takes the place of the shield in the cut-in of Team Plasma's classes
 * (sdk/logo_cutin.c).
 *
 * The functions below replace the game's (arm9 pokegra.c and tpoke_data.c).
 * For classes 0 to 104 they do what the game's do.
 */
#include <stdio.h>
#include <string.h>

#include "port.h"
#include "trainer_class.h"
#include "vfs.h"

/* The game's tables (docs/armdata.md). The unit tests have none. */
#if defined(__GNUC__) || defined(__clang__)
#define GAME_DATA __attribute__((weak))
#else
#define GAME_DATA
#endif
extern void *bw_dsref_TrainerGraIndexTable GAME_DATA;
extern void *bw_dsref_gTpokeDataTrainerKindTable GAME_DATA;
extern void *bw_dsref_gTpokeDataGenderValueTable GAME_DATA;

enum { ADDED = BW_TRAINER_CLASS_LAST + 1 - BW_TRAINER_CLASSES, KINDS = 28 };

static struct { u8 declared, base, versus, logo; } g_class[ADDED];
static u32 g_generation;
static int g_read;
static u32 g_versus;

static void read_classes(void)
{
    if (g_read && g_generation == bw_data_generation()) return;
    g_read = 1;
    g_generation = bw_data_generation();
    memset(g_class, 0, sizeof g_class);
    for (u32 m = 0; m < bw_mod_count(); m++) {
        const char *root = bw_mod_root_at(m);
        char path[1200], line[256];
        if (!root || snprintf(path, sizeof path, "%s/eidos/tables/trainer_classes.txt", root) >= (int)sizeof path)
            continue;
        FILE *f = fopen(path, "rb");
        if (!f) continue;
        for (u32 n = 1; fgets(line, sizeof line, f); n++) {
            unsigned id, base;
            char word[8] = "", rest;
            line[strcspn(line, "#\r\n")] = 0;
            if (!line[strspn(line, " \t")]) continue;
            int fields = sscanf(line, "%u = %u %7s %c", &id, &base, word, &rest);
            if (fields < 2 || fields > 3 || (fields == 3 && strcmp(word, "vs") && strcmp(word, "logo")) ||
                id < BW_TRAINER_CLASSES || id > BW_TRAINER_CLASS_LAST || base >= BW_TRAINER_CLASSES) {
                fprintf(stderr, "eidos: %s:%u: expected `<105 to 255> = <0 to 104> [vs|logo]`\n", path, (unsigned)n);
                continue;
            }
            g_class[id - BW_TRAINER_CLASSES].declared = 1;
            g_class[id - BW_TRAINER_CLASSES].base = (u8)base;
            g_class[id - BW_TRAINER_CLASSES].versus = !strcmp(word, "vs");
            g_class[id - BW_TRAINER_CLASSES].logo = !strcmp(word, "logo");
        }
        fclose(f);
    }
}

static int added(u32 trainer_class)
{
    if (trainer_class < BW_TRAINER_CLASSES || trainer_class > BW_TRAINER_CLASS_LAST) return 0;
    read_classes();
    return g_class[trainer_class - BW_TRAINER_CLASSES].declared;
}

int bw_trainer_class_valid(u32 trainer_class)
{
    return trainer_class < BW_TRAINER_CLASSES || added(trainer_class);
}

static u32 behaves_as(u32 trainer_class)
{
    return added(trainer_class) ? g_class[trainer_class - BW_TRAINER_CLASSES].base : trainer_class;
}

void bw_trainer_class_versus(u32 trainer_class) { g_versus = trainer_class; }

u32 bw_trainer_class_logo(void)
{
    u32 n = g_versus - BW_TRAINER_CLASSES;
    return added(g_versus) && g_class[n].logo ? BW_VS_MEMBERS + 2 * n : 0;
}

const BwNameRow *bw_trainer_class_row(const BwNameRow *row)
{
    static BwNameRow own;
    if (!row || !row->layout || !added(g_versus) || !g_class[g_versus - BW_TRAINER_CLASSES].versus) return row;
    own = *row;
    own.picture = BW_VS_MEMBERS + 2 * (g_versus - BW_TRAINER_CLASSES);
    own.palette = own.picture + 1;
    own.name = g_versus;
    return &own;
}

/* ---- arm9 pokegra.c: the eight members of a class's pictures ---- */

static u32 picture(u32 trainer_class, u32 flags, u32 member)
{
    u32 set = 0;
    if (flags & 1) set = (u8)trainer_class;                     /* the players' back views */
    else if (added(trainer_class)) set = BW_TRAINER_SPRITES + trainer_class - BW_TRAINER_CLASSES;
    else if (trainer_class <= BW_TRAINER_CLASSES && &bw_dsref_TrainerGraIndexTable && bw_dsref_TrainerGraIndexTable)
        set = ((const u8 *)bw_dsref_TrainerGraIndexTable)[trainer_class];
    return set * 8 + member;
}

u32 POKEGRA_GetTrainerCgrArcIndex(u32 trType, u32 flags) { return picture(trType, flags, 0); }
u32 POKEGRA_GetTrainerCbrArcIndex(u32 trType, u32 flags) { return picture(trType, flags, 1); }
u32 POKEGRA_GetTrainerCelArcIndex(u32 trType, u32 flags) { return picture(trType, flags, 2); }
u32 POKEGRA_GetTrainerAnmArcIndex(u32 trType, u32 flags) { return picture(trType, flags, 3); }
u32 POKEGRA_GetTrainerMCelArcIndex(u32 trType, u32 flags) { return picture(trType, flags, 4); }
u32 POKEGRA_GetTrainerMAnmArcIndex(u32 trType, u32 flags) { return picture(trType, flags, 5); }
u32 POKEGRA_GetTrainerNcecArcIndex(u32 trType, u32 flags) { return picture(trType, flags, 6); }
u32 POKEGRA_GetTrainerPalArcIndex(u32 trType, u32 flags) { return picture(trType, flags, 7); }

/* ---- arm9 tpoke_data.c ---- */

u8 TPOKE_DATA_GetGenderValue(u32 idx)
{
    if (!&bw_dsref_gTpokeDataGenderValueTable || !bw_dsref_gTpokeDataGenderValueTable) return 0;
    return ((const u8 *)bw_dsref_gTpokeDataGenderValueTable)[behaves_as(idx)];
}

u8 TPOKE_DATA_FindTrainerType(u32 key)
{
    const u16 *rows = &bw_dsref_gTpokeDataTrainerKindTable ? bw_dsref_gTpokeDataTrainerKindTable : NULL;
    key = behaves_as(key);
    for (u32 i = 0; rows && i < KINDS; i++)
        if ((rows[i] & 127u) == key) return (u8)i;
    return KINDS;
}
