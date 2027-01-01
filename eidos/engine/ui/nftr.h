#pragma once
/* Shared with the launcher, which reads font 0 before the game VFS starts. */
#include <stdlib.h>
#include "game_mem.h"

typedef struct UiFontData {
    u8  *data;              /* the whole NFTR member                       */
    u32  size;
    u16 *map;               /* code point -> glyph, 0xFFFF none            */
    int  cell_w, cell_h, cell_size, bpp;
    u32  glyph_count, glyph_off;
    int  tried;             /* a load was attempted                        */
    int  ok;
    u8   ugrave[64];        /* the small font's u-grave, made (small_fix)  */
    int  has_ugrave;
    u8   extra[3][64];      /* the port's own marks, made (port_marks)     */
    int  has_extra[3];
    u8 sign[0x28 + 8][32];
    u8 has_sign[0x28 + 8];
} UiFontData;

/* Parse `data` into f (f->data and f->size are the caller's to set). */
static int font_parse(UiFontData *f, const u8 *data, u32 size)
{
    u32 finf, cglp, cmap, glen, off, guard;
    u16 *map;

    if (size < 0x30 || memcmp(data, "RTFN", 4) != 0) {
        return -1;
    }
    finf = le16(data + 0x0C);
    if (finf + 0x1C > size || memcmp(data + finf, "FNIF", 4) != 0) {
        return -1;
    }
    cglp = le32(data + finf + 8 + 8);
    cmap = le32(data + finf + 8 + 16);
    if (cglp < 8 || cglp > size - 8 || memcmp(data + cglp - 8, "PLGC", 4) != 0) {
        return -1;
    }
    f->cell_w = data[cglp];
    f->cell_h = data[cglp + 1];
    f->cell_size = (int)le16(data + cglp + 2);
    f->bpp = (int)le16(data + cglp + 6);
    if (f->cell_w == 0 || f->cell_h == 0 || f->bpp != 2 ||
        f->cell_size != 3 + (f->cell_w * f->cell_h * f->bpp + 7) / 8) {
        return -1;
    }
    glen = le32(data + cglp - 4) - 8 - 8;
    f->glyph_off = cglp + 8;
    if (glen > size - f->glyph_off) {
        return -1;
    }
    f->glyph_count = glen / (u32)f->cell_size;

    map = (u16 *)malloc(0x10000u * sizeof(u16));
    if (map == NULL) {
        return -1;
    }
    memset(map, 0xFF, 0x10000u * sizeof(u16));
    off = cmap;
    for (guard = 0; off != 0 && guard < 64; guard++) {
        const u8 *b;
        u32 first, last, method, next, c;

        if (off < 8 || off > size - 12 || memcmp(data + off - 8, "PAMC", 4) != 0) {
            break;
        }
        b = data + off;
        first = le16(b);
        last = le16(b + 2);
        method = le16(b + 4);
        next = le32(b + 8);
        if (method == 0 && off + 14 <= size) {
            u32 base = le16(b + 12);
            for (c = first; c <= last; c++) {
                if (map[c] == 0xFFFF) {
                    map[c] = (u16)(base + (c - first));
                }
            }
        } else if (method == 1 && last >= first &&
                   off + 12 + (last - first + 1) * 2 <= size) {
            for (c = first; c <= last; c++) {
                u32 g = le16(b + 12 + (c - first) * 2);
                if (g != 0xFFFF && map[c] == 0xFFFF) {
                    map[c] = (u16)g;
                }
            }
        } else if (method == 2 && off + 14 <= size) {
            u32 n = le16(b + 12), i;
            if (off + 14 + n * 4 <= size) {
                for (i = 0; i < n; i++) {
                    u32 ch = le16(b + 14 + i * 4), g = le16(b + 16 + i * 4);
                    if (map[ch] == 0xFFFF) {
                        map[ch] = (u16)g;
                    }
                }
            }
        }
        off = next;
    }
    f->map = map;
    return 0;
}
