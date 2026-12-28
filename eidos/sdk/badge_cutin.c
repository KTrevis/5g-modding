/*
 * sdk/badge_cutin.c -- the badge cut-in of the game with a region's badges.
 *
 * Eight models of a/1/1/5 (sixteen: the case has a colour for each player)
 * hold one badge case each, whose joints, lid, flash and lights the game
 * animates. What names Unova's badges in them is:
 *   - the textures badge_01 to badge_08, one per place in the case. The new
 *     badge has four, which a pattern animation shows in turn: .1 the
 *     hollow, .4 the white flash, .3 the glow, .2 the badge;
 *   - the shapes under the last node, the badge that turns before the case.
 *
 * Both are made again here, from the player's own archive and the meshes of
 * `<region>.badges`, each time a cut-in starts. No model of the game, not
 * even a changed one, is written to a mod or a cache: a region only ships
 * its own badges.
 *
 * The names and dictionaries stay, since the animations bind by them. The
 * places are cut again as flat strips of one scale, so a badge that is as
 * wide as it is tall is not stretched like Unova's narrow ones could be.
 */
#include <math.h>
#include <stdlib.h>
#include <string.h>

#include "badge_cutin.h"
#include "port.h"
#include "vfs.h"

enum { TEX = 128, FINE = 256, COLORS = 256, BACK = 0x18C6 };   /* BACK: the case's lining */
enum { HOLLOW = 1, BADGE, GLOW, FLASH };                       /* badge_0N.1 to .4 */

/* The case's places in model units: left edge, right edge, half height. */
static const s16 k_place[BW_REGION_BADGES][3] = {
    {-20225, -15360, 6876}, {-15360, -10240, 6876}, {-10240, -5120, 6876}, {-5120, -740, 6876},
    {787, 5120, 6836}, {5120, 10240, 6836}, {10240, 15360, 6836}, {15360, 20178, 6836},
};
enum { TEXEL = 40, PLACE_W = 2050, PLACE_H = 2350, TURN = 6400 };

/* The palettes of its textures, as the 3D engine names them (16 bytes each): past the palette memory of the DS, and
 * before the followers' (sdk/field_vram.c). The engine reads those textures from the model itself. */
enum { VIDEO = 0x1800, VIDEO_END = 0x1F00 };

/* The two sets of sequences (table a/1/1/7), and the case model of each. */
static const u8 k_sequence[2][BW_REGION_BADGES] = {{2, 4, 5, 6, 7, 8, 9, 10}, {42, 43, 44, 45, 46, 47, 48, 49}};
static const u8 k_member[2][BW_REGION_BADGES] = {{17, 29, 33, 37, 41, 45, 49, 53},
                                                {148, 152, 156, 160, 164, 168, 172, 176}};

int bw_badge_of_sequence(int sequence)
{
    for (int i = 0; i < 2 * BW_REGION_BADGES; ++i)
        if (k_sequence[i / BW_REGION_BADGES][i % BW_REGION_BADGES] == sequence) return i % BW_REGION_BADGES;
    return -1;
}

/* ---- bytes and display lists ---- */

typedef struct { u8 *data; u32 size, cap; int bad; u32 ops, count; } Bytes;

static void add(Bytes *b, const void *p, u32 n)
{
    if (b->size + n > b->cap) {
        u32 cap = (b->size + n) * 2;
        u8 *data = realloc(b->data, cap);
        if (!data) { b->bad = 1; return; }
        b->data = data;
        b->cap = cap;
    }
    if (p) memcpy(b->data + b->size, p, n);
    else memset(b->data + b->size, 0, n);
    b->size += n;
}

static void put16(u8 *p, u32 v) { p[0] = (u8)v; p[1] = (u8)(v >> 8); }
static void put32(u8 *p, u32 v) { put16(p, v); put16(p + 2, v >> 16); }

/* A geometry command. Four opcodes share a word, their parameters follow. */
static void ge(Bytes *b, u32 op, const u32 *par, u32 n)
{
    if (b->count % 4 == 0) {
        b->ops = b->size;
        add(b, NULL, 4);
    }
    if (b->bad) return;
    b->data[b->ops + b->count++ % 4] = (u8)op;
    for (u32 i = 0; i < n; ++i) {
        u8 w[4];
        put32(w, par[i]);
        add(b, w, 4);
    }
}
static void ge1(Bytes *b, u32 op, u32 par) { ge(b, op, &par, 1); }
static void vertex(Bytes *b, int x, int y, int z)
{
    u32 par[2] = {((u32)x & 65535) | (u32)y << 16, (u32)z & 65535};
    ge(b, 0x23, par, 2);
}

