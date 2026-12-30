/*
 * tests/test_logo_cutin.c -- the emblem cut-in with a class's emblem (sdk/logo_cutin.c).
 *
 * The data half (argv[1] is the data root; skipped without one) draws a
 * made-up emblem on the two models of a/1/1/5 and checks that only their
 * texture data changed, and that nothing changes when the emblem is wrong.
 */
#include <stdlib.h>
#include <string.h>

#include "logo_cutin.h"
#include "port.h"
#include "port_test.h"
#include "vfs.h"

enum { PICTURE = 48 + 128 * 128 / 2, PALETTE = 40 + 32, RED = 0x001F };

static u32 count(const u8 *p, u32 size, u32 value)
{
    u32 n = 0;
    for (u32 i = 0; i + 2 <= size; i += 2) n += bw_rd16(p + i) == value;
    return n;
}

int main(int argc, char **argv)
{
    static u8 picture[PICTURE] = "RGCN", palette[PALETTE] = "RLCN";
    char path[1024];
    u32 length;
    const u8 *model;

    memset(picture + 48, 0x11, PICTURE - 48);
    palette[42] = RED;
    snprintf(path, sizeof path, "%s/a/1/1/5", argc > 1 ? argv[1] : ".");
    FILE *f = fopen(path, "rb");
    if (!f) {
        puts("  no game data: the models are not checked");
        return bw_failures != 0;
    }
    fseek(f, 0, SEEK_END);
    long total = ftell(f);
    rewind(f);
    u8 *narc = malloc((size_t)total);
    if (!narc || fread(narc, 1, (size_t)total, f) != (size_t)total) return 1;
    fclose(f);
    for (u32 i = 87; i <= 88; ++i) {
        BW_CHECK_EQ("member", bw_narc_member(narc, (u32)total, i, &model, &length), 0);
        u8 *copy = malloc(length);
        if (!copy) return 1;
        memcpy(copy, model, length);
        BW_CHECK_EQ("a short emblem", bw_logo_cutin_model(copy, length, picture, 100, palette, PALETTE), 0);
        BW_CHECK_EQ("no palette", bw_logo_cutin_model(copy, length, picture, PICTURE, picture, PICTURE), 0);
        BW_CHECK_EQ("the model stays", memcmp(copy, model, length), 0);
        BW_CHECK_EQ("drawn", bw_logo_cutin_model(copy, length, picture, PICTURE, palette, PALETTE), 1);
        u32 tex = bw_rd32(model + 20), texels = tex + bw_rd32(model + tex + 20), pal = tex + bw_rd32(model + tex + 56);
        BW_CHECK_EQ("all but the texels and palettes stays", memcmp(copy, model, texels), 0);
        int cold = 0;
        for (u32 at = pal; at + 2 <= length; at += 2) {
            int v = bw_rd16(copy + at);
            cold += (v >> 10 & 31) > (v & 31);
        }
        BW_CHECK_EQ("no blue left", cold, 0);
        if (i == 87) {
            u32 ones = 0;
            for (u32 at = texels; at < pal; ++at) ones += copy[at] == 1;
            BW_CHECK_EQ("both pictures", ones >= 2 * 128 * 128, 1);
            BW_CHECK_EQ("the emblem's colour", count(copy + pal, length - pal, RED) >= 1, 1);
            BW_CHECK_EQ("its dark one", count(copy + pal, length - pal, RED >> 2) >= 1, 1);
        } else {
            BW_CHECK_EQ("no emblem here", memcmp(copy + texels, model + texels, pal - texels), 0);
        }
        free(copy);
    }
    BW_CHECK_EQ("other member", bw_narc_member(narc, (u32)total, 0, &model, &length), 0);
    BW_CHECK_EQ("another file", bw_logo_cutin_model((u8 *)model, length, picture, PICTURE, palette, PALETTE), 0);
    free(narc);
    printf("%d checks, %d failures\n", bw_checks, bw_failures);
    return bw_failures != 0;
}
