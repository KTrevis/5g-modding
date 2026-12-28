/*
 * engine/ui/panel_art.c -- pictures and grounds for a mod's window
 * (Mod.Game.FieldPanel): the game's archives supply every pixel, a mod's
 * replaced members included.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "assets.h"
#include "g3d.h"
#include "panel_art.h"
#include "theme.h"
#include "ui.h"

enum { ART_CACHE = 24, ART_PATH = 16 };

typedef struct {
    char path[ART_PATH];
    int image, palette, tw, th, used;
    UiImage picture;            /* rgba NULL: tried, and there is none */
} Art;

static Art art[ART_CACHE];
static u32 art_generation;

static u8 *tiles_picture(const Art *a)
{
    u32 size = 0, psize = 0;
    u8 *chr = ui_path_member(a->path, (u32)a->image, &size), *out = NULL;
    u8 *clr = ui_path_member(a->path, (u32)a->palette, &psize);
    u32 need = 0x30u + (u32)(a->tw * a->th) * 32u;

    if (chr && clr && size >= need && psize >= 0x28u + 32u &&
        !memcmp(chr, "RGCN", 4) && !memcmp(clr, "RLCN", 4)) {
        u16 colors[16];
        for (int i = 0; i < 16; i++) colors[i] = (u16)(clr[0x28 + 2*i] | clr[0x29 + 2*i] << 8);
        out = ui_decode_4bpp(chr + 0x30, a->tw, a->th, colors, a->tw * 8, a->th * 8);
    }
    free(chr);
    free(clr);
    return out;
}

static u8 *texture_picture(const Art *a, int *w, int *h)
{
    u32 size = 0, bs = 0;
    u8 *data = ui_path_member(a->path, (u32)a->image, &size), *out = NULL;
    const u8 *block;
    G3dTex0 table;
    G3dTexture tex;

    if (!data) return NULL;
    memset(&tex, 0, sizeof tex);
    block = g3d_container_block(data, size, "TEX0", &bs);
    if (block && !g3d_tex0_parse(&table, block, bs) && !g3d_tex0_decode(&table, 0, &tex) && tex.rgba) {
        size_t bytes = (size_t)tex.width * (size_t)tex.height * 4u;
        *w = (int)tex.width;
        *h = (int)tex.height;
        if ((out = (u8 *)malloc(bytes)) != NULL) memcpy(out, tex.rgba, bytes);
    }
    g3d_texture_free(&tex);
    free(data);
    return out;
}

const UiImage *ui_panel_picture(const char *path, int image, int palette, int tw, int th)
{
    static u32 clock;
    Art *a = art;

    /* Numbered archives only ("a/1/8/0"): no other file can be named. */
    if (strlen(path) != 7 || path[0] != 'a') return NULL;
    for (int i = 1; i < 7; i++)
        if (i & 1 ? path[i] != '/' : path[i] < '0' || path[i] > '9') return NULL;
    if (tw < 0 || tw > 32 || th < 0 || th > 32 || !tw != !th) return NULL;
    if (art_generation != eidos_ui_data_generation()) {
        art_generation = eidos_ui_data_generation();
        for (int i = 0; i < ART_CACHE; i++) free((void *)art[i].picture.rgba);
        memset(art, 0, sizeof art);
    }
    clock++;
    for (int i = 0; i < ART_CACHE; i++) {
        if (art[i].used && art[i].image == image && art[i].palette == palette && art[i].tw == tw &&
            art[i].th == th && !strcmp(art[i].path, path)) {
            art[i].used = (int)clock;
            return art[i].picture.rgba ? &art[i].picture : NULL;
        }
        if (art[i].used < a->used) a = &art[i];
    }
    free((void *)a->picture.rgba);
    *a = (Art){.image = image, .palette = palette, .tw = tw, .th = th, .used = (int)clock};
    memcpy(a->path, path, 8);
    int w = tw * 8, h = th * 8;
    u8 *rgba = tw ? tiles_picture(a) : texture_picture(a, &w, &h);
    a->picture = (UiImage){w, h, rgba};
    return rgba ? &a->picture : NULL;
}

void ui_panel_image(EidosUiCtx *c, int x, int y, const UiImage *im, int scale, int shape, u32 color)
{
    if (!im) return;
    if (!shape) {
        ui_image(c, x, y, im, scale);
        return;
    }
    /* The outline only, for something not met yet: one fill per run. */
    for (int row = 0; row < im->h; row++) {
        int start = -1;
        for (int col = 0; col <= im->w; col++) {
            int solid = col < im->w && im->rgba[(row * im->w + col) * 4 + 3] > 127;
            if (solid && start < 0) start = col;
            if (!solid && start >= 0) {
                ui_fill(c, x + start * scale, y + row * scale, (col - start) * scale, scale, color, 255);
                start = -1;
            }
        }
    }
}

/* A vertical ramp with leaning bands of light, one pixel across for two
 * down, as the versus screens have. */
void ui_panel_shade(EidosUiCtx *c, int x, int y, int w, int h, u32 top, u32 bottom, int light)
{
    enum { BAND = 12, STEP = 34 };

    for (int row = 0; row < h; row++) {
        u32 color = 0;
        for (int k = 0; k < 24; k += 8) {
            int a = (int)(top >> k & 255), b = (int)(bottom >> k & 255);
            color |= (u32)(a + (b - a) * row / ui_max(1, h - 1)) << k;
        }
        ui_fill(c, x, y + row, w, 1, UI_RAW(color), 255);
        if (!light) continue;
        for (int at = (h - row) / 2 - STEP; at < w; at += STEP) {
            int l = ui_max(at, 0), r = ui_min(at + BAND, w);
            if (r > l) ui_fill(c, x + l, y + row, r - l, 1, UI_RAW(0xFFFFFFu), light);
        }
    }
}