/* ---- the resource dictionaries (names, then one record each) ---- */

typedef struct { const u8 *data, *names; u32 unit, count; } Dict;

static int dict(const u8 *m, u32 length, u32 at, Dict *d)
{
    if (at > length || length - at < 16) return 0;
    u32 records = at + bw_rd16(m + at + 6);
    d->count = m[at + 1];
    if (records + 4 > length) return 0;
    d->unit = bw_rd16(m + records);
    d->data = m + records + 4;
    d->names = m + records + bw_rd16(m + records + 2);
    return d->unit >= 4 && d->names >= d->data && (u32)(d->names - m) + 16 * d->count <= length &&
           (u32)(d->data - m) + d->unit * d->count <= length;
}

/* "badge_0N..." and "badge_anime", the new badge's material: its place, or -1. */
static int place_of(const u8 *name, int slot)
{
    if (memcmp(name, "badge_", 6)) return -1;
    if (!memcmp(name + 6, "anime", 5)) return slot;
    return name[6] == '0' && name[7] >= '1' && name[7] <= '8' ? name[7] - '1' : -1;
}

/* ---- the pictures of the places ---- */

typedef struct { float x, y, half_w, half_h, z; } Extent;

static Extent extent(const BwBadgeFace *f, u32 count)
{
    int lo[3] = {32767, 32767, 32767}, hi[3] = {-32768, -32768, -32768};
    for (u32 i = 0; i < count; ++i)
        for (int k = 0; k < 9; ++k) {
            int v = f[i].xyz[k];
            if (v < lo[k % 3]) lo[k % 3] = v;
            if (v > hi[k % 3]) hi[k % 3] = v;
        }
    return (Extent){(lo[0] + hi[0]) * .5f, (lo[1] + hi[1]) * .5f, (hi[0] - lo[0]) * .5f + 1,
                    (hi[1] - lo[1]) * .5f + 1, (lo[2] + hi[2]) * .5f};
}

static float smaller(float a, float b) { return a < b ? a : b; }

typedef struct {
    float depth[FINE * FINE];
    u8 fine[FINE * FINE * 4], rgb[TEX * TEX][3], cover[TEX * TEX];
    u8 far[TEX * TEX];          /* how much of the glow a texel has, 0 to 255 */
    u16 color[TEX * TEX];
} Canvas;

static void draw_place(Canvas *c, const BwBadgeFace *f, u32 count)
{
    Extent e = extent(f, count);
    float units = smaller(PLACE_W / e.half_w, PLACE_H / e.half_h);      /* model units to a mesh unit */
    bw_badge_raster(f, count, FINE, 12000 * units / TEXEL * FINE / TEX, e.x, e.y, 0, 0, c->fine, c->depth);
    for (int y = 0; y < TEX; ++y)
        for (int x = 0; x < TEX; ++x) {
            int sum[4] = {0};
            for (int k = 0; k < 4; ++k) {
                const u8 *p = c->fine + 4 * ((2 * y + k / 2) * FINE + 2 * x + k % 2);
                if (!p[3]) continue;
                for (int j = 0; j < 3; ++j) sum[j] += p[j];
                ++sum[3];
            }
            int i = y * TEX + x;
            c->cover[i] = (u8)(sum[3] * 255 / 4);
            for (int j = 0; j < 3; ++j) c->rgb[i][j] = (u8)(sum[3] ? sum[j] / sum[3] : 0);
        }
    enum { REACH = 11 };
    for (int y = 0; y < TEX; ++y)
        for (int x = 0; x < TEX; ++x) {
            int best = REACH * REACH;
            for (int v = -REACH; v <= REACH; ++v)
                for (int u = -REACH; u <= REACH; ++u) {
                    int d = u * u + v * v;
                    if (d < best && (unsigned)(x + u) < TEX && (unsigned)(y + v) < TEX &&
                        c->cover[(y + v) * TEX + x + u] > 127) best = d;
                }
            c->far[y * TEX + x] = (u8)(255 * (1 - sqrtf((float)best) / REACH));
        }
}

