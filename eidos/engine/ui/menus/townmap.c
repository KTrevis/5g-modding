/*
 * engine/ui/menus/townmap.c -- the town map and Fly.
 */

#include "menus.h"
#include "../regions.h"
#include "../theme_pages.h"
#include "townmap_page.h"

/* ------------------------------------------------------------------ */
/* The town map and Fly                                                */
/* ------------------------------------------------------------------ */

/*
 * The town map (overlay 72, ov072/townmap.c: Fly's "Fly to where?" and the
 * Town Map item; mock-up "town_map") as one window over the blurred world:
 * the game's own map from its lower screen, three quarters of its size,
 * with its cursor, routes and towns as it draws them; on the right the
 * town under the cursor in the game's words (its upper screen: the name,
 * the description, the places in it); the prompt as the title.  The map
 * is the stylus: a press on it taps the game's map there (a town is
 * chosen, a drag scrolls).  Fly (A), Zoom and Back tap or press what the
 * game offers; the keys are the game's.
 *
 * TownMapWork (ov072/townmap_types.h): selection.box.win 0xB0 (the upper
 * screen: name, description, places), panel.win 0xC4 (the prompt),
 * args 0x130 (TownMapArgs: mode at 0, 1 = view only, the Town Map item:
 * no town is picked, so no Fly), hoverTown 0x134.  The lower screen's bar:
 * zoom (177, 179), back (243, 179).
 */
/* Use the overlay's actual structure declarations with the host's fixed
 * width scalars. The game SDK has its own typedefs for those scalars. */
#define GAME_TYPES_H
#include "../../../../aletheia/src/game/ov072/townmap_types.h"
#undef GAME_TYPES_H
#include <stddef.h>
#if UINTPTR_MAX == 0xffffffffu
_Static_assert(offsetof(TownMapWork, cursor) == 0x38 && offsetof(TownMapWork, map) == 0x50 &&
               offsetof(TownMapWork, scroll) == 0x78 && offsetof(TownMapWork, args) == 0x130 &&
               offsetof(TownMapWork, hoverTown) == 0x134 && sizeof(TownMapWork) == 0x144,
               "Town Map ABI changed");
#endif
#define TM_OVERLAY 72
#define TM_MAP_H   168          /* the map above the game's bar           */

/*
 * The map as the game's lower screen shows it, from its data (townmap.c):
 * the map's picture under the zoom (TownMapScroll 0x78: scale +0x14, pos
 * +0x20), the sprites of its unit (TownMapGfx 0x00: its unit +0x04, their
 * characters +0x1C) and the label's words (TownMapLabel 0xD4: its window
 * first), which the game's scroll puts four rows lower.
 */
static u8 *g_tm_px;

/* Map pointer motion to the native cursor, never to a confirmation. The
 * overlay still resolves every hit, animates the label and handles taps. */
extern void ov072_TOWNMAP_CursorSetPos(void *, const int *) MN_WEAK;
extern void UI_SetInputMode(u32) MN_WEAK;

static void townmap_move(void *arg)
{
    TownMapWork *w = app_work(TM_OVERLAY);
    if (!w || !ov072_TOWNMAP_CursorSetPos || !UI_SetInputMode) return;
    int point[] = {(int)((uintptr_t)arg & 255), (int)((uintptr_t)arg >> 8)};
    UI_SetInputMode(0);
    ov072_TOWNMAP_CursorSetPos(&w->cursor, point);
}

void ui_townmap_hover(int x, int y)
{
    static int last_x = -1, last_y = -1;
    if (x == last_x && y == last_y) return;
    last_x = x;
    last_y = y;
    if ((unsigned)x >= 256 || (unsigned)y >= TM_MAP_H || !app_work(TM_OVERLAY)) return;
    eidos_ui_game_call(townmap_move, (void *)(uintptr_t)((y << 8) | x));
}

