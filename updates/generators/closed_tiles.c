// Close tiles of a map block imported from HeartGold.
// Inputs: the imported block, then one `u32` tile index (row * 32 + column) per tile.
#include "input.h"

int generate(const u8 *p, u32 size, u8 *out, u32 cap) {
    const u8 *end = p + size;
    u32 n, m, grid;
    const u8 *block = take(&p, end, &n);
    if (!block || n < 20 || n > cap || memcmp(block, "WB", 2) || p == end) return 0;
    memcpy(&grid, block + 8, 4);
    const u32 cells = 4 + 32 * 32 * 8;
    static const u8 square[4] = {32, 0, 32, 0};
    if (n < cells || grid > n - cells || memcmp(block + grid, square, 4)) return 0;
    memcpy(out, block, n);
    while (p < end) {
        u32 tile;
        const u8 *value = take(&p, end, &m);
        if (!value || m != 4) return 0;
        memcpy(&tile, value, 4);
        if (tile >= 32 * 32) return 0;
        // Plain ground that blocks walking, after the two height fields.
        static const u8 closed[4] = {0, 0, 1, 0};
        memcpy(out + grid + 4 + tile * 8 + 4, closed, 4);
    }
    return n;
}
