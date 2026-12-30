/*
 * sdk/field_vram.c -- texture memory for the field's people past the DS's
 * (docs/field-vram.md).
 *
 * The field gives its textures three banks of VRAM (384 KiB) and its
 * palettes one (16 KiB), and the map, its props and its people share them.
 * The game's zones were made to fit.  A mod that adds people with sheets of
 * their own runs out of it, and the game does not check: the sheet's slot
 * comes back as -1 and is used as an index.
 *
 * The people's sheets go into the memory behind the end of those banks
 * first (bw_vram_spare, sdk/dsmem.h), which the DS has no bank left for and
 * the renderer can address: the texture space's fourth slot and the palette
 * space's second.  Only when it is full does a sheet take the game's own
 * memory, so the map and the encounter effects have more of it than on the
 * DS.  stubs/ov/patch_ov021_fldmmdl_blact.c is the caller.
 *
 * A key is what the game's own VRAM manager hands out (NNS_GfdAllocTexVram):
 * the size over 16 in the high half, the address over 8 in the low one (a
 * palette's size is over 8).  Its address says whose it is.
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "dsmem.h"
#include "port.h"

#define TEX_UNIT  0x100u
#define PAL_UNIT  0x20u
#define UNITS_MAX 512u

typedef struct Pool {
    int kind;
    u32 unit, size_shift;
    u16 run[UNITS_MAX];             /* units of the block that starts here */
    u8 used[UNITS_MAX];
} Pool;

static Pool g_tex = { BW_VSLOT_TEX, TEX_UNIT, 4u, { 0 }, { 0 } };
static Pool g_pal = { BW_VSLOT_TEXPAL, PAL_UNIT, 3u, { 0 }, { 0 } };
/* Additional field images live outside the emulated banks. A paired
 * texture and palette ID identifies the slot in the renderer. The palette
 * range starts beyond the six physical palette banks. */
#define EXT_COUNT 64u
#define EXT_TEX   0xFFC0u
#define EXT_PAL   0x1F00u
#define EXT_KEY   0xF17D0000u
typedef struct FieldImage {
    u8 *pixels;
    u32 bytes, code;
    u8 palette[32];
} FieldImage;
static FieldImage extended[EXT_COUNT];
extern const u8 *bw_ow_wide_sheet(u32 code) __attribute__((weak));
extern u32 bw_ow_follower(u32, int) __attribute__((weak));

static int field_image(u32 code, const u8 *src, u32 bytes, const void *palette, u32 *tex, u32 *pal)
{
    for (u32 i = 0; i < EXT_COUNT; i++) {
        FieldImage *image = &extended[i];
        if (image->pixels) continue;
        image->pixels = malloc(bytes);
        if (!image->pixels) return 0;
        memcpy(image->pixels, src, bytes);
        memcpy(image->palette, palette, 32);
        image->bytes = bytes;
        image->code = code;
        *tex = EXT_KEY | (EXT_TEX + i);
        *pal = EXT_KEY | ((EXT_PAL + i) << 1);
        return 1;
    }
    return 0;
}

int eidos_field_image_read(u32 texture, u32 palette, u8 *pixels, u32 bytes, u8 *colours)
{
    u32 i = texture - EXT_TEX;
    if (i >= EXT_COUNT || palette != EXT_PAL + i || !extended[i].pixels) return 0;
    const FieldImage *image = &extended[i];
    u32 copy = bytes < image->bytes ? bytes : image->bytes;
    memcpy(pixels, image->pixels, copy);
    memset(pixels + copy, 0, bytes - copy);
    memcpy(colours, image->palette, 32);
    return 1;
}

static int g_held;                  /* blocks in use, both pools */

/* First fit; copies `bytes` in and returns the key, or 0 when there is no room. */
static u32 pool_put(Pool *p, const void *src, u32 bytes)
{
    u32 base, size, units, need = (bytes + p->unit - 1u) / p->unit, i, n = 0;
    u8 *mem = bw_vram_spare(p->kind, &base, &size);

    if (mem == NULL || need == 0u) {
        return 0;
    }
    units = size / p->unit;
    for (i = 0; i < units; i++) {
        n = p->used[i] ? 0u : n + 1u;
        if (n == need) {
            u32 first = i + 1u - need;

            memset(&p->used[first], 1, need);
            p->run[first] = (u16)need;
            memcpy(mem + first * p->unit, src, bytes);
            g_held++;
            return ((need * p->unit) >> p->size_shift) << 16 | (base + first * p->unit) >> 3;
        }
    }
    return 0;
}