static const u8 *townmap_picture(const TownMapWork *w)
{
    static const UiSheet sheet = { "a/0/8/5", 8, 2, 12, 19 };
    /* MapInit tags its regional table. Keep the native sprites, label,
     * zoom, scroll, selection window and hit testing on either background. */
    const UiImage *map = w->map.pad04 ? ui_region_map() : ui_town_map();
    const TownMapGfx *gfx = w->gfx;

    if (map == NULL || gfx == NULL || !ui_dsmap_ready()) {
        return NULL;
    }
    if (g_tm_px == NULL && (g_tm_px = (u8 *)malloc((size_t)256 * TM_MAP_H * 4u)) == NULL) {
        return NULL;
    }
    ui_dsmap_ground(g_tm_px, 256, TM_MAP_H, map, w->scroll.scale, w->scroll.pos.x, w->scroll.pos.y);
    ui_dsmap_unit(g_tm_px, 256, TM_MAP_H, gfx->sprites.unit, gfx->sprites.cellId, &sheet, 1, 3);
    /* (the label: its plate at 0x10 shows; at 0x18 it still opens, without words) */
    if (ui_dsmap_shows(w->label.marker) && w->label.animating == 0u) {
        ui_dsmap_words(g_tm_px, 256, TM_MAP_H, w->label.box.win, 0, 4);
    }
    ui_dsmap_unit(g_tm_px, 256, TM_MAP_H, gfx->sprites.unit, gfx->sprites.cellId, &sheet, 0, 0);
    return g_tm_px;
}

/* The map (three quarters of the DS screen) and the town's text beside it, a
 * whole line of the game's upper screen, need 480 columns: with fewer the
 * text's right end was cut off. */
static int townmap_fits(EidosUiCtx *c)
{
    return c->canvas->w >= 480;
}

static int townmap_match(void)
{
    if (app_work(TM_OVERLAY) == NULL) {
        return 0;
    }
    eidos_ui_want_fit(townmap_fits);
    return 1;
}


/* Keep the region controls outside the map's hit area on both layouts. */
int menu_region_hint(EidosUiCtx *c, int x, int y, int width, const char *label, int desktop)
{
    /* TOWNMAP_Create loads member zero of a/0/2/3 for the map title. */
    const int font = UI_FONT_LARGE;
    int tw = ui_text_w(label, font);
    EidosUiRect saved;
    ui_push(c, 0, 0, &saved);
    ui_clip(c, x + 21, y, width - 42, 16);
    ui_text(c, x + (width - tw) / 2, y + ui_text_y(16, font), label, desktop ? IN_TITLE : UI_WHITE, desktop ? IN_SHADOW : -1, font, 1);
    ui_pop(c, 0, 0, &saved);
    for (int right = 0; right < 2; ++right) {
        int k = right ? x + width - 14 : x;
        const char *key = right ? "R" : "L";
        ui_fill(c, k + 1, y, 12, 16, UI_WHITE, 255);
        ui_fill(c, k, y + 1, 14, 14, UI_WHITE, 255);
        ui_text(c, k + (14 - ui_text_w(key, font))/2,
                y + ui_text_y(16, font), key, 0, -1, font, 1);
        for (int i = 0; i < 4; ++i)
            ui_fill(c, right ? k - 3 - i : k + 16 + i, y + 7 - i, 1, 1 + 2*i,
                    desktop ? UI_CYAN : UI_WHITE, 255);
        if (desktop && (eidos_ui_hit((EidosUiRect){k - 3, y, 20, 16}) & EIDOS_UI_CLICK))
            return right ? 1 : -1;
    }
    return 0;
}

/* The free strip between the Fly prompt and the zoom button is 10 tiles.
 * Convert the shared hint to the native text layer's 4-bit tile format. */
