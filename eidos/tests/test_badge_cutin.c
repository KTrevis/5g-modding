/*
 * tests/test_badge_cutin.c -- the badge case with a region's badges (sdk/badge_cutin.c).
 *
 * The data half (argv[1] is the data root; skipped without one) rebuilds the
 * sixteen case models of a/1/1/5 with eight made-up badges and checks that
 * the result still is a model the game can read: same names, blocks and
 * lists inside the file, textures inside the texel block, marked as loaded.
 */
#include <stdlib.h>

#include "badge_cutin.h"
#include "port.h"
#include "port_test.h"
#include "vfs.h"

/* Badge b: a square of its own colour, and a ridge towards the player. */
static void badges(BwBadgeFace *f, u32 *first)
{
    for (int b = 0; b < BW_REGION_BADGES; ++b) {
        s16 w = (s16)(2000 + 500 * b);
        BwBadgeFace one = {{(s16)-w, -3000, 0, w, -3000, 0, 0, 3000, 900}, {200, (u8)(30 * b), 60}, (u8)(b & 1)};
        first[b] = (u32)b * 2;
        f[2 * b] = one;
        one.xyz[8] = -900;
        f[2 * b + 1] = one;
    }
    first[BW_REGION_BADGES] = 2 * BW_REGION_BADGES;
}

static void check_case(const u8 *old, const u8 *m, u32 size)
{
    u32 tex = bw_rd32(m + 20), old_tex = bw_rd32(old + 20);
    BW_CHECK_EQ("file size", bw_rd32(m + 8), size);
    BW_CHECK_EQ("model block", 24 + bw_rd32(m + 28), tex);
    BW_CHECK_EQ("texture block", tex + bw_rd32(m + tex + 4), size);
    BW_CHECK_EQ("texture count", m[tex + bw_rd16(m + tex + 14) + 1], old[old_tex + bw_rd16(old + old_tex + 14) + 1]);
    BW_CHECK_EQ("loaded", m[tex + 16] & 1, 1);
    BW_CHECK_EQ("no texture memory to free", bw_rd32(m + tex + 8) >> 16, 0);
    BW_CHECK_EQ("no palette memory to free", bw_rd16(m + tex + 48), 0);
    const u8 *d = m + tex + bw_rd16(m + tex + 14);
    const u8 *record = d + bw_rd16(d + 6) + 4;
    u32 texels = bw_rd32(m + tex + 56) - bw_rd32(m + tex + 20);
    int outside = 0, other = 0;
    for (int i = 0; i < d[1]; ++i, record += 8) {
        u32 p = bw_rd32(record), format = p >> 26 & 7, texel = (8u << (p >> 20 & 7)) * (8u << (p >> 23 & 7));
        other += format != 3 && format != 4;        /* the engine reads 16 and 256 colours */
        outside += (p & 65535) * 8 + (format == 4 ? texel : texel / 2) > texels;
    }
    BW_CHECK_EQ("textures outside the block", outside, 0);
    BW_CHECK_EQ("textures of another format", other, 0);
}

int main(int argc, char **argv)
{
    static BwBadgeFace faces[2 * BW_REGION_BADGES];
    static const u8 members[] = {17, 29, 33, 37, 41, 45, 49, 53, 148, 152, 156, 160, 164, 168, 172, 176};
    u32 first[BW_REGION_BADGES + 1], size = 0, length;
    const u8 *model;
    char path[1024];

    badges(faces, first);
    BW_CHECK_EQ("the first badge", bw_badge_of_sequence(2), 0);
    BW_CHECK_EQ("the other player's last badge", bw_badge_of_sequence(49), 7);
    BW_CHECK_EQ("not a badge", bw_badge_of_sequence(3), -1);
    BW_CHECK_EQ("no case, no texture", bw_badge_cutin_texture(0, 0x1800, NULL, 0, NULL, 0), 0);
    snprintf(path, sizeof path, "%s/a/1/1/5", argc > 1 ? argv[1] : ".");
    FILE *f = fopen(path, "rb");
    if (!f) {
        puts("  no game data: the case models are not checked");
        return bw_failures != 0;
    }
    fseek(f, 0, SEEK_END);
    long total = ftell(f);
    rewind(f);
    u8 *narc = malloc((size_t)total);
    if (!narc || fread(narc, 1, (size_t)total, f) != (size_t)total) return 1;
    fclose(f);
    for (u32 i = 0; i < sizeof members; ++i) {
        BW_CHECK_EQ("member", bw_narc_member(narc, (u32)total, members[i], &model, &length), 0);
        u8 *made = bw_badge_case_model(model, length, faces, first, (int)i % 8, 0x55, &size);
        BW_CHECK_EQ("case rebuilt", made != NULL, 1);
        if (made) check_case(model, made, size);
        free(made);
    }
    BW_CHECK_EQ("other member", bw_narc_member(narc, (u32)total, 0, &model, &length), 0);
    BW_CHECK_EQ("another model stays", bw_badge_case_model(model, length, faces, first, 0, 0, &size) == NULL, 1);
    free(narc);
    printf("%d checks, %d failures\n", bw_checks, bw_failures);
    return bw_failures != 0;
}
