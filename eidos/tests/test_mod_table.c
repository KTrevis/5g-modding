/*
 * tests/test_mod_table.c -- a mod's own data tables (sdk/mod_table.h).
 *
 * Writes table files into the working directory and reads them back: the
 * file format (comments, hex, negative numbers, the default line, a later
 * line winning), the per-mod namespaces and the refusals.
 */

#include <stdio.h>
#include <stdlib.h>

#include "mod_table.h"
#include "port_test.h"

static void write_file(const char *path, const char *text)
{
    FILE *f = fopen(path, "wb");

    if (f != NULL) {
        fputs(text, f);
        fclose(f);
    }
}

int main(void)
{
    s32 v = 0;

    write_file("tbl_caps.txt",
               "# level caps per badge count\n"
               "0 = 12\n"
               "1 = 20   # after the first gym\n"
               "0x2 = 25\n"
               "-3 = -7\n"
               "1 = 21\n"
               "default = 100\n");
    write_file("tbl_bad.txt", "1 = twelve\n");
    write_file("tbl_other.txt", "1 = 5\n");

    printf("loading\n");
    BW_CHECK_EQ("a good table loads",
                (long)bw_mod_table_load("modA", "caps", "tbl_caps.txt", "A"), 0);
    BW_CHECK_EQ("a bad value is refused",
                (long)bw_mod_table_load("modA", "bad", "tbl_bad.txt", "A"), -1);
    BW_CHECK_EQ("a missing file is refused",
                (long)bw_mod_table_load("modA", "gone", "tbl_none.txt", "A"), -1);
    BW_CHECK_EQ("another mod's table of the same name loads",
                (long)bw_mod_table_load("modB", "caps", "tbl_other.txt", "B"), 0);

    printf("reading\n");
    BW_CHECK_EQ("a key is found", (long)bw_mod_table_get("modA", "caps", 0, &v), 0);
    BW_CHECK_EQ("its value", (long)v, 12);
    bw_mod_table_get("modA", "caps", 1, &v);
    BW_CHECK_EQ("the later line wins", (long)v, 21);
    bw_mod_table_get("modA", "caps", 2, &v);
    BW_CHECK_EQ("a hex key", (long)v, 25);
    bw_mod_table_get("modA", "caps", -3, &v);
    BW_CHECK_EQ("a negative key and value", (long)v, -7);
    BW_CHECK_EQ("a missing key reads the default",
                (long)bw_mod_table_get("modA", "caps", 9, &v), 1);
    BW_CHECK_EQ("the default", (long)v, 100);
    bw_mod_table_get("modB", "caps", 1, &v);
    BW_CHECK_EQ("each mod reads its own", (long)v, 5);
    bw_mod_table_get("modB", "caps", 9, &v);
    BW_CHECK_EQ("no default line reads 0", (long)v, 0);
    BW_CHECK_EQ("a table the mod does not have",
                (long)bw_mod_table_get("modA", "nope", 1, &v), -1);
    BW_CHECK_EQ("a refused table is not there",
                (long)bw_mod_table_exists("modA", "bad"), 0);

    BW_CHECK_EQ("no Center overrides", bw_center_destination(439), 0);
    write_file("tbl_centers.txt", "0 = 430\n-1 = 428\n-2 = 10\n-3 = 6\n439 = 434\n447 = 443\n448 = -1\ndefault = 439\n");
    BW_CHECK_EQ("load Centers", bw_mod_table_load("modA", "pokemon_centers", "tbl_centers.txt", "A"), 0);
    BW_CHECK_EQ("fallback interior", bw_center_destination(0), 430);
    BW_CHECK_EQ("home exterior", bw_center_destination(-1), 428);
    BW_CHECK_EQ("home X", bw_center_destination(-2), 10);
    BW_CHECK_EQ("home Z", bw_center_destination(-3), 6);
    BW_CHECK_EQ("home is not a Center", bw_center_destination(430), 0);
    BW_CHECK_EQ("registered exterior", bw_center_destination(447), 443);
    BW_CHECK_EQ("ignore invalid exterior", bw_center_destination(448), 0);
    BW_CHECK_EQ("unknown zones do not become Centers", bw_center_destination(450), 0);
    remove("tbl_centers.txt");

    write_file("tbl_rods.txt", "0x0299ffff = 1\n0x029901ac = 228\ndefault = 1\n");
    BW_CHECK_EQ("rod table", bw_mod_table_load("modA", "fishing_rods", "tbl_rods.txt", "A"), 0);
    write_file("tbl_shortcuts.txt", "4 = 665\n25 = 665\n26 = 665\n27 = 666\n28 = 447\n255 = 665\n");
    BW_CHECK_EQ("load rod shortcuts", bw_mod_table_load("modA", "fishing_shortcuts", "tbl_shortcuts.txt", "A"), 0);
    BW_CHECK_EQ("built-in code stays native", bw_fishing_shortcut_item(4), 0);
    BW_CHECK_EQ("empty slot", bw_fishing_shortcut_item(25), 0);
    BW_CHECK_EQ("reserved ID", bw_fishing_shortcut_item(255), 0);
    BW_CHECK_EQ("no shortcut for absent rod", bw_fishing_shortcut_item(27), 0);
    BW_CHECK_EQ("native rod cannot be remapped", bw_fishing_shortcut_item(28), 0);
    BW_CHECK_EQ("alternate shortcut", bw_fishing_shortcut_code(665), 26);
    BW_CHECK_EQ("unregistered rod", bw_fishing_shortcut_code(666), 25);
    BW_CHECK_EQ("non-item", bw_fishing_shortcut_code(0), 25);
    bw_fishing_select(bw_fishing_shortcut_item(26));
    BW_CHECK_EQ("Y rod", bw_fishing_take_rod(), 665);
    remove("tbl_shortcuts.txt");
    BW_CHECK_EQ("native shortcut", bw_fishing_take_rod(), 447);
    bw_fishing_select(665);
    BW_CHECK_EQ("Bag rod", bw_fishing_take_rod(), 665);
    BW_CHECK_EQ("next cast uses the native rod", bw_fishing_take_rod(), 447);
    BW_CHECK_EQ("zone member", bw_fishing_lookup("fishing_rods", 665, 428), 228);
    BW_CHECK_EQ("no fallback member", bw_fishing_lookup("fishing_rods", 665, 429), -1);
    bw_fishing_select(666);
    BW_CHECK_EQ("unregistered item", bw_fishing_take_rod(), 447);
    bw_fishing_select(665);
    remove("tbl_rods.txt");

    printf("reset\n");
    bw_mod_table_reset();
    BW_CHECK_EQ("reset clears shortcuts", bw_fishing_shortcut_code(665), 25);
    BW_CHECK_EQ("reset clears pending rod", bw_fishing_take_rod(), 447);
    BW_CHECK_EQ("reset removes Centers", bw_center_destination(439), 0);
    BW_CHECK_EQ("the reset drops every table",
                (long)bw_mod_table_exists("modA", "caps"), 0);

    remove("tbl_caps.txt");
    remove("tbl_bad.txt");
    remove("tbl_other.txt");
    BW_REPORT("test_mod_table");
}
