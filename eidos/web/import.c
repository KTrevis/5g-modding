/* Run the native installer against one read-only File and a fresh set of
 * outputs. IndexedDB commits the set only after extraction succeeds. */
#define _GNU_SOURCE
#include "install.h"
#include <stdio.h>
#include <string.h>

#define HOST(name) __attribute__((import_module("files"), import_name(#name)))
HOST(read) int read_at(unsigned offset, void *buf, unsigned size);
HOST(open) void begin_file(const char *name);
HOST(write) void append(const void *buf, unsigned size);
HOST(close) void finish_file(void);

static unsigned length, position;
static ssize_t input(void *ctx, char *buf, size_t n)
{
    if (n > length - position) n = length - position;
    if (n && read_at(position, buf, n) != n) return -1;
    position += n;
    return n;
}
static int seek(void *ctx, off_t *at, int whence)
{
    if (whence == SEEK_CUR) *at += position;
    if (whence == SEEK_END) *at += length;
    if (*at < 0 || *at > length) return -1;
    position = *at;
    return 0;
}
static ssize_t output(void *ctx, const char *buf, size_t n)
{
    append(buf, n);
    return n;
}
static int complete(void *ctx) { finish_file(); return 0; }

FILE *bw_fopen_utf8(const char *path, const char *mode)
{
    if (*mode == 'r') {
        position = 0;
        return fopencookie(NULL, "r", (cookie_io_functions_t){.read=input, .seek=seek});
    }
    const char *name = strchr(path, '/');
    if (!name) return NULL;
    begin_file(name + 1);
    return fopencookie(NULL, "w", (cookie_io_functions_t){.write=output, .close=complete});
}
int bw_file_size(FILE *fp, u64 *size) { *size = length; return 0; }
int bw_mkdirs_utf8(const char *path) { return 0; }
int bw_path_kind_utf8(const char *path) { return BW_PATH_NONE; }
int bw_dir_is_empty_utf8(const char *path) { return 1; }
int bw_rename_utf8(const char *from, const char *to) { return 0; }
int bw_remove_tree_utf8(const char *path) { return 0; }

__attribute__((export_name("extract")))
const char *extract(unsigned size)
{
    static char error[512];
    BwRomInfo info;
    BwExtractOptions opts = {0};
    BwExtractResult result;
    length = size;
    if (bw_rom_identify("input", &info, NULL, NULL, error, sizeof error) ||
        !bw_rom_verdict_playable(bw_rom_verdict(&info, error, sizeof error))) return error;
    opts.require_gamecode = info.gamecode;
    opts.rom_sha1_hex = info.trimmed && info.verified ? info.padded_sha1_hex : info.sha1_hex;
    error[0] = 0;
    return bw_rom_extract("input", "extract", &opts, &result, NULL, NULL, error, sizeof error)
        ? error : NULL;
}