/* 1 when the key is one of this pool's (freed now); 0 for the game's own memory. */
static int pool_free(Pool *p, u32 key)
{
    u32 base, size, at = (key & 0xFFFFu) << 3;

    if (bw_vram_spare(p->kind, &base, &size) == NULL || at < base || at - base >= size) {
        return 0;
    }
    at = (at - base) / p->unit;
    if (p->run[at] != 0u) {
        memset(&p->used[at], 0, p->run[at]);
        p->run[at] = 0;
        g_held--;
    }
    return 1;
}

/* The field makes its table of sheets: none is held, whatever the last field left. */
void eidos_field_vram_reset(void)
{
    for (u32 i = 0; i < EXT_COUNT; i++) free(extended[i].pixels);
    memset(extended, 0, sizeof extended);
    memset(g_tex.used, 0, sizeof(g_tex.used));
    memset(g_tex.run, 0, sizeof(g_tex.run));
    memset(g_pal.used, 0, sizeof(g_pal.used));
    memset(g_pal.run, 0, sizeof(g_pal.run));
    g_held = 0;
    bw_vram_spare_map(0);
}

/* A sheet and its palette into the spare memory: both or neither. */
int eidos_field_vram_put(const void *tex, u32 tex_bytes, const void *pal, u32 pal_bytes, u32 *tex_key, u32 *pal_key)
{
    u32 t = pool_put(&g_tex, tex, tex_bytes), p;

    if (t == 0u) {
        if (tex_bytes && pal_bytes == 32 && bw_ow_follower && bw_ow_follower(0, 0))
            return field_image(0, tex, tex_bytes, pal, tex_key, pal_key);
        return 0;
    }
    p = pool_put(&g_pal, pal, pal_bytes);
    if (p == 0u) {
        pool_free(&g_tex, t);
        return 0;
    }
    bw_vram_spare_map(1);
    *tex_key = t;
    *pal_key = p;
    return 1;
}

/* Keep only the selected 96x80 pose in a 128x128 texture. */
int eidos_field_vram_follower(u32 code, const u8 *atlas, u32 *tex, u32 *pal)
{
    return field_image(code, atlas, 8192, atlas + 65536, tex, pal);
}

int eidos_field_follower_pose(u32 key, u32 frame)
{
    u32 i = key - (EXT_KEY | EXT_TEX);
    if (i >= EXT_COUNT || frame >= 12 || !extended[i].code || !bw_ow_wide_sheet) return 0;
    const u8 *sheet = bw_ow_wide_sheet(extended[i].code);
    if (!sheet) return 0;
    memcpy(extended[i].pixels, sheet + frame * 80 * 64, 80 * 64);
    return 1;
}

/* 1 when the keys were this file's: the game's manager must not see them. */
int eidos_field_vram_free(u32 tex_key, u32 pal_key)
{
    u32 i = tex_key - (EXT_KEY | EXT_TEX);
    if (i < EXT_COUNT && pal_key == (EXT_KEY | ((EXT_PAL + i) << 1))) {
        free(extended[i].pixels);
        memset(&extended[i], 0, sizeof extended[i]);
        return 1;
    }
    if (!pool_free(&g_tex, tex_key)) {
        return 0;
    }
    pool_free(&g_pal, pal_key);
    if (g_held == 0) {
        bw_vram_spare_map(0);
    }
    return 1;
}

/* A sheet found no room anywhere, or no line in the table: its people stay unseen. */
void eidos_field_vram_full(u32 code)
{
    static int told;

    if (told < 20) {
        told++;
        fprintf(stderr, "eidos: no texture memory left for the overworld sprite %u: it is not shown\n", (unsigned)code);
    }
}