static int mix(int a, int b, int t) { return a + (b - a) * t / 255; }

static void paint(Canvas *c, int look)
{
    static const u8 back[3] = {49, 49, 49};
    for (int i = 0; i < TEX * TEX; ++i) {
        int x = i % TEX, y = i / TEX, out = 0;
        /* the hollow's lower right edge takes the light, its upper left one is in the shadow */
        int lit = x > 1 && y > 1 ? c->cover[i - 2 * TEX - 2] : 0;
        for (int k = 0; k < 3; ++k) {
            int v;
            if (look == HOLLOW) v = mix(mix(back[k], 92, lit), 2, c->cover[i]);
            else {
                v = mix(back[k], c->rgb[i][k], c->cover[i]);
                if (look == GLOW) v = mix(mix(back[k], 255, c->far[i] * 3 / 4), mix(v, 255, 150), c->cover[i]);
                if (look == FLASH) v = mix(back[k], 255, smaller(255, c->far[i] * 1.4f));
            }
            out |= (v * 31 + 127) / 255 << 5 * k;
        }
        c->color[i] = (u16)out;
    }
}

/* Median cut to `want` colours. Returns the bits of a texel it adds. */
typedef struct { u16 *at; int n; } Box;

static int g_channel;
static int by_channel(const void *a, const void *b)
{
    int x = *(const u16 *)a >> g_channel & 31, y = *(const u16 *)b >> g_channel & 31;
    return x != y ? x - y : *(const u16 *)a - *(const u16 *)b;
}

static int channel(const Box *b, int *shift)
{
    int best = 0;
    for (int s = 0; s < 15; s += 5) {
        int lo = 31, hi = 0;
        for (int i = 0; i < b->n; ++i) {
            int v = b->at[i] >> s & 31;
            if (v < lo) lo = v;
            if (v > hi) hi = v;
        }
        if (hi - lo > best) best = hi - lo, *shift = s;
    }
    return best;
}

static int reduce(const Canvas *c, int want, u8 *index, u8 *palette)
{
    u16 *all = malloc(32768 * sizeof *all);
    u8 *seen = calloc(32768, 1);
    if (!all || !seen) { free(all); free(seen); return 0; }
    int n = 0, count = 1;
    for (int i = 0; i < TEX * TEX; ++i)
        if (c->color[i] != BACK && !seen[c->color[i]]) seen[c->color[i]] = 1, all[n++] = c->color[i];
    Box box[COLORS] = {{all, n}};
    while (count < want - 1) {
        int pick = -1, wide = 0, shift = 0;
        for (int i = 0; i < count; ++i) {
            int s = 0, r = box[i].n > 1 ? channel(&box[i], &s) : 0;
            if (r > wide) wide = r, pick = i, shift = s;
        }
        if (pick < 0) break;
        Box *b = &box[pick];
        g_channel = shift;
        qsort(b->at, (size_t)b->n, sizeof *b->at, by_channel);
        box[count++] = (Box){b->at + b->n / 2, b->n - b->n / 2};
        b->n /= 2;
    }
    memset(palette, 0, (size_t)want * 2);
    put16(palette, BACK);               /* colour zero is the lining itself, so the places meet unseen */
    u8 *map = seen;
    for (int i = 0; i < count; ++i) {
        int sum[3] = {0}, out = 0;
        for (int j = 0; j < box[i].n; ++j) {
            for (int k = 0; k < 3; ++k) sum[k] += box[i].at[j] >> 5 * k & 31;
            map[box[i].at[j]] = (u8)(i + 1);
        }
        for (int k = 0; k < 3 && box[i].n; ++k) out |= (sum[k] + box[i].n / 2) / box[i].n << 5 * k;
        put16(palette + 2 * (i + 1), (u32)out);
    }
    map[BACK] = 0;
    for (int i = 0; i < TEX * TEX; ++i) {
        int v = map[c->color[i]];
        if (want > 16) index[i] = (u8)v;
        else index[i / 2] = (u8)(i & 1 ? index[i / 2] | v << 4 : v);
    }
    free(all);
    free(seen);
    return 1;
}

/* ---- the texture block ---- */

/* The bits of a format 2, 3 or 4 texel (4, 16 and 256 colours), or 0. */
static int texel_bits(u32 param)
{
    u32 format = param >> 26 & 7;
    return format >= 2 && format <= 4 ? 1 << (format - 1) : 0;
}

