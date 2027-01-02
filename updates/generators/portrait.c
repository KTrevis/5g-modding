// A trainer picture of HeartGold (a/0/5/8) as one member of Black's eight-member sets.
// Inputs: the part (0 to 7), then the archive and the picture's member for parts 0, 1 and 7.
// Parts 2 to 6 hold the cells and animations of a still pose. They are copied from another trainer.
#include "input.h"

enum { SIDE = 80, PIXELS = SIDE * SIDE / 2, TEXTURE = 256 * 128 / 2 };

static u32 word(const u8 *p) {
    u32 value;
    memcpy(&value, p, 4);
    return value;
}

static u8 *put(u8 *p, u32 value, int bytes) {
    memcpy(p, &value, bytes);
    return p + bytes;
}

static const u8 *member(const u8 *arc, u32 size, u32 id, u32 length) {
    if (size < 28 || memcmp(arc, "NARC", 4) || id >= word(arc + 24)) return NULL;
    u32 names = 16 + word(arc + 20);
    if (size < 8 || names > size - 8 || names < 28 + 8 * (id + 1)) return NULL;
    u32 skip = word(arc + names + 4);
    if (skip > size - names - 8) return NULL;
    u32 bank = names + skip + 8;
    u32 start = word(arc + 28 + 8 * id), end = word(arc + 32 + 8 * id);
    if (start > end || end > size - bank || end - start != length) return NULL;
    return arc + bank + start;
}

// Objects of the cell in storage order: x, y, width and height in tiles of 8 x 8.
static void decode(const u8 *tiles, u8 image[SIDE][SIDE]) {
    static const u8 body[6][4] = {{0,0,8,8}, {8,0,2,4}, {8,4,2,4}, {0,8,4,2}, {4,8,4,2}, {8,8,2,2}};
    for (int i = 0; i < 6; i++)
        for (int ty = 0; ty < body[i][3]; ty++) for (int tx = 0; tx < body[i][2]; tx++, tiles += 32)
            for (int k = 0; k < 64; k++)
                image[8 * (body[i][1] + ty) + k / 8][8 * (body[i][0] + tx) + k % 8] =
                    tiles[k / 2] >> (4 * (k & 1)) & 15;
}

static u8 *header(u8 *p, int linear) {
    u32 pixels = linear ? TEXTURE : PIXELS;
    // Small portraits keep the lengths that Black declares.
    memcpy(p, "RGCN\xff\xfe\x01\x01", 8);
    p = put(p + 8, linear ? 64 + pixels : 8240, 4);
    p = put(put(p, 16, 2), linear ? 2 : 1, 2);
    memcpy(p, "RAHC", 4);
    p = put(p + 4, linear ? 32 + pixels : 8224, 4);
    p = put(put(p, linear ? 16 : 10, 2), linear ? 32 : 10, 2);
    return put(put(put(put(put(p, 3, 4), 0, 4), linear, 4), pixels, 4), 24, 4);
}

// LZ11 stream made of literals only.
static u32 pack(const u8 *src, u32 size, u8 *out, u32 cap) {
    if (cap < 4 + size + (size + 7) / 8) return 0;
    u8 *p = put(out, size << 8 | 0x11, 4);
    for (u32 i = 0; i < size; i++) {
        if (i % 8 == 0) *p++ = 0;
        *p++ = src[i];
    }
    return p - out;
}

int generate(const u8 *p, u32 size, u8 *out, u32 cap) {
    const u8 *end = p + size;
    u32 length, n;
    const u8 *part = take(&p, end, &length);
    const u8 *arc = part && length == 4 ? take(&p, end, &n) : NULL;
    if (!arc || word(part) > 7) return 0;
    u32 kind = word(part);
    if (kind >= 2 && kind <= 6) {
        if (n > cap) return 0;
        memcpy(out, arc, n);
        return n;
    }
    const u8 *id = take(&p, end, &length);
    if (!id || length != 4) return 0;
    if (kind == 7) {
        const u8 *colors = member(arc, n, word(id) + 1, 552);
        if (!colors || memcmp(colors, "RLCN", 4) || cap < 72) return 0;
        memcpy(out, "RLCN\xff\xfe\x00\x01", 8);
        put(put(put(out + 8, 72, 4), 16, 2), 1, 2);
        memcpy(out + 16, "TTLP", 4);
        put(put(put(put(put(out + 20, 56, 4), 0xa0004, 4), 0, 4), 32, 4), 16, 4);
        memset(out + 40, 0, 2); // Transparent.
        memcpy(out + 42, colors + 42, 30);
        return 72;
    }
    const u8 *tiles = member(arc, n, word(id), 48 + PIXELS);
    if (!tiles || memcmp(tiles, "RGCN", 4)) return 0;
    static u8 image[SIDE][SIDE], file[64 + TEXTURE];
    decode(tiles + 48, image);
    memset(file, 0, sizeof file);
    u8 *pixels = header(file, kind);
    for (int y = 0; y < SIDE; y++) for (int x = 0; x < SIDE; x++) {
        // The small picture is stored by tiles, the texture by lines.
        int at = kind ? y * 256 + x : (y / 8 * 10 + x / 8) * 64 + y % 8 * 8 + x % 8;
        pixels[at / 2] |= image[y][x] << (4 * (at & 1));
    }
    if (!kind) return pack(file, 48 + PIXELS, out, cap);
    u8 *tail = pixels + TEXTURE;
    memcpy(tail, "SOPC", 4);
    put(put(put(put(tail + 4, 16, 4), 0, 4), 32, 2), 32, 2);
    return pack(file, sizeof file, out, cap);
}
