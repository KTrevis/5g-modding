/*
 * sdk/logo_cutin.c -- the emblem cut-in of the game with a class's emblem.
 *
 * Team Plasma's battles open with sequence 15 of FLD3D_CI: a spark runs
 * along a line and leaves a P, a flash turns it into the shield, lightning
 * runs out of it. Members 87 and 88 of a/1/1/5 are its two models:
 *   - 87 has the pictures logo256_p (the P) and logo256 (the shield), both
 *     128 x 128 with 256 colours, the spark and the lightning;
 *   - 88 has the line and the white flash.
 *
 * A class with `logo` in trainer_classes.txt shows its own picture there:
 * dark at first, in its colours after the flash. The spark, the line and the
 * lightning take the hue of its most vivid colour. This is done on a copy of
 * the player's own archive each time it opens for that duel. No model of the
 * game, not even a changed one, is written to a mod or a cache, and the
 * game's own trainers keep their shield.
 */
#include <stdlib.h>
#include <string.h>

#include "logo_cutin.h"
#include "port.h"
#include "trainer_class.h"
#include "vfs.h"

enum { SIDE = 128, HEADER = 48, COLOURS = 16, PALETTE_AT = 40, FIRST = 87, LAST = 88, PAL256 = 4 };

static void put16(u8 *p, u32 v) { p[0] = (u8)v; p[1] = (u8)(v >> 8); }

/* A resource dictionary: records of `unit` bytes, then names of 16. */
typedef struct { u8 *data, *names; u32 unit, count; } Dict;

static int dict(u8 *tex, u32 length, u32 at, u32 unit, Dict *d)
{
    if (at > length || length - at < 16) return 0;
    u32 records = at + bw_rd16(tex + at + 6);
    d->count = tex[at + 1];
    if (records + 4 > length) return 0;
    d->unit = bw_rd16(tex + records);
    d->data = tex + records + 4;
    d->names = tex + records + bw_rd16(tex + records + 2);
    return d->unit == unit && (u32)(d->data - tex) + unit * d->count <= length &&
           (u32)(d->names - tex) + 16 * d->count <= length;
}

/* The most vivid colour of the emblem, as the share of each channel, 0 to 255. */
static void hue_of(const u8 *colours, int *hue)
{
    int best = 0;
    hue[0] = hue[1] = hue[2] = 255;
    for (int i = 1; i < COLOURS; ++i) {
        int v = bw_rd16(colours + 2 * i), c[3] = {v & 31, v >> 5 & 31, v >> 10 & 31}, lo = 31, hi = 0;
        for (int k = 0; k < 3; ++k) {
            if (c[k] < lo) lo = c[k];
            if (c[k] > hi) hi = c[k];
        }
        if (hi - lo <= best) continue;
        best = hi - lo;
        for (int k = 0; k < 3; ++k) hue[k] = (c[k] - lo) * 255 / best;
    }
}

/* White and black stay, a colour turns to the hue. */
static u32 tint(u32 v, const int *hue)
{
    int c[3] = {(int)(v & 31), (int)(v >> 5 & 31), (int)(v >> 10 & 31)}, lo = 31, hi = 0;
    u32 out = v & 0x8000;
    for (int k = 0; k < 3; ++k) {
        if (c[k] < lo) lo = c[k];
        if (c[k] > hi) hi = c[k];
    }
    for (int k = 0; k < 3; ++k) out |= (u32)(lo + (hi - lo) * hue[k] / 255) << 5 * k;
    return out;
}

int bw_logo_cutin_model(u8 *model, u32 length, const u8 *picture, u32 picture_size, const u8 *palette,
                        u32 palette_size)
{
    enum { TILES = SIDE * SIDE / 2 };
    if (length < 24 || memcmp(model, "BMD0", 4) || bw_rd16(model + 14) != 2 ||
        picture_size < HEADER + TILES || memcmp(picture, "RGCN", 4) ||
        palette_size < PALETTE_AT + 2 * COLOURS || memcmp(palette, "RLCN", 4)) return 0;
    u32 at = bw_rd32(model + 20);
    if (at > length || length - at < 60 || memcmp(model + at, "TEX0", 4)) return 0;
    u8 *tex = model + at;
    const u8 *tiles = picture + HEADER, *colours = palette + PALETTE_AT;
    length -= at;
    u32 texels = bw_rd32(tex + 20), pal = bw_rd32(tex + 56), end = bw_rd32(tex + 4);
    Dict t, p;
    if (!dict(tex, length, bw_rd16(tex + 14), 8, &t) || !dict(tex, length, bw_rd16(tex + 52), 4, &p) ||
        end > length || texels > pal || pal > end) return 0;

    /* Check all before the first change. */
    struct { u8 *at, *colours; int dark; } logo[2];
    int logos = 0;
    for (u32 i = 0; i < t.count; ++i) {
        const u8 *name = t.names + 16 * i;
        if (memcmp(name, "logo256", 7)) continue;
        u32 param = bw_rd32(t.data + 8 * i), from = texels + (param & 65535) * 8, q = 0;
        size_t len = strnlen((const char *)name, 12);
        while (q < p.count && (memcmp(p.names + 16 * q, name, len) || memcmp(p.names + 16 * q + len, "_pl", 4))) ++q;
        if (logos == 2 || q == p.count || (param >> 20 & 7) != PAL256 || (param >> 23 & 7) != PAL256 ||
            (param >> 26 & 7) != PAL256 || from > pal || pal - from < SIDE * SIDE) return 0;
        u32 to = pal + bw_rd16(p.data + 4 * q) * 8u;
        if (to > end || end - to < 2 * COLOURS) return 0;
        logo[logos].at = tex + from;
        logo[logos].colours = tex + to;
        logo[logos++].dark = len > 7;           /* logo256_p, before the flash */
    }

    int hue[3];
    hue_of(colours, hue);
    for (u32 i = pal; i + 2 <= end; i += 2) put16(tex + i, tint(bw_rd16(tex + i), hue));
    for (int k = 0; k < logos; ++k) {
        for (int i = 0; i < SIDE * SIDE; ++i) {
            int x = i % SIDE, y = i / SIDE, n = (y / 8 * (SIDE / 8) + x / 8) * 64 + y % 8 * 8 + x % 8;
            logo[k].at[i] = tiles[n / 2] >> 4 * (n & 1) & 15;
        }
        for (int i = 0; i < COLOURS; ++i) {
            u32 v = bw_rd16(colours + 2 * i);
            put16(logo[k].colours + 2 * i, logo[k].dark ? v >> 2 & 0x1CE7 : v);
        }
    }
    return 1;
}

u8 *bw_logo_cutin_archive(const char *rel, u32 *size)
{
    u32 member = bw_trainer_class_logo(), vs_size, picture_size, palette_size, length;
    const u8 *picture, *palette, *model;
    if (!member || strcmp(rel, "a/1/1/5")) return NULL;
    u8 *vs = bw_vfs_archive_copy("a/1/8/0", &vs_size), *image = bw_vfs_archive_copy(rel, size);
    int ok = vs && image && !bw_narc_member(vs, vs_size, member, &picture, &picture_size) &&
             !bw_narc_member(vs, vs_size, member + 1, &palette, &palette_size);
    for (u32 i = FIRST; ok && i <= LAST; ++i)
        ok = !bw_narc_member(image, *size, i, &model, &length) &&
             bw_logo_cutin_model(image + (model - image), length, picture, picture_size, palette, palette_size);
    free(vs);
    if (ok) return image;
    free(image);
    return NULL;
}
