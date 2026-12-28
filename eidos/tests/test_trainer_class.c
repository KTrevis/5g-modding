/*
 * tests/test_trainer_class.c -- the trainer classes a mod adds
 * (sdk/trainer_class.c): what the table accepts, the members of an added
 * class's pictures and its row of the versus cut-in. No game data.
 */
#include <stdio.h>

#include "port.h"
#include "port_test.h"
#include "trainer_class.h"
#include "vfs.h"

#define BW_CHECK(cond) BW_CHECK_EQ(#cond, !!(cond), 1)

#ifdef _WIN32
#include <direct.h>
#define MKDIR(p) _mkdir(p)
#else
#include <sys/stat.h>
#define MKDIR(p) mkdir((p), 0777)
#endif

u32 POKEGRA_GetTrainerCgrArcIndex(u32 trType, u32 flags);
u32 POKEGRA_GetTrainerPalArcIndex(u32 trType, u32 flags);

int main(void)
{
    static const char table[] =
        "# classes\n105 = 10 vs   # leader\n119 = 7\n"
        "104 = 7\n256 = 7\n120 = 105\n121 = 7 other\n122 = 7 vs more\n123 = 39 logo\n";
    const BwNameRow row = {1, 2, 24, 10, 1}, plain = {1, 2, 24, 10, 0};
    const BwNameRow *own;

    MKDIR("trainer_class_mod");
    MKDIR("trainer_class_mod/eidos");
    MKDIR("trainer_class_mod/eidos/tables");
    FILE *f = fopen("trainer_class_mod/eidos/tables/trainer_classes.txt", "wb");
    BW_REQUIRE("the table opens", f != NULL);
    fputs(table, f);
    fclose(f);
    bw_set_mod_root("trainer_class_mod");

    BW_CHECK(bw_trainer_class_valid(0));
    BW_CHECK(bw_trainer_class_valid(104));
    BW_CHECK(bw_trainer_class_valid(105));
    BW_CHECK(bw_trainer_class_valid(119));
    for (u32 id = 120; id <= 256; id++)
        BW_CHECK_EQ("declared", bw_trainer_class_valid(id), id == 123);

    BW_CHECK_EQ("first member", POKEGRA_GetTrainerCgrArcIndex(105, 0), 760);
    BW_CHECK_EQ("palette", POKEGRA_GetTrainerPalArcIndex(119, 0), 879);
    BW_CHECK_EQ("a back view", POKEGRA_GetTrainerPalArcIndex(1, 1), 15);

    BW_CHECK(bw_trainer_class_row(&row) == &row);
    bw_trainer_class_versus(105);
    own = bw_trainer_class_row(&row);
    BW_CHECK_EQ("sequence kept", own->sequence, 1);
    BW_CHECK_EQ("picture", own->picture, 44);
    BW_CHECK_EQ("palette", own->palette, 45);
    BW_CHECK_EQ("name", own->name, 105);
    BW_CHECK(bw_trainer_class_row(&plain) == &plain);
    bw_trainer_class_versus(119);
    BW_CHECK(bw_trainer_class_row(&row) == &row);
    bw_trainer_class_versus(10);
    BW_CHECK(bw_trainer_class_row(&row) == &row);

    BW_CHECK_EQ("no emblem", bw_trainer_class_logo(), 0);
    bw_trainer_class_versus(105);
    BW_CHECK_EQ("a picture is no emblem", bw_trainer_class_logo(), 0);
    bw_trainer_class_versus(123);
    BW_CHECK_EQ("emblem", bw_trainer_class_logo(), 80);
    BW_CHECK(bw_trainer_class_row(&row) == &row);
    bw_trainer_class_versus(0);
    BW_CHECK_EQ("the duel is over", bw_trainer_class_logo(), 0);

    printf("%d checks, %d failures\n", bw_checks, bw_failures);
    return bw_failures != 0;
}
