#include "input.h"

// Build the setup artwork before any local cartridge is available to the player.
// Input is the standard font's glyph array, followed by one ASCII caption.
int generate(const u8 *p, u32 size, u8 *out, u32 cap) {
    u32 n, length;
    const u8 *end = p + size;
    const u8 *font = take(&p, end, &n);
    const u8 *text = take(&p, end, &length);
    if (!font || !text || n < 95 * 48 || cap < 15) return 0;
    u32 width = cap / 15, x = 0;
    memset(out, 0, cap);
    for (u32 j = 0; j < length; j++) {
        if (text[j] < 32 || text[j] > 126) return 0;
        const u8 *cell = font + (text[j] - 32) * 48;
        if (x + 12 > width) return 0;
        for (u32 i = 0; i < 180; i++) {
            int col = (int)x + (int8_t)cell[0] + (int)(i % 12);
            if (col >= 0 && (u32)col < width && ((cell[3+i/4] >> (6-2*(i%4))) & 3) == 1)
                out[(i/12)*width + col] = 1;
        }
        x += cell[2];
    }
    return x;
}
