// Route 12 uses a larger Snorlax, aligned to the corner of the pontoon.
#include "input.h"

enum { HEADER = 328, PALETTES = 64, POSES = 6, SMALL = 512, LARGE = 2048,
       OUTPUT = HEADER + POSES * LARGE + PALETTES };

static u32 word(const u8 *p) {
    u32 value;
    memcpy(&value, p, 4);
    return value;
}

static const u8 *texture(const u8 *arc, u32 size, u32 bank, u32 id, u32 stride) {
    const u8 *entry = arc + 28 + id * 8;
    u32 start = word(entry), end = word(entry + 4);
    if (end > size - bank || start > end ||
        end - start != HEADER + POSES * stride + PALETTES) return NULL;
    const u8 *tex = arc + bank + start;
    if (memcmp(tex, "BTX0", 4) || word(tex + 16) != 20 || tex[81] != POSES ||
        word(tex + 40) != HEADER - 20 || word(tex + 76) != end - start - PALETTES - 20)
        return NULL;
    return tex;
}

int generate(const u8 *p, u32 size, u8 *out, u32 cap) {
    u32 n;
    const u8 *arc = take(&p, p + size, &n);
    if (!arc || cap < OUTPUT || n < 28 + 764 * 8 + 16 || memcmp(arc, "NARC", 4) ||
        word(arc + 8) != n || word(arc + 24) != 764 || word(arc + 20) != 12 + 764 * 8)
        return 0;
    u32 names = 28 + 764 * 8;
    u32 length = word(arc + names + 4);
    if (length < 8 || length > n - names - 8 || memcmp(arc + names + length, "GMIF", 4))
        return 0;
    u32 bank = names + length + 8;
    const u8 *snorlax = texture(arc, n, bank, 342, SMALL);
    const u8 *wailord = texture(arc, n, bank, 552, LARGE);
    if (!snorlax || !wailord) return 0;
    memcpy(out, wailord, HEADER);
    memset(out + HEADER, 0, OUTPUT - HEADER);

    // Keep the original mod's sorted BGR555 indices and duplicate palette.
    // Black's unused slots 2 and 6 have no entry in the new palette.
    static const u8 index[16] = {0, 2, 0, 4, 7, 9, 0, 6, 8, 10, 5, 12, 11, 1, 3, 13};
    const u8 *src = snorlax + HEADER + POSES * SMALL;
    u8 *palette = out + OUTPUT - PALETTES;
    for (int i = 1; i < 16; i++)
        if (index[i]) memcpy(palette + 2 * index[i], src + 2 * i, 2);
    memcpy(palette + 32, palette, 32);

    // Scale each 32x32 pose to 48x48 by nearest neighbour in a 64x64 frame.
    for (int pose = 0; pose < POSES; pose++) {
        const u8 *frame = snorlax + HEADER + pose * SMALL;
        u8 *dest = out + HEADER + pose * LARGE;
        for (int y = 0; y < 48; y++) for (int x = 0; x < 48; x++) {
            int from = (y * 2 / 3) * 32 + x * 2 / 3;
            int to = (y + 16) * 64 + x + 16;
            int color = (frame[from / 2] >> (4 * (from & 1))) & 15;
            dest[to / 2] |= index[color] << (4 * (to & 1));
        }
    }
    return OUTPUT;
}