/* A 4-colour picture as a 16-colour one: VIDEO's palettes are past what a 4-colour texture can name. */
static void widen(const u8 *from, u32 size, u8 *to)
{
    for (u32 i = 0; i < size * 4; i += 2)
        to[i / 2] = (u8)((from[i / 4] >> i % 4 * 2 & 3) | (from[i / 4] >> (i % 4 * 2 + 2) & 3) << 4);
}

static u32 blocks(u32 size) { return (size + 15) & ~15u; }

static int make_textures(const u8 *tex, u32 length, const BwBadgeFace *faces, const u32 *first, int slot,
                         u32 owned, Bytes *out)
{
    if (length < 60 || memcmp(tex, "TEX0", 4)) return 0;
    Dict t, p;
    u32 tex_dict = bw_rd16(tex + 14), pal_dict = bw_rd16(tex + 52);
    u32 texels = bw_rd32(tex + 20), colors = bw_rd32(tex + 56);
    if (bw_rd16(tex + 28) || !dict(tex, length, tex_dict, &t) || !dict(tex, length, pal_dict, &p) ||
        t.unit != 8 || texels > length || colors > length) return 0;
    Canvas *c = malloc(sizeof *c);
    Bytes a = {0}, b = {0};
    int ok = c != NULL, drawn = -1;
    add(out, tex, texels);
    for (u32 i = 0; ok && i < t.count; ++i) {
        const u8 *name = t.names + 16 * i;
        u8 *record = out->data + (t.data - tex) + 8 * i;
        int place = place_of(name, slot);
        u32 param = bw_rd32(record), size = 0, pal_size = 0, from = 0, pal_from = 0;
        /* the palette of a texture is its name and "_pl" */
        u32 q = 0;
        size_t len = strnlen((const char *)name, 13);
        while (q < p.count && (memcmp(p.names + 16 * q, name, len) || memcmp(p.names + 16 * q + len, "_pl", 3))) ++q;
        if (q == p.count) { ok = 0; break; }
        u8 *pal_record = out->data + (p.data - tex) + p.unit * q;
        u8 index[TEX * TEX], palette[COLORS * 2];
        const u8 *src = index, *pal_src = palette;
        if (place >= 0) {
            if (drawn != place) draw_place(c, faces + first[place], first[place + 1] - first[place]);
            drawn = place;
            int look = place == slot ? name[9] - '0' : owned >> place & 1 ? BADGE : HOLLOW;
            if (look < HOLLOW || look > FLASH) { ok = 0; break; }
            int want = place == slot && look == BADGE ? 256 : 16;
            paint(c, look);
            ok = reduce(c, want, index, palette);
            size = (u32)(want > 16 ? TEX * TEX : TEX * TEX / 2);
            pal_size = (u32)want * 2;
            param = 4u << 20 | 4u << 23 | (want > 16 ? 4u : 3u) << 26;      /* 128 x 128, held at the edges */
            put32(record + 4, 0x80000000u | TEX << 11 | TEX);
        } else if (!memcmp(name, "gym", 3)) {
            /* the turning badge: its faces have their own colours */
            memset(index, 0, 32);
            memset(palette, 255, 32);
            size = pal_size = 32;
            param = 3u << 26;                                               /* 8 x 8 */
            put32(record + 4, 0x80000000u | 8 << 11 | 8);
        } else {
            u32 w = 8u << (param >> 20 & 7), h = 8u << (param >> 23 & 7);
            int bits = texel_bits(param);
            size = w * h * (u32)bits / 8;
            pal_size = bits == 2 ? 8 : bits == 4 ? 32 : 512;
            from = texels + (param & 65535) * 8;
            pal_from = colors + bw_rd16(pal_record) * 8u;
            if (!bits || from > length || size > length - from || pal_from > length) { ok = 0; break; }
            if (pal_size > length - pal_from) pal_size = length - pal_from;
            src = tex + from;
            pal_src = tex + pal_from;
            if (bits == 2) {
                if (size * 2 > sizeof index) { ok = 0; break; }
                widen(src, size, index);
                memset(palette, 0, 32);
                memcpy(palette, pal_src, pal_size);
                src = index;
                pal_src = palette;
                size *= 2;
                pal_size = 32;
                param = (param & ~(7u << 26)) | 3u << 26;
            }
        }
        put32(record, (param & 0xFFFF0000u) | a.size / 8);
        put16(pal_record, b.size / 8);
        if (p.unit >= 4) put16(pal_record + 2, 0);
        add(&a, src, size);
        add(&a, NULL, blocks(size) - size);
        add(&b, pal_src, pal_size);
        add(&b, NULL, blocks(pal_size) - pal_size);
    }
    /* a palette no texture names stays at the first one */
    for (u32 i = 0; ok && i < p.count; ++i) {
        u8 *at = out->data + (p.data - tex) + p.unit * i;
        if (bw_rd16(at) * 8u >= b.size) put16(at, 0);
    }
    ok = ok && !a.bad && !b.bad && a.size / 8 < 65536 && b.size <= (VIDEO_END - VIDEO) * 16;
    if (ok) {
        add(out, a.data, a.size);
        add(out, b.data, b.size);
        ok = !out->bad;
    }
    if (ok) {
        u8 *h = out->data;
        put32(h + 4, out->size);
        put16(h + 12, a.size / 8);
        put32(h + 36, texels + a.size);
        put32(h + 40, texels + a.size);
        put16(h + 48, 0);                   /* no palette memory to allocate or free */
        put32(h + 56, texels + a.size);
        /* Marked as loaded, so the game binds the model and copies nothing. Its keys have no size: nothing is freed. */
        put32(h + 8, 0);
        put16(h + 16, bw_rd16(h + 16) | 1);
        put32(h + 44, VIDEO * 2);
        put16(h + 50, bw_rd16(h + 50) | 1);
    }
    free(a.data);
    free(b.data);
    free(c);
    return ok;
}