void ui_region_hint_tiles(u8 *tiles, const char *label)
{
    static u8 rgba[80*16*4];
    EidosUiCanvas canvas = {80, 16, 1, rgba, 0};
    EidosUiCtx c = {.canvas=&canvas, .clip={0,0,80,16}, .bar_top=-1};
    memset(rgba, 0, sizeof rgba);
    menu_region_hint(&c, 0, 0, 80, label, 0);
    for (int y = 0; y < 16; ++y) {
        for (int x = 0; x < 80; x += 2) {
            const u8 *p = rgba + (80*y + x)*4;
            int offset = ((y/8)*10 + x/8)*32 + (y%8)*4 + (x%8)/2;
            tiles[offset] = (p[0] > 127 ? 15 : 0) | (p[4] > 127 ? 240 : 0);
        }
    }
}

int ui_town_selected(void)
{
    const TownMapWork *w = app_work(TM_OVERLAY);
    return w && w->hoverTown;
}

static void townmap_run(EidosUiCtx *c, EidosUiView *view, const EidosUiFrame *in)
{
    static const char *const hints[] = { "A", "Fly", "B", "Back", "L", "Prev. region", "R", "Next region" };
    static const u32 keys[] = { BW_KEY_A, BW_KEY_B, BW_KEY_L, BW_KEY_R };
    const TownMapWork *w = app_work(TM_OVERLAY);
    const TownMapArgs *args;
    const u8 *map;
    int pick;
    int cw = c->canvas->w, ch = c->canvas->h;
    int mapw = 256 * 3 / 4, maph = TM_MAP_H * 3 / 4;
    int mw = cw - 16 < 480 ? cw - 16 : 480;
    int iw = 0, ih = 0, mh, mx, my, rx, rw, y, left_h, right_h;
    const void *info;
    EidosUiRect r;

    (void)in;
    in_view(view);
    if (w == NULL) {
        return;
    }
    if (UI_THEME_PAGE(townmap)) {
        townmap_page(c, in, (const u8 *)w);
        return;
    }
    args = w->args;
    pick = args == NULL || rd32(args, 0) != 1;      /* a town is picked (Fly); the Town Map item only shows */
    info = win_bmp_of(rdp(w, 0xB0));
    ui_letters(NULL, info, 0, 0, 0, 0, &iw, &ih);
    left_h = maph + 4 + 4 + 24;
    right_h = ih + 16;
    mh = IN_HEAD + (left_h > right_h ? left_h : right_h) + 10;
    mx = (cw - mw) / 2;
    my = (ch - ui_bar_h(c) - mh) / 2;
    if (my < 2) my = 2;
    menu_in_window(c, "townmap", mx, my, mw, mh, win_bmp_of(w->panel.win));
    /* the game's map */
    ui_panel(c, mx + 10, my + IN_HEAD, mapw + 4, maph + 4, UI_CUT_TL | UI_CUT_BR, 4, UI_BODY2, UI_EDGE, 255);
    map = townmap_picture(w);
    if (map != NULL) {
        int dx, dy;

        for (dy = 0; dy < maph; dy++) {
            for (dx = 0; dx < mapw; dx++) {
                const u8 *p = map + ((size_t)(dy * 4 / 3) * 256 + (size_t)(dx * 4 / 3)) * 4;

                ui_fill(c, mx + 12 + dx, my + IN_HEAD + 2 + dy, 1, 1, UI_RAW((u32)p[0] << 16 | (u32)p[1] << 8 | p[2]), 255);
            }
        }
    }
    r.x = mx + 12; r.y = my + IN_HEAD + 2; r.w = mapw; r.h = maph;
    if (map && w->map.pad04)
        ui_region_roamers(c, ui_region_page(), r, w->scroll.scale, w->scroll.pos.x, w->scroll.pos.y);
    {
        const int hit = eidos_ui_hit(r), click = (hit & EIDOS_UI_CLICK) != 0;
        int px, py;

        if ((click || (hit & EIDOS_UI_HOVER)) && eidos_ui_mouse_pos(&px, &py)) {
            int tx = ui_clamp((px - r.x) * 4 / 3, 0, 255);
            int ty = ui_clamp((py - r.y) * 4 / 3, 0, TM_MAP_H - 1);
            if (click || eidos_ui_held()) eidos_ui_tap(tx, ty, click ? 4 : 2);
            else if (!in->mouse.touch) ui_townmap_hover(tx, ty);
        }
    }
    /* Fly, Zoom and Back under the map */
    y = my + IN_HEAD + maph + 8;
    {
        int n = pick ? 3 : 2, tw = (mapw + 4 - 4 * (n - 1)) / n, x = mx + 10;

        if (pick) {
            if (menu_in_tile_words(c, x, y, tw, 24, NULL, ui_tr("Fly"), w->hoverTown != NULL && eidos_ui_keys_lit(), 0)
                & EIDOS_UI_CLICK) {
                eidos_ui_press(BW_KEY_A, 2);
            }
            x += tw + 4;
        }
        if (menu_in_tile_words(c, x, y, tw, 24, NULL, ui_tr("Zoom"), 0, 0) & EIDOS_UI_CLICK) {
            eidos_ui_tap(177, 179, 3);
        }
        if (menu_in_tile_words(c, x + tw + 4, y, tw, 24, NULL, ui_tr("Back"), 0, 0) & EIDOS_UI_CLICK) {
            eidos_ui_tap(243, 179, 3);
        }
    }
    /* the town under the cursor, in the game's words (its upper screen) */
    rx = mx + 10 + mapw + 4 + 8;
    rw = mx + mw - 10 - rx;
    in_panel(c, rx, my + IN_HEAD, rw, mh - IN_HEAD - 10);
    if (ih > 0) {
        EidosUiRect saved;

        ui_push(c, 0, 0, &saved);
        ui_clip(c, rx + 2, my + IN_HEAD + 2, rw - 4, mh - IN_HEAD - 14);
        ui_letters(c, info, rx + (iw < rw - 12 ? (rw - iw) / 2 : 6), my + IN_HEAD + 8, UI_WHITE, IN_SHADOW, NULL, NULL);
        ui_pop(c, 0, 0, &saved);
    }
    const char *region = args && args->mode != 2 ? ui_region_label(pick) : NULL;
    if (region) {
        int width = ui_text_w(region, UI_FONT_LARGE) + 56;
        if (width > mw / 2) width = mw / 2;
        int direction = menu_region_hint(c, mx + mw - width - 12, my + 4, width, region, 1);
        if (direction) eidos_ui_press(direction > 0 ? BW_KEY_R : BW_KEY_L, 2);
    }
    int skip = pick ? 0 : 1;
    ui_hints(c, ch - ui_bar_h(c), cw, hints + 2*skip, (region ? 4 : 2) - skip, keys + skip);
    if (eidos_ui_right_click()) {
        eidos_ui_press(BW_KEY_B, 2);
    }
}

const EidosUiRecipe menu_recipe_townmap = {
    "townmap", townmap_match, townmap_run, NULL, 0
};

/* ------------------------------------------------------------------ */
/* After a catch: the Pokedex registration and the nickname question   */
/* ------------------------------------------------------------------ */

/*
 * After a catch (overlay 92's battle return pushes overlay 207,
 * ov207/zukan_toroku_graphic.c and zukan_nickname.c; mock-up
 * "catch_nickname"): over the held picture of the battle, the caught
 * Pokemon's card (its picture, number, name and types, REGISTERED when it
 * is new to the Pokedex) and the game's question in the battle's message
 * box, its YES and NO as the battle's tiles.  A tile taps the game's own
 * button (the battle input's yes/no, 127,56 and 127,104); the keys are the
 * game's.
 *
 * EventBattleReturnWork (ov092): caughtMon 0x08, catchArgs 0x0C
 * (wasAlreadyCaught first), procSys 0x40.  ZukanTorokuWork (ov207):
 * nickname 0x24.  ZukanNicknameWork: bmpWin 0x24 (the question), input
 * 0x54 (the yes/no).
 */
