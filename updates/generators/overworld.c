// A walking character of HeartGold (a/0/8/1) as a strip of twelve 32x32 poses.
// Inputs: the archive member, then the archive. Same pixels as assets/heartgold/sprite_library.py.
#include "narc.h"
#include "png.h"

enum { SIZE = 6760, POSES = 12, ROW = 1 + POSES * 16, BYTES = ROW * 32 };

static u32 half(const u8 *p) {
    return p[0] | p[1] << 8;
}

int generate(const u8 *p, u32 size, u8 *out, u32 cap) {
    // Black uses back, front, left, right, with idle before both steps.
    static const u8 order[POSES] = {0, 7, 8, 9, 11, 10, 2, 3, 1, 4, 5, 6};
    static u8 block[BYTES + 11];
    const u8 *end = p + size;
    u32 n;
    const u8 *id = take(&p, end, &n);
    if (!id || n != 4) return 0;
    const u8 *arc = take(&p, end, &n);
    const u8 *sheet = arc ? member(arc, n, word(id), SIZE) : NULL;
    if (!sheet || memcmp(sheet, "BTX0", 4)) return 0;
    u32 tex = word(sheet + 16);
    if (tex > SIZE - 60 || memcmp(sheet + tex, "TEX0", 4)) return 0;
    u32 table = tex + half(sheet + tex + 14);
    if (table > SIZE - 16 - 12 * 16 || sheet[table + 1] != 16) return 0;
    u32 start = word(sheet + tex + 20), colors = word(sheet + tex + 56);
    if (start > SIZE - tex || colors > SIZE - tex - 32) return 0;
    start += tex;
    colors += tex;

    // Sixteen names share twelve textures.
    u32 frames[POSES], count = 0;
    for (int i = 0; i < 16; i++) {
        u32 desc = word(sheet + table + 16 + 4 * 16 + 8 * i), pos = start + (desc & 65535) * 8, k = 0;
        // 32 x 32 pixels, 16 colours.
        if ((desc >> 20 & 63) != (2 | 2 << 3) || (desc >> 26 & 7) != 3 || pos > SIZE - 512) return 0;
        while (k < count && frames[k] != pos) k++;
        if (k < count) continue;
        if (count == POSES) return 0;
        frames[count++] = pos;
    }
    if (count != POSES) return 0;

    for (int y = 0; y < 32; y++) for (int pose = 0; pose < POSES; pose++) for (int x = 0; x < 16; x++) {
        u8 pair = sheet[frames[order[pose]] + y * 16 + x];
        // PNG stores the left pixel in the high bits.
        block[7 + y * ROW + 1 + pose * 16 + x] = pair << 4 | pair >> 4;
    }
    u8 rgb[48];
    for (int i = 0; i < 16; i++) for (int j = 0; j < 3; j++)
        rgb[3 * i + j] = (half(sheet + colors + 2 * i) >> (5 * j) & 31) << 3;
    return png(out, cap, POSES * 32, 32, 4, rgb, 16, block, BYTES);
}
