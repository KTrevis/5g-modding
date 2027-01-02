/* Exercise the game's save operations through WASI and the browser worker. */
#include <assert.h>
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <wasi/api.h>
#include "plat_save.h"
#include "profiles.h"
#include "save.h"
#include "save_tidy.h"

#define SAVES "/profile/saves"
#define CAMPAIGN SAVES "/campaign-kanto"

static void check_file(const char *path, const char *expected)
{
    char bytes[32] = {0};
    FILE *f = fopen(path, "rb");
    if (!f) perror(path);
    assert(f != NULL);
    assert(fread(bytes, 1, sizeof bytes, f) == strlen(expected));
    assert(memcmp(bytes, expected, strlen(expected)) == 0);
    assert(fclose(f) == 0);
}

static void check_campaign(const char *progress)
{
    char dir[BW_PROFILE_PATH_MAX];
    assert(bw_profile_campaign(SAVES, "kanto", dir, sizeof dir) == 0);
    assert(strcmp(dir, CAMPAIGN) == 0);
    check_file(CAMPAIGN "/pokeblack.sav", progress);
    check_file(CAMPAIGN "/slots/save2.sav", "second");
    check_file(CAMPAIGN "/mods/kanto-lab/slots-save2.bin", "gift");
    check_file(CAMPAIGN "/slot.txt", "2");
    check_file(SAVES "/pokeblack.sav", "Black");
    assert(bw_path_kind_utf8(CAMPAIGN ".tmp/pokeblack.sav") == BW_PATH_NONE);
}

static void check_rename(void)
{
    const char *stage = SAVES "/stage";
    unsigned char names[128];
    __wasi_size_t used;
    char bytes[4] = {0};
    int dir, reader, reopened;

    assert(!bw_save_write_atomic(SAVES "/stage/mods/state.bin", "new", 3));
    assert(!bw_save_write_atomic(SAVES "/stage-old/mods/state.bin", "other", 5));
    assert(!bw_save_write_atomic(SAVES "/taken/mods/state.bin", "old", 3));
    assert(rename(stage, SAVES "/taken") == -1 && errno == ENOTEMPTY);
    assert(rename(stage, SAVES "/stage/mods/copy") == -1 && errno == EINVAL);
    assert(rename(stage, SAVES "/slot.txt") == -1 && errno == ENOTDIR);
    assert(rename(SAVES "/slot.txt", stage) == -1 && errno == EISDIR);
    check_file(SAVES "/taken/mods/state.bin", "old");
    check_file(SAVES "/stage/mods/state.bin", "new");

    dir = open(SAVES "/stage/mods", O_RDONLY | O_DIRECTORY);
    assert(dir >= 0);
    reader = openat(dir, "state.bin", O_RDONLY);
    assert(reader >= 0);
    assert(!__wasi_fd_readdir(dir, names, sizeof names, 0, &used) && used);
    assert(!rename(stage, SAVES "/moved"));
    assert(!__wasi_fd_readdir(dir, names, sizeof names, 0, &used) && used);
    assert(read(reader, bytes, 3) == 3 && !strcmp(bytes, "new"));
    reopened = openat(dir, "state.bin", O_RDONLY);
    assert(reopened >= 0);
    assert(!close(reopened) && !close(reader) && !close(dir));
    assert(bw_path_kind_utf8(SAVES "/stage/mods/state.bin") == BW_PATH_NONE);
    check_file(SAVES "/moved/mods/state.bin", "new");
    check_file(SAVES "/stage-old/mods/state.bin", "other");
}

int main(void)
{
    const char *from = "/profile/saves/old.sav";
    const char *to = "/profile/saves/new.sav";
    const char *tokens = "/profile/saves/net_tokens.txt";
    FILE *f;

    if (bw_profile_has_saves(CAMPAIGN)) {
        check_campaign("Kanto");
        puts("web campaign reloaded");
        return 0;
    }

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

    /* A campaign copies the original profile once, then advances independently. */
    assert(!bw_save_write_atomic(SAVES "/pokeblack.sav", "Black", 5));
    assert(!bw_save_write_atomic(SAVES "/slots/save2.sav", "second", 6));
    assert(!bw_save_write_atomic(SAVES "/mods/kanto-lab/slots-save2.bin", "gift", 4));
    assert(!bw_save_write_atomic(SAVES "/slot.txt", "2", 1));
    check_campaign("Black");
    assert(!bw_save_write_atomic(CAMPAIGN "/pokeblack.sav", "Kanto", 5));
    check_rename();
    puts("web save checks passed");
    return 0;
}
