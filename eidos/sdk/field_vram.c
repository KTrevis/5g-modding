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

/* 1 when the keys were this file's: the game's manager must not see them. */
int eidos_field_vram_free(u32 tex_key, u32 pal_key)
{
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
