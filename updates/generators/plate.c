#include "input.h"
/* DS tiles store two pixels per byte. The plate has a 32-tile header
 * and eight 32 x 64 slots centered vertically in a 256 x 80 panel. */
static int badge_pixel(const u8 *skin, int x, int y)
{
    if ((unsigned)x >= 256 || (unsigned)y >= 64) return 0;
    int tile = (x / 32) * 32 + (y / 8) * 4 + (x % 32) / 8;
    u8 pair = skin[32 * tile + (y % 8) * 4 + (x % 8) / 2];
    return (pair >> (4 * (x & 1))) & 15;
}

static void badge_plate(u8 *tiles, const u8 *skin)
{
    for (int y = 5; y < 75; ++y) {
        for (int x = 2; x < 255; ++x) {
            if (x == 127 || x == 128) continue;
            int tile = 32 + (y / 8) * 32 + x / 8;
            u8 *p = tiles + 32 * tile + (y % 8) * 4 + (x % 8) / 2;
            int shift = 4 * (x & 1), color = 2, v = y - 8;
            if (badge_pixel(skin, x, v)) color = 1;
            else if (badge_pixel(skin, x-1, v) || badge_pixel(skin, x+1, v) ||
                     badge_pixel(skin, x, v-1) || badge_pixel(skin, x, v+1)) color = 6;
            *p = (u8)((*p & ~(15 << shift)) | (color << shift));
        }
    }
}


int generate(const u8 *p, u32 size, u8 *out, u32 cap) {
    u32 n;
    const u8 *skin=take(&p,p+size,&n);
    if (!skin || n!=8448 || cap!=352*32) return 0;
    badge_plate(out,skin);
    return cap;
}
