// Snorlax asleep on its back, from HeartGold, and standing once awake, from Black.
// Both drawings are two tiles wide, centred in the frame, with their feet at the bottom.
#include "input.h"

enum { HEADER = 328, PALETTES = 64, POSES = 6, SMALL = 512, LARGE = 2048,
       ASLEEP = 164, OUTPUT = HEADER + POSES * LARGE + PALETTES };

static u32 word(const u8 *p) {
    u32 value;
    memcpy(&value, p, 4);
    return value;
}

static const u8 *member(const u8 *arc, u32 size, u32 count, u32 id, u32 length) {
    if (size < 28 + count * 8 + 16 || memcmp(arc, "NARC", 4) || word(arc + 8) != size ||
        word(arc + 24) != count || word(arc + 20) != 12 + count * 8) return NULL;
    u32 names = 28 + count * 8, skip = word(arc + names + 4);
    if (skip < 8 || skip > size - names - 8 || memcmp(arc + names + skip, "GMIF", 4)) return NULL;
    u32 bank = names + skip + 8;
    const u8 *entry = arc + 28 + id * 8;
    u32 start = word(entry), end = word(entry + 4);
    if (end > size - bank || start > end || end - start != length) return NULL;
    return arc + bank + start;
}

static const u8 *texture(const u8 *arc, u32 size, u32 id, u32 stride) {
    u32 length = HEADER + POSES * stride + PALETTES;
    const u8 *tex = member(arc, size, 764, id, length);
    if (!tex || memcmp(tex, "BTX0", 4) || word(tex + 16) != 20 || tex[81] != POSES ||
        word(tex + 40) != HEADER - 20 || word(tex + 76) != length - PALETTES - 20)
        return NULL;
    return tex;
}

static int pixel(const u8 *frame, int at) {
    return frame[at / 2] >> (4 * (at & 1)) & 15;
}

int generate(const u8 *p, u32 size, u8 *out, u32 cap) {
    const u8 *end = p + size;
    u32 n, m;
    const u8 *black = take(&p, end, &n);
    const u8 *gold = black ? take(&p, end, &m) : NULL;
    if (!gold || cap < OUTPUT) return 0;
    const u8 *awake = texture(black, n, 342, SMALL);
    const u8 *wailord = texture(black, n, 552, LARGE);
    const u8 *asleep = member(gold, m, 863, 194, ASLEEP + LARGE + PALETTES / 2);
    if (!awake || !wailord || !asleep || memcmp(asleep, "BTX0", 4)) return 0;
    memcpy(out, wailord, HEADER);
    memset(out + HEADER, 0, OUTPUT - HEADER);

    // The two drawings share seven colors, so both fit in one palette.
    // HeartGold's slot 6 is a green shadow for grass. The game draws its own.
    static const u8 lying[16] = {0, 1, 2, 3, 4, 5, 0, 6, 7, 8, 9, 10};
    static const u8 standing[16] = {0, 11, 0, 12, 13, 4, 0, 8, 6, 7, 9, 14, 14, 10, 15, 2};
    u8 *palette = out + OUTPUT - PALETTES;
    for (int i = 1; i < 16; i++) {
        if (standing[i] && i != 12)
            memcpy(palette + 2 * standing[i], awake + HEADER + POSES * SMALL + 2 * i, 2);
        if (lying[i]) memcpy(palette + 2 * lying[i], asleep + ASLEEP + LARGE + 2 * i, 2);
    }
    memcpy(palette + 32, palette, 32);

    // The two north poses hold the sleeping drawing at its original size.
    // The others scale from 32x32 to 48x48 by nearest neighbour.
    for (int pose = 0; pose < POSES; pose++) {
        u8 *dest = out + HEADER + pose * LARGE;
        for (int y = 0; y < 64; y++) for (int x = 0; x < 64; x++) {
            int color = 0, to = y * 64 + x;
            if (pose < 2) color = y >= 3 && x < 56 ? lying[pixel(asleep + ASLEEP, to - 3 * 64 + 8)] : 0;
            else if (y >= 16 && x >= 8 && x < 56)
                color = standing[pixel(awake + HEADER + pose * SMALL, (y - 16) * 2 / 3 * 32 + (x - 8) * 2 / 3)];
            dest[to / 2] |= color << (4 * (to & 1));
        }
    }
    return OUTPUT;
}