/* ---- the model block ---- */

static void place_shape(Bytes *b, int place)
{
    static const s16 rows[] = {0, 1536, -1536, 0};      /* the case's other faces have a corner on these */
    const s16 *p = k_place[place];
    ge1(b, 0x40, 3);
    ge1(b, 0x20, 0x7FFF);
    for (int i = 0; i < 8; ++i) {
        int right = !(i & 1), x = p[right], row = i / 2;
        int y = row == 0 ? p[2] : row == 3 ? -p[2] : rows[row];
        int u = (2 * x - p[0] - p[1]) * 8 / TEXEL + TEX * 8, v = TEX * 8 - y * 16 / TEXEL;
        ge1(b, 0x22, ((u32)u & 65535) | (u32)v << 16);
        vertex(b, x, y, 0);
    }
    ge(b, 0x41, NULL, 0);
}

static u32 shade(const u8 *rgb, int per)
{
    u32 out = 0;
    for (int k = 0; k < 3; ++k) out |= (u32)(rgb[k] * 31 * per / 25500) << 5 * k;
    return out;
}

static void badge_shape(Bytes *b, const BwBadgeFace *f, u32 count)
{
    Extent e = extent(f, count);
    float scale = TURN / (e.half_w > e.half_h ? e.half_w : e.half_h);
    u32 last_color = 0xFFFFFFFFu, last_shine = 0xFFFFFFFFu;
    ge1(b, 0x40, 0);
    ge1(b, 0x22, 0);
    /* A tight highlight: a face glints as it turns past the light, and keeps its colour otherwise. */
    u32 table[32] = {0};
    for (int i = 0; i < 128; ++i) table[i / 4] |= (u32)(255 * powf(i / 127.f, 12)) << 8 * (i % 4);
    ge(b, 0x34, table, 32);
    for (u32 i = 0; i < count; ++i) {
        const s16 *v = f[i].xyz;
        float p[3] = {(float)v[3] - v[0], (float)v[4] - v[1], (float)v[5] - v[2]};
        float q[3] = {(float)v[6] - v[0], (float)v[7] - v[1], (float)v[8] - v[2]};
        float n[3] = {p[1]*q[2] - p[2]*q[1], p[2]*q[0] - p[0]*q[2], p[0]*q[1] - p[1]*q[0]};
        float len = sqrtf(n[0]*n[0] + n[1]*n[1] + n[2]*n[2]);
        if (len < 1) continue;
        u32 color = shade(f[i].rgb, 58) | shade(f[i].rgb, 36) << 16;
        u32 shine = 0x8000u | (f[i].metal ? 0x5AD6 : 0x39CE);      /* through the table above */
        if (color != last_color) ge1(b, 0x30, last_color = color);
        if (shine != last_shine) ge1(b, 0x31, last_shine = shine);
        u32 normal = 0;
        for (int k = 0; k < 3; ++k) normal |= ((u32)(int)lrintf(n[k] / len * 511) & 1023) << 10 * k;
        ge1(b, 0x21, normal);
        for (int k = 0; k < 9; k += 3)
            vertex(b, (int)lrintf((v[k] - e.x) * scale), (int)lrintf((v[k + 1] - e.y) * scale),
                   (int)lrintf((v[k + 2] - e.z) * scale));
    }
    ge(b, 0x41, NULL, 0);
}

