/* Offscreen smoke test. Use the host kit with a synthetic icon and SDL's
 * built-in debug font so no external assets are needed. */
#include "overlay.h"
#include "mod_loader.h"
#include "lua/runtime.h"
#include "vfs.h"
#include "theme.h"
#include <SDL3/SDL.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static SDL_Renderer *renderer;
static int labels;

int sample_text(EidosUiCtx *ctx, int x, int y, const char *text, u32 rgb,
                s32 shadow, int font, int scale)
{
    (void)shadow;
    (void)font;
    (void)scale;
    SDL_Rect clip = {ctx->clip.x, ctx->clip.y, ctx->clip.w, ctx->clip.h};
    SDL_SetRenderClipRect(renderer, &clip);
    SDL_SetRenderDrawColor(renderer, rgb >> 16, rgb >> 8, rgb, 255);
    if (!SDL_RenderDebugText(renderer, x, y + 4, text) || !SDL_FlushRenderer(renderer)) abort();
    labels++;
    return x + (int)strlen(text) * 8;
}

const UiImage *sample_icon(int which)
{
    static u8 pixels[32 * 32 * 4];
    static UiImage image = {32, 32, pixels};
    static const char *rows[] = {
        "                ", "     ++++++     ", "    +++  +++    ", "   ++++++++++   ",
        "  +##########+  ", "  +#++++++++#+  ", "  +#++++++++#+  ", "  +==========+  ",
        "  +====##====+  ", "  +==++++++==+  ", "  +==+####+==+  ", "  +==++++++==+  ",
        "  +==========+  ", "   ++++++++++   ", "                ", "                "
    };
    memset(pixels, 0, sizeof pixels);
    for (int y = 0; y < 32; y++) for (int x = 0; x < 32; x++) {
        char ch = rows[y/2][x/2];
        if (ch == ' ') continue;
        u32 color = ch == '#' ? 0xffe6a3 : ch == '+' ? 0xf6a653 : 0xb75234;
        u8 *p = pixels + (y * 32 + x) * 4;
        p[0] = color >> 16; p[1] = color >> 8; p[2] = color; p[3] = 255;
    }
    return which == UI_APP_ICON_BAG ? &image : NULL;
}

int main(int argc, char **argv)
{
    lua_ui_register();
    /* The validator stages only Lua mods. Load them in real manifest order
     * without running any frame or allocating a render surface. */
    if (argc >= 3 && !strcmp(argv[1], "--check")) {
        for (int j = 2; j < argc; ++j)
            if (bw_add_mod_root(argv[j])) return 2;
        int failed = bw_mod_loader_load_all() != argc - 2;
        for (int j = 0; j < argc - 2; ++j) {
            BwModLua mod;
            if (!bw_mod_loader_lua(j, &mod) || bw_lua_error(j) ||
                (*mod.path && !bw_lua_context(j)))
                failed = 1;
        }
        bw_mod_loader_stop_all();
        bw_clear_mods();
        return failed ? 1 : 0;
    }
    if (argc != 3 && argc != 4) return 2;
    if (argc == 4 && bw_add_mod_root(argv[3])) return 2;
    if (bw_add_mod_root(argv[1]) || bw_mod_loader_load_all() != argc - 2) return 3;
    BwModLua ui;
    if (!bw_mod_loader_lua(0, &ui)) return 4;
    EidosUiCanvas cv = {0};
    EidosUiCtx ctx = {0};
    ui_theme_select("plasma");
    ui_begin(&ctx, &cv, 200, 80, 1);
    ctx.safe_l = ctx.safe_t = 16;
    ui_fill(&ctx, 0, 0, cv.w, cv.h, 0x25445a, 255);
    SDL_Surface *surface = SDL_CreateSurfaceFrom(cv.w, cv.h, SDL_PIXELFORMAT_RGBA32, cv.rgba, cv.w * 4);
    if (!surface || !(renderer = SDL_CreateSoftwareRenderer(surface))) return 5;
    lua_ui_draw_mods(&ctx);
    if (!labels) return 6;
    if (argc == 4) {
        if (labels != 2 || !bw_mod_loader_lua(1, &ui)) return 9;
        if (bw_mod_loader_stop(0)) return 10;
        lua_ui_draw_mods(&ctx);
        if (labels != 3 || !bw_mod_loader_lua(1, &ui)) return 11;
    }
    int before = labels;
    bw_mod_loader_stop_all();
    lua_ui_draw_mods(&ctx);
    if (labels != before || bw_mod_loader_lua(0, &ui)) return 7;
    SDL_Surface *scaled = SDL_ScaleSurface(surface, cv.w * 4, cv.h * 4, SDL_SCALEMODE_NEAREST);
    if (!scaled || !SDL_SavePNG(scaled, argv[2])) return 8;
    SDL_DestroySurface(scaled);
    SDL_DestroyRenderer(renderer);
    SDL_DestroySurface(surface);
    free(cv.rgba);
    bw_clear_mods();
    return 0;
}

int eidos_ui_hit(EidosUiRect rect) { (void)rect; return 0; }
void eidos_ui_press(u32 keys, u32 frames) { (void)keys; (void)frames; }
void eidos_ui_hint_press(u32 keys) { (void)keys; }
u32 eidos_ui_data_generation(void) { return 0; }
