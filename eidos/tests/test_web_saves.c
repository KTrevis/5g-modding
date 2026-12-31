/* Exercise the game's save operations through WASI and the browser worker. */
#include <assert.h>
#include <stdio.h>
#include <string.h>
#include "plat_save.h"
#include "save.h"
#include "save_tidy.h"

static void check_file(const char *path, const char *expected)
{
    char bytes[32] = {0};
    FILE *f = fopen(path, "rb");
    assert(f != NULL);
    assert(fread(bytes, 1, sizeof bytes, f) == strlen(expected));
    assert(memcmp(bytes, expected, strlen(expected)) == 0);
    assert(fclose(f) == 0);
}

int main(void)
{
    const char *from = "/profile/saves/old.sav";
    const char *to = "/profile/saves/new.sav";
    const char *tokens = "/profile/saves/net_tokens.txt";
    FILE *f;

    /* At startup the game moves an incomplete save out of the active slot. */
    assert(bw_save_write_atomic("/profile/saves/pokeblack.sav", "partial", 7) == 0);
    assert(bw_saves_tidy("/profile/saves", NULL, 0) == 1);
    check_file("/profile/saves/unreadable/slot1.sav", "partial");
    assert(bw_saves_tidy("/profile/saves", NULL, 0) == 0);

    assert(bw_save_write_atomic(from, "first", 5) == 0);
    check_file(from, "first");
    assert(bw_plat_move_new(from, to) == 0);
    assert(fopen(from, "rb") == NULL);
    check_file(to, "first");

    /* A second migration must leave both saves intact. */
    assert(bw_save_write_atomic(from, "other", 5) == 0);
    assert(bw_plat_move_new(from, to) == 1);
    check_file(from, "other");
    check_file(to, "first");

    assert(bw_save_write_atomic(tokens, "host", 4) == 0);
    f = fopen(tokens, "ab");
    assert(f != NULL);
    assert(fwrite("join", 1, 4, f) == 4);
    assert(fclose(f) == 0);
    check_file(tokens, "hostjoin");
    puts("web save checks passed");
    return 0;
}