/* The render commands' lengths, their flags aside (NNSi_G3dFuncSbcTable). */
static u32 command_size(const u8 *c)
{
    static const u8 size[] = {1, 1, 3, 2, 2, 2, 4, 2, 2, 0, 0, 1};
    u32 op = c[0] & 31, flags = c[0] >> 5;
    if (op >= sizeof size || !size[op]) return 0;
    if (op >= 6 && op <= 8) return size[op] + (flags == 3 ? 2u : flags ? 1u : 0u);
    return size[op];
}

static int make_model(const u8 *model, u32 length, const BwBadgeFace *faces, const u32 *first, int slot, Bytes *out)
{
    Dict models, nodes, materials, shapes;
    if (length < 16 || memcmp(model, "MDL0", 4) || !dict(model, length, 8, &models) || models.count != 1) return 0;
    u32 at = bw_rd32(models.data);
    if (at > length || length - at < 64) return 0;
    u32 sbc = at + bw_rd32(model + at + 4), mat = at + bw_rd32(model + at + 8), shp = at + bw_rd32(model + at + 12);
    if (sbc > mat || mat > shp || shp > length || !dict(model, length, at + 64, &nodes) || !nodes.count ||
        !dict(model, length, mat + 4, &materials) || !dict(model, length, shp, &shapes)) return 0;
    /* Keep all before the display lists: they are the last part of the block. */
    u32 lists = length;
    for (u32 i = 0; i < shapes.count; ++i) {
        u32 s = shp + bw_rd32(shapes.data + shapes.unit * i);
        if (s > length || length - s < 16) return 0;
        u32 list = s + bw_rd32(model + s + 8);
        if (list < lists) lists = list;
    }
    add(out, model, lists);
    int node = -1, material = -1, turning = 0, places = 0;
    for (u32 c = sbc; !out->bad;) {
        if (c >= mat) return 0;
        const u8 *cmd = model + c;
        u32 op = cmd[0] & 31, n = command_size(cmd);
        if (op == 1) break;
        if (!n || c + n > mat) return 0;
        if (op == 2) node = cmd[1];
        if (op == 4) material = cmd[1];
        if (op == 5) {
            if (cmd[1] >= shapes.count || material < 0 || (u32)material >= materials.count) return 0;
            u32 s = shp + bw_rd32(shapes.data + shapes.unit * cmd[1]);
            u32 m = mat + bw_rd32(materials.data + materials.unit * (u32)material);
            const u8 *name = materials.names + 16 * material;
            int place = place_of(name, slot);
            if (m > lists || lists - m < 24) return 0;
            Bytes list = {0};
            if (place >= 0) {
                place_shape(&list, place);
                put32(out->data + m + 20, bw_rd32(out->data + m + 20) & ~0xF0000u);    /* do not repeat */
                places |= 1 << place;
            } else if (node == (int)nodes.count - 1 && !turning++) {
                badge_shape(&list, faces + first[slot], first[slot + 1] - first[slot]);
                put32(out->data + m + 12, bw_rd32(out->data + m + 12) | 3);             /* two lights */
            } else if (node == (int)nodes.count - 1) {
                memset(out->data + c, 0, 2);            /* the one shape has the whole badge */
            } else {
                u32 from = s + bw_rd32(model + s + 8), size = bw_rd32(model + s + 12);
                if (from > length || size > length - from) return 0;
                add(&list, model + from, size);
            }
            if (list.size) {
                put32(out->data + s + 8, out->size - s);
                put32(out->data + s + 12, list.size);
                add(out, list.data, list.size);
            }
            out->bad |= list.bad;
            free(list.data);
        }
        c += n;
    }
    if (out->bad || !turning || places != 255) return 0;
    put32(out->data + 4, out->size);
    put32(out->data + at, out->size - at);
    put32(out->data + at + 16, out->size - at);
    return 1;
}

