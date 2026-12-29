#include "input.h"

static u32 half(const u8 *p) { return p[0] | p[1] << 8; }

// NCGR characters, NSCR screen and NCLR palette from a DS title layer.
int generate(const u8 *p, u32 size, u8 *out, u32 cap) {
    u32 a, b, c;
    const u8 *end = p + size;
    const u8 *tiles = take(&p, end, &a);
    const u8 *map = take(&p, end, &b);
    const u8 *colors = take(&p, end, &c);
    if (!tiles || !map || !colors || a < 48 || b < 36+32*24*2 || c < 552 ||
        memcmp(tiles,"RGCN",4) || memcmp(map,"RCSN",4) || memcmp(colors,"RLCN",4) ||
        tiles[28] != 4 || cap < 256*192*4) return 0;
    for (u32 y = 0; y < 192; ++y) {
        for (u32 x = 0; x < 256; ++x) {
            u32 cell = half(map+36+2*(y/8*32+x/8));
            u32 u = (x & 7) ^ ((cell & 1024) ? 7 : 0);
            u32 v = (y & 7) ^ ((cell & 2048) ? 7 : 0);
            u32 offset = 48 + (cell & 1023)*64 + 8*v + u;
            u32 index = offset < a ? tiles[offset] : 0;
            u32 rgb = half(colors+40+index*2);
            for (int k = 0; k < 3; k++) *out++ = ((rgb >> (5*k)) & 31)*255/31;
            *out++ = index ? 255 : 0;
        }
    }
    return 256*192*4;
}