u8 *bw_badge_case_model(const u8 *model, u32 length, const BwBadgeFace *faces, const u32 first[BW_REGION_BADGES + 1],
                        int slot, u32 owned, u32 *size)
{
    if (!model || length < 24 || memcmp(model, "BMD0", 4) || bw_rd16(model + 14) != 2 ||
        (unsigned)slot >= BW_REGION_BADGES) return NULL;
    u32 mdl = bw_rd32(model + 16), tex = bw_rd32(model + 20);
    if (mdl != 24 || tex <= mdl || tex >= length) return NULL;
    Bytes out = {0}, m = {0}, t = {0};
    if (make_model(model + mdl, tex - mdl, faces, first, slot, &m) &&
        make_textures(model + tex, length - tex, faces, first, slot, owned, &t)) {
        add(&out, model, mdl);
        add(&out, m.data, m.size);
        add(&out, t.data, t.size);
        if (!out.bad) {
            put32(out.data + 8, out.size);
            put32(out.data + 20, mdl + m.size);
        }
    }
    free(m.data);
    free(t.data);
    if (out.bad) {
        free(out.data);
        return NULL;
    }
    *size = out.size;
    return out.data;
}

/* ---- the archive, while a cut-in runs ---- */

static u8 *g_case;
static u32 g_case_size, g_case_member;

int bw_badge_cutin_active(void) { return g_case != NULL; }

void bw_badge_cutin_end(void)
{
    free(g_case);
    g_case = NULL;
}

int bw_badge_cutin_texture(u32 texture, u32 palette, u8 *texels, u32 size, u8 *colors, u32 color_size)
{
    if (!g_case || palette < VIDEO || palette >= VIDEO_END) return 0;
    const u8 *tex = g_case + bw_rd32(g_case + 20);
    u32 texel_end = bw_rd32(tex + 56), color_end = bw_rd32(tex + 4);
    u32 from = bw_rd32(tex + 20) + texture * 8, color_from = texel_end + (palette - VIDEO) * 16;
    if (from > texel_end || size > texel_end - from || color_from > color_end || color_size > color_end - color_from)
        return 0;
    memcpy(texels, tex + from, size);
    memcpy(colors, tex + color_from, color_size);
    return 1;
}

int bw_badge_cutin_begin(const char *key, int slot, u32 owned, int female)
{
    bw_badge_cutin_end();
    if (!key || (unsigned)slot >= BW_REGION_BADGES) return -1;
    u32 first[BW_REGION_BADGES + 1], size, length;
    const u8 *model;
    BwBadgeFace *faces = malloc(BW_BADGE_FACES * sizeof *faces);
    u8 *image = NULL;
    if (faces && bw_badge_load(key, faces, first) && (image = bw_vfs_archive_copy("a/1/1/5", &size)) != NULL) {
        g_case_member = k_member[!!female][slot];
        if (!bw_narc_member(image, size, g_case_member, &model, &length))
            g_case = bw_badge_case_model(model, length, faces, first, slot, owned, &g_case_size);
    }
    free(image);
    free(faces);
    return g_case ? k_sequence[!!female][slot] : -1;
}

u8 *bw_badge_cutin_archive(const char *rel, u32 *size)
{
    if (!g_case || strcmp(rel, "a/1/1/5")) return NULL;
    u32 length;
    u8 *out = NULL, *image = bw_vfs_archive_copy(rel, &length);
    u32 count = image ? bw_narc_count(image, length) : 0;
    const u8 **data = count <= BW_NARC_MAX_MEMBERS ? calloc(count + 1, sizeof *data) : NULL;
    u32 *sizes = calloc(count + 1, sizeof *sizes);
    int ok = data && sizes && g_case_member < count && count <= BW_NARC_MAX_MEMBERS;
    for (u32 i = 0; ok && i < count; ++i) ok = !bw_narc_member(image, length, i, &data[i], &sizes[i]);
    if (ok) {
        data[g_case_member] = g_case;
        sizes[g_case_member] = g_case_size;
        if (bw_narc_pack(data, sizes, count, NULL, 0, &out, size)) out = NULL;
    }
    free(data);
    free(sizes);
    free(image);
    return out;
}
