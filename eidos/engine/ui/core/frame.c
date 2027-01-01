/*
 * engine/ui/core/frame.c -- one frame of the interface: the scene, the world behind
 * it, the recipe that draws it.
 */

#include "core.h"
#ifdef EIDOS_LUA_UI
#include "../../lua_ui/overlay.h"
#include "../../lua_ui/console.h"
#endif
#include "plat_thread.h"

int eidos_ui_battle_right_free_y(void);     /* engine/ui/battle/ */

/* The test switches (docs/test-switches.md), each read from the
 * environment once: the environment does not change while the game runs
 * (host/main.c sets its few before the start), and getenv walks all of it
 * at every call, about a hundred calls a frame here.  Keyed by the name's
 * address: every call site passes a string literal. */
const char *ui_getenv(const char *name)
{
    static struct {
        const char *name;
        const char *value;
    } seen[160];
    static int n_seen;
    const char *value = NULL;
    int i, found = 0;

    bw_shared_lock();
    for (i = 0; i < n_seen; i++) {
        if (seen[i].name == name) {
            value = seen[i].value;
            found = 1;
            break;
        }
    }
    if (!found) {
        value = getenv(name);
        if (n_seen < (int)(sizeof seen / sizeof seen[0])) {
            seen[n_seen].name = name;
            seen[n_seen].value = value;
            n_seen++;
        }
    }
    bw_shared_unlock();
    return value;
}

/* ------------------------------------------------------------------ */
/* State                                                               */
/* ------------------------------------------------------------------ */

int g_ui_enabled;
EidosUiCanvas g_ui_canvas;
EidosUiCtx g_ui_ctx;
const char *g_ui_scene = "fallback";
static const EidosUiRecipe *g_last;

/* This frame's mouse, in canvas pixels. */
int g_ui_mx = -1, g_ui_my = -1, g_ui_down, g_ui_pressed, g_ui_released, g_ui_wheel;
/* The mouse highlights only while it is the device in use: it moved,
 * clicked or scrolled since the last key.  A key hands the highlight back
 * to the keys' cursor, so the two never show different things. */
int g_ui_mouse_live, g_ui_last_mx = -1, g_ui_last_my = -1;
int g_ui_down_x = -1, g_ui_down_y = -1;     /* where the button went down */
int g_ui_down_wx = -1, g_ui_down_wy = -1;   /* ... in window pixels (ui_read_mouse) */
int g_ui_right;                          /* right button this frame    */
int g_ui_want_text, g_ui_text_wanted;       /* typing asked this frame    */
int g_ui_want_objs, g_ui_objs_wanted;       /* OBJ layers asked (bits)    */
int g_ui_want_3d, g_ui_3d_wanted;           /* the 3D frame at DS size asked */
u32 g_ui_keys_prev, g_ui_keys_now, g_ui_keys_edge, g_ui_take;   /* the player's keys    */
u32 g_ui_take_last;             /* the keys the screen took on the frame before */
u32 g_ui_tap_keys;              /* tapped hints of taken keys: presses of the next frame */
int g_ui_k = 2;

int eidos_ui_enabled(void)
{
    return g_ui_enabled;
}

extern int bw_mod_normal_speed(const char *screen) __attribute__((weak));
extern void g2d_hw_hide_main_bgs(u32 mask) __attribute__((weak));
extern void bw_ui_text_set_own(int on) __attribute__((weak));
extern void eidos_ui_field_weather_release(void) __attribute__((weak));     /* engine/ui/field/weather.c */

void eidos_ui_set_enabled(int on)
{
    if (on != g_ui_enabled) {
        g_ui_enabled = on;
        /* the game draws its own text windows again (engine/ui/textbox.c) */
        if (g2d_hw_hide_main_bgs != NULL) {
            g2d_hw_hide_main_bgs(0);
        }
        if (bw_ui_text_set_own != NULL) {
            bw_ui_text_set_own(0);
        }
        if (eidos_ui_field_weather_release != NULL) {
            eidos_ui_field_weather_release();
        }
        eidos_ui_reset();
        bw_input_set_host_mask(0);      /* every button the game's again */
    }
}

int eidos_ui_scale(int win_w, int win_h)
{
    /* The layouts are made on a canvas of 360 rows (a 1280x720 window at
     * scale 2): the whole scale nearest to the window's height / 360, so a
     * 1920x1080 window (scale 3) and a 2560x1440 one (scale 4) show what
     * 1280x720 shows.  (The largest scale that kept 270 rows drew them a
     * third and a quarter larger than 720p: scales 4 and 5.)
     *
     * The layouts need at least 270 canvas rows (the menu's six buttons,
     * the battle's plates and sheets) and about 360 columns (a 4:3 window's
     * width at that height): a scale that leaves fewer rows is one lower,
     * and a window narrower than 4:3 (a tablet held upright) gets a smaller
     * scale instead of panels cut off at its sides. */
    int k = (2 * win_h + 360) / 720;

    if (k > 1 && win_h / k < 270) {
        k--;
    }
    if (win_w / 360 < k) {
        k = win_w / 360;
    }
    return k < 1 ? 1 : k;
}

const char *eidos_ui_scene_name(void)
{
    return g_ui_scene;
}

static u32 g_data_generation;

u32 eidos_ui_data_generation(void)
{
    return g_data_generation;
}

extern void ui_assets_reset(void) __attribute__((weak));

void eidos_ui_data_changed(void)
{
    g_data_generation++;
    if (ui_assets_reset != NULL) {
        ui_assets_reset();      /* the fonts, the shared archives, the icons and the figures */
    }
}

void eidos_ui_reset(void)
{
    u32 i;

    for (i = 0; i < eidos_ui_group_count; i++) {
        const EidosUiRecipeGroup *g = &eidos_ui_groups[i];
        u32 j;

        for (j = 0; j < *g->count; j++) {
            if (g->recipes[j]->reset != NULL) {
                g->recipes[j]->reset();
            }
        }
    }
    g_last = NULL;
    g_ui_scene = "fallback";
    g_ui_down_x = g_ui_down_y = g_ui_down_wx = g_ui_down_wy = -1;
}

/* ------------------------------------------------------------------ */
/* Actions                                                             */
/* ------------------------------------------------------------------ */

/*
 * The game's own touch / keys mode (GFL UI): after a touch the game hides
 * its key cursor and spends the next key press on showing it again.  The
 * one-screen layout mixes the mouse and the keys freely, so once a tap is
 * over the game goes back to keys mode: the next key moves the cursor from
 * where the tap left it.
 */

extern u8   UI_GetInputMode(void) __attribute__((weak));
extern void UI_SetInputMode(u32 value) __attribute__((weak));
static u32 g_modal_age = MODAL_FADE_FRAMES;
static int g_kept_zone = -1;            /* the map the platform's kept world picture shows */
extern int eidos_ui_field_zone(void) __attribute__((weak));     /* engine/ui/field/ */
static EidosUiView g_last_view;
static int g_last_view_ok;
static int g_gap;
static int g_hide_tail;          /* frames the game's 2D stays hidden after */

u32 eidos_ui_scene_age(void)
{
    return g_ui_scene_frames;
}

/* A kept picture resampled to w x h (nearest): the same window area at
 * another canvas scale. */
static void refit(u8 **px, int *pw, int *ph, int w, int h)
{
    u8 *n;
    int x, y;

    if (*px == NULL || *pw <= 0 || *ph <= 0 || (*pw == w && *ph == h)) {
        return;
    }
    n = (u8 *)malloc((size_t)w * (size_t)h * 4);
    if (n == NULL) {
        return;
    }
    /* each new pixel the mean of the old pixels it covers (at least one):
     * a picture made smaller keeps its letters as a blur, where one pixel
     * picked from each block dropped whole rows and columns of them */
    for (y = 0; y < h; y++) {
        int y0 = y * *ph / h, y1 = (y + 1) * *ph / h;

        if (y1 <= y0) {
            y1 = y0 + 1;
        }
        for (x = 0; x < w; x++) {
            int x0 = x * *pw / w, x1 = (x + 1) * *pw / w, sx, sy, k;
            u32 sum[4] = { 0, 0, 0, 0 }, cnt = 0;

            if (x1 <= x0) {
                x1 = x0 + 1;
            }
            for (sy = y0; sy < y1; sy++) {
                for (sx = x0; sx < x1; sx++) {
                    const u8 *s = *px + ((size_t)sy * *pw + sx) * 4;

                    for (k = 0; k < 4; k++) {
                        sum[k] += s[k];
                    }
                    cnt++;
                }
            }
            for (k = 0; k < 4; k++) {
                n[((size_t)y * w + x) * 4 + k] = (u8)(sum[k] / cnt);
            }
        }
    }
    free(*px);
    *px = n;
    *pw = w;
    *ph = h;
}

/* ------------------------------------------------------------------ */
/* The frame                                                           */
/* ------------------------------------------------------------------ */

/* Which DS screen shows the main engine, the one that carries the 3D:
 * POWCNT1 bit 15 set puts it on the top (engine/g2d/hwcompose.c). */
/* A DS screen that is all white by the game's own settings: the display off
 * or blanked, the master brightness all the way up, or the brightness effect
 * all the way up over every layer shown and the backdrop. */
static u32 screen_regs(int screen)
{
    return (screen & 1) == ((bw_io_read16(0x04000304u) & 0x8000u) != 0 ? 0 : 1) ? 0x04000000u : 0x04001000u;
}

static int screen_white(int screen)
{
    u32 base = screen_regs(screen), dc = bw_io_read32(base), mb = bw_io_read16(base + 0x6Cu), bld = bw_io_read16(base + 0x50u);

    if (((dc >> 16) & 3u) == 0u || (dc & 0x80u) != 0u) {
        return 1;
    }
    if (((mb >> 14) & 3u) == 1u && (mb & 0x1Fu) >= 16u) {
        return 1;
    }
    return ((bld >> 6) & 3u) == 2u && (bw_io_read16(base + 0x54u) & 0x1Fu) >= 16u
        && ((((dc >> 8) & 0x1Fu) | 0x20u) & ~bld) == 0u;
}

static int screen_with_3d(void)
{
    return (bw_io_read16(0x04000304u) & 0x8000u) != 0 ? 0 : 1;
}

static const EidosUiFrame *g_in;

/* Set by a recipe's match for this frame: the canvas takes the DS scale. */
static int g_ds_scale_req, g_ds_scale_rows = 192, g_ds_scale_cols = 256;

void eidos_ui_want_ds_scale_size(int rows, int cols)
{
    g_ds_scale_req = 1;
    if (rows > g_ds_scale_rows) {
        g_ds_scale_rows = rows;
    }
    if (cols > g_ds_scale_cols) {
        g_ds_scale_cols = cols;
    }
}

void eidos_ui_want_ds_scale(void)
{
    g_ds_scale_req = 1;
}

void eidos_ui_want_ds_scale_rows(int rows)
{
    g_ds_scale_req = 1;
    if (rows > g_ds_scale_rows) {
        g_ds_scale_rows = rows;
    }
}

const EidosUiFrame *eidos_ui_frame_in(void)
{
    return g_in;
}

/* What the system covers on each side, in canvas pixels (rounded up, so
 * nothing to read or touch reaches under it). */
static void set_safe(const EidosUiFrame *in)
{
    g_ui_ctx.safe_l = in->safe_l > 0 ? (in->safe_l + g_ui_k - 1) / g_ui_k : 0;
    g_ui_ctx.safe_t = in->safe_t > 0 ? (in->safe_t + g_ui_k - 1) / g_ui_k : 0;
    g_ui_ctx.safe_r = in->safe_r > 0 ? (in->safe_r + g_ui_k - 1) / g_ui_k : 0;
    g_ui_ctx.safe_b = in->safe_b > 0 ? (in->safe_b + g_ui_k - 1) / g_ui_k : 0;
    g_ui_ctx.bar_top = -1;
}

/* Field panels use the game canvas and input directly. The browser embeds
 * Lua without the Yoga UI or the Lua console. */
#if defined(EIDOS_LUA_UI) || defined(EIDOS_WEB)
#define EIDOS_FIELD_PANEL
#include "lua/game.h"
#endif

#ifdef EIDOS_LUA_UI
/* Renewed by a running script every frame. A stopped quest or a failed
 * reload must never leave the field controls masked. */
static struct {
    u8 pixels[LUA_TRANSFER_LIMIT];
    u32 frame;
    int w, h, x, y, units, lookout;
} pixel_screen;

/* Transient, transparent drawing over the live world. Positions use the
 * height of a 384x216 viewport, centered even on an ultrawide window. */
static struct { u8 bytes[512*12]; unsigned len; u32 frame; int passive; } field_overlay;

void eidos_ui_field_overlay(const char *data, unsigned len, int passive)
{
    if (len > sizeof field_overlay.bytes || len % 12) return;
    memcpy(field_overlay.bytes, data, len);
    field_overlay.len = len;
    field_overlay.passive = passive;
    field_overlay.frame = bw_input_frame_number();
}

static void draw_field_overlay(EidosUiCtx *c)
{
    if (!field_overlay.len || bw_input_frame_number() - field_overlay.frame > 1) return;
    int h = c->canvas->h, center = c->canvas->w / 2;
    for (unsigned i = 0; i < field_overlay.len; i += 12) {
        const u8 *p = field_overlay.bytes + i;
        int x = (s16)(p[0] | p[1]<<8) - 192, y = (s16)(p[2] | p[3]<<8);
        int w = p[4] | p[5]<<8, height = p[6] | p[7]<<8;
        if (!w || !height || !p[11]) continue;
        int l = center + x*h/216, r = center + (x+w)*h/216;
        int t = y*h/216, b = (y+height)*h/216;
        ui_fill(c, l, t, r-l, b-t, UI_RAW((p[8]<<16) | (p[9]<<8) | p[10]), p[11]);
    }
    if (!field_overlay.passive) g_ui_take |= BW_KEY_GAME;
}
#endif

#ifdef EIDOS_FIELD_PANEL
/* A mod's own window over the live world, renewed every frame. The mod sends
 * the elements (sdk/lua/game.h, PANEL_*) in canvas pixels; the active theme
 * and the game's data draw them. Every word uses the game's standard font. */
static struct {
    u8 bytes[PANEL_LIMIT];
    unsigned len;
    u32 frame, take; /* take: the keys kept from the game */
    int hit, keys, wheel, ready;
} field_panel;

typedef struct {
    int op, a, x, y, w, h, id;
    u32 color, color2;
    char text[256];
} PanelItem;

static const u8 *panel_item(const u8 *p, const u8 *end, PanelItem *o)
{
    if (end - p < PANEL_HEADER || p[0] >= PANEL_OPS || end - p - PANEL_HEADER < p[21]) return NULL;
    o->op = p[0];
    o->a = p[1];
    o->x = (s16)(p[2] | p[3]<<8);
    o->y = (s16)(p[4] | p[5]<<8);
    o->w = (s16)(p[6] | p[7]<<8);
    o->h = (s16)(p[8] | p[9]<<8);
    o->color = (u32)(p[10] | p[11]<<8 | p[12]<<16);
    o->color2 = (u32)(p[14] | p[15]<<8 | p[16]<<16);
    o->id = p[18] | p[19]<<8;
    memcpy(o->text, p + PANEL_HEADER, p[21]);
    o->text[p[21]] = 0;
    return p + PANEL_HEADER + p[21];
}

int eidos_ui_field_panel(const char *data, unsigned len, u32 take, int out[6])
{
    const u8 *p = (const u8 *)data, *end = p + len;
    PanelItem item;
    while (p < end) if (!(p = panel_item(p, end, &item))) return 0;
    if (len > sizeof field_panel.bytes) return 0;
    u32 now = bw_input_frame_number();
    int live = now - field_panel.frame <= 1 && field_panel.ready;
    out[0] = bw_input_player_buttons() | (live ? field_panel.keys : 0);
    out[1] = live ? field_panel.hit : 0;
    out[2] = g_ui_canvas.w - g_ui_ctx.safe_r;
    out[3] = g_ui_canvas.h - g_ui_ctx.safe_b;
    out[4] = g_ui_ctx.safe_t;
    out[5] = live ? field_panel.wheel : 0;
    memcpy(field_panel.bytes, data, len);
    field_panel.len = len;
    field_panel.take = take;
    field_panel.frame = now;
    field_panel.hit = field_panel.keys = field_panel.wheel = 0;
    field_panel.ready = 1;
    return 1;
}

static int field_panel_live(void)
{
    return field_panel.len && bw_input_frame_number() - field_panel.frame <= 1;
}

static void panel_mon(EidosUiCtx *c, const PanelItem *o)
{
    /* An unknown species keeps its outline only. */
    ui_panel_image(c, o->x, o->y, ui_mon_icon((u16)o->id, (u8)(o->a & 63), 0), 1, o->a & 128, o->color);
}

static void panel_types(EidosUiCtx *c, const PanelItem *o)
{
    int types[2] = {-1, -1}, x = o->x;
    ui_species_form_types(o->id, o->a & 63, types, types + 1);
    for (int i = 0; i < 2; i++) {
        if (types[i] < 0 || (i && types[1] == types[0])) continue;
        const char *name = ui_type_name(types[i]);
        int w = ui_text_w(name, UI_FONT_LARGE) + 8;
        ui_fill(c, x, o->y, w, 17, UI_INK, 255);
        ui_fill(c, x+1, o->y+1, w-2, 15, UI_RAW(ui_type_color(types[i])), 255);
        ui_text(c, x+4, o->y + 1 + ui_text_y(15, UI_FONT_LARGE), name, UI_WHITE, UI_EDGE, UI_FONT_LARGE, 1);
        x += w + 4;
    }
}

/* A key cap, its label and one shared click target that presses the key. */
static void panel_key(EidosUiCtx *c, const PanelItem *o)
{
    static const char names[][7] = {"A", "B", "SELECT", "START", "RIGHT", "LEFT", "UP", "DOWN", "R", "L", "X", "Y", "L R"};
    if (o->id >= (int)(sizeof names / sizeof names[0])) return;
    const char *cap = ui_key_label(names[o->id]);
    int cw = ui_text_w(cap, UI_FONT_LARGE) + 9, end = o->x + cw;
    ui_panel(c, o->x, o->y, cw, 17, UI_CUT_DEF, 3, o->color, o->color2, 255);
    ui_text(c, o->x+5, o->y + ui_text_y(17, UI_FONT_LARGE), cap, UI_WHITE, UI_EDGE, UI_FONT_LARGE, 1);
    if (o->text[0])
        end = ui_text(c, end+5, o->y + ui_text_y(17, UI_FONT_LARGE), o->text, UI_LIGHT, UI_EDGE, UI_FONT_LARGE, 1);
    EidosUiRect r = ui_rect(o->x, o->y, o->w ? o->w : end - o->x, o->h ? o->h : 17);
    if (o->id < 12 && (eidos_ui_hit(r) & EIDOS_UI_CLICK)) field_panel.keys |= 1 << o->id;
}

static void draw_field_panel(EidosUiCtx *c, EidosUiView *view)
{
    if (!field_panel_live()) return;
    const u8 *p = field_panel.bytes, *end = p + field_panel.len;
    PanelItem o;
    while (p < end && (p = panel_item(p, end, &o)) != NULL) {
        switch (o.op) {
        case PANEL_FILL: ui_fill(c, o.x, o.y, o.w, o.h, o.color, o.a); break;
        case PANEL_BOX: ui_panel(c, o.x, o.y, o.w, o.h, UI_CUT_DEF, o.id, o.color, o.color2, o.a); break;
        case PANEL_TEXT: {
            char fit[280];
            const char *text = o.w ? ui_text_fit(fit, sizeof fit, o.text, o.w, UI_FONT_LARGE) : o.text;
            int w = ui_text_w(text, UI_FONT_LARGE);
            ui_text(c, o.x - (o.a == 1 ? w/2 : o.a == 2 ? w : 0), o.y, text, o.color, o.color2, UI_FONT_LARGE, 1);
            break;
        }
        case PANEL_MON: panel_mon(c, &o); break;
        case PANEL_TYPES: panel_types(c, &o); break;
        case PANEL_KEY: panel_key(c, &o); break;
        case PANEL_HIT:
            if (eidos_ui_hit(ui_rect(o.x, o.y, o.w, o.h)) & EIDOS_UI_CLICK) field_panel.hit = o.id;
            break;
        case PANEL_BALL: {
            u8 caught = 0;
            ui_party_balls(c, o.x, o.y, &caught, 1);
            break;
        }
        case PANEL_LINE: ui_line(c, o.x, o.y, o.w, o.h, o.color, o.a); break;
        case PANEL_SHADE: ui_panel_shade(c, o.x, o.y, o.w, o.h, o.color, o.color2, o.a); break;
        case PANEL_ITEM: ui_panel_image(c, o.x, o.y, ui_item_icon((u16)o.id), 1, o.a & 128, o.color); break;
        case PANEL_BADGE: ui_panel_image(c, o.x, o.y, ui_region_badge(o.id, 1), 1, o.a & 128, o.color); break;
        case PANEL_PICTURE:
            ui_panel_image(c, o.x, o.y, ui_panel_picture(o.text, o.id, (int)o.color, o.w, o.h),
                           ui_clamp(o.a & 7, 1, 4), o.a & 128, o.color2);
            break;
        case PANEL_BLUR: view->blur = 1; break;
        }
    }
    if (field_panel.take == BW_KEY_GAME) field_panel.wheel += g_ui_wheel;
    g_ui_take |= field_panel.take;
}
#endif

#ifdef EIDOS_LUA_UI
/* A transient native menu. The mod provides the records and item IDs,
 * the active theme supplies the window, font, rows and bound back key. */
static struct { BwLuaRecordBoard data; u32 frame; int tap; } records;

int eidos_ui_record_board(const BwLuaRecordBoard *data)
{
    u32 now = bw_input_frame_number();
    int tap = now - records.frame <= 1 && records.tap;
    records.data = *data;
    records.frame = now;
    records.tap = 0;
    return bw_input_player_buttons() | (tap ? BW_KEY_B : 0);
}

static void record_cell(EidosUiCtx *c, int x, int y, int w, const char *text, int font, u32 color)
{
    char fit[48];
    ui_text(c, x, y + ui_text_y(26, font), ui_text_fit(fit, sizeof fit, text, w, font),
            color, UI_EDGE, font, 1);
}

static void reward_cell(EidosUiCtx *c, int x, int y, int w, u16 item, const char *label, int claimed)
{
    const UiImage *icon = ui_item_icon(item);
    if (icon) ui_image(c, x + (24-icon->w)/2, y + (26-icon->h)/2, icon, 1);
    if (claimed) {
        for (int i = 0; i < 2; i++) {
            ui_line(c, x+15, y+19+i, x+18, y+22+i, UI_CYAN, 255);
            ui_line(c, x+18, y+22+i, x+25, y+15+i, UI_CYAN, 255);
        }
    }
    record_cell(c, x+28, y, w-30, label, w < 113 ? UI_FONT_SMALL : UI_FONT_LARGE,
                claimed ? UI_CYAN : UI_WHITE);
}

static void draw_reward_rows(EidosUiCtx *c, const BwLuaRecordBoard *b, int x, int y, int w)
{
    int first = x+14, best = first + (w-24)/5, prize = first + (w-24)*2/5;
    int bonus = prize + (x+w-10-prize)/2;
    int columns[] = {first, best, prize, bonus, x+w-10};
    for (int col = 0; col < 4; col++)
        record_cell(c, columns[col], y+24, columns[col+1]-columns[col]-2,
                    b->headings[col], UI_FONT_SMALL, UI_CYAN);
    for (int i = 0; i < b->count; i++) {
        int top = y+50+30*i;
        ui_fill(c, x+6, top, w-12, 26, UI_INK, 192);
        record_cell(c, first, top, best-first-3, b->rows[i].label, UI_FONT_LARGE, UI_WHITE);
        record_cell(c, best, top, prize-best-3, b->rows[i].value, UI_FONT_LARGE, UI_WHITE);
        reward_cell(c, prize, top, bonus-prize, b->rows[i].item, b->rows[i].status, b->rows[i].claimed);
        reward_cell(c, bonus, top, x+w-10-bonus, b->rows[i].bonusItem, b->rows[i].bonus, b->rows[i].bonusClaimed);
    }
}

static int draw_records(EidosUiCtx *c)
{
    const BwLuaRecordBoard *b = &records.data;
    if (!b->count || bw_input_frame_number() - records.frame > 1) return 0;
    int cw = c->canvas->w, ch = c->canvas->h, bar = ch - ui_bar_h(c);
    int rewards = b->headings[0][0] != 0;
    int w = ui_min(rewards ? 458 : 324, cw - c->safe_l - c->safe_r - 8);
    int h = (rewards ? 56 : 34) + 30 * b->count;
    int x = c->safe_l + (cw - c->safe_l - c->safe_r - w) / 2;
    int y = c->safe_t + (bar - c->safe_t - h) / 2;
    ui_fill(c, 0, 0, cw, ch, UI_INK, 112);
    ui_window(c, "records", &x, &y, &w, &h, NULL);
    char title[64], subtitle[64];
    ui_header(c, x+4, y+4, w-8, ui_text_fit(title, sizeof title, b->title, w/2-24, UI_FONT_LARGE),
              NULL, ui_text_fit(subtitle, sizeof subtitle, b->subtitle, w/2-14, UI_FONT_LARGE), UI_CYAN);
    if (rewards) draw_reward_rows(c, b, x, y, w);
    else {
        /* The menu row's diagonal starts at its midpoint. Keep the whole
         * time on the label side, with a common right edge for every row. */
        int split = x + w/2, score_end = split - 7, label_x = x + 40;
        int score_w = 0;
        for (int i = 0; i < b->count; i++)
            score_w = ui_max(score_w, ui_text_w(b->rows[i].value, UI_FONT_LARGE));
        score_w = ui_min(score_w, ui_max(0, score_end - label_x - 40));
        int label_w = ui_max(0, score_end - score_w - 8 - label_x);
        for (int i = 0; i < b->count; i++) {
            int top = y + 28 + 30*i;
            char label[48], status[48], value[48];
            ui_menu_row(c, x+6, top, w-12, ui_text_fit(label, sizeof label, b->rows[i].label,
                        label_w, UI_FONT_LARGE), ui_item_icon(b->rows[i].item), 0, 0);
            const char *score = ui_text_fit(value, sizeof value, b->rows[i].value, score_w, UI_FONT_LARGE);
            const char *note = ui_text_fit(status, sizeof status, b->rows[i].status, w/2-45, UI_FONT_SMALL);
            ui_text(c, score_end - ui_text_w(score, UI_FONT_LARGE), top + ui_text_y(26, UI_FONT_LARGE),
                    score, UI_WHITE, UI_EDGE, UI_FONT_LARGE, 1);
            ui_text(c, x+w-15-ui_text_w(note, UI_FONT_SMALL), top + ui_text_y(26, UI_FONT_SMALL),
                    note, UI_CYAN, UI_INK, UI_FONT_SMALL, 1);
        }
    }
    const char *hints[] = {"B", ui_tr("Back")};
    ui_hints(c, bar, cw, hints, 1, NULL);
    records.tap |= g_ui_pressed || g_ui_right;
    return 1;
}

/* Blend behind the HUD on both GPU and software presentations. */
extern const u8 *bw_lua_radial_light(int out[5]) __attribute__((weak));
static void draw_field_light(EidosUiCtx *c)
{
    int light[5];
    const u8 *ramp = bw_lua_radial_light ? bw_lua_radial_light(light) : NULL;
    if (!ramp) return;
    int w = c->canvas->w, h = c->canvas->h;
    int inner = light[0]*light[0], outer = light[1]*light[1];
    if (outer <= inner) return;
    int cx = w/2 + light[3]*h/192, cy = h/2 + light[4]*h/192;
    for (int y = 0; y < h; ++y) {
        int dy = (y-cy)*192/h;
        int start = 0, prev = -1;
        for (int x = 0; x <= w; ++x) {
            int dx = (x-cx)*192/h;
            int d2 = dx*dx + dy*dy;
            int t = d2 <= inner ? 0 : d2 >= outer ? 256 : (d2-inner)*256/(outer-inner);
            int alpha = x == w ? -1 : ramp[t];
            if (alpha == prev) continue;
            if (prev > 0) ui_fill(c, start, y, x-start, 1, UI_RAW(light[2]), prev);
            start = x;
            prev = alpha;
        }
    }
}

static struct { int species, open; u32 frame; } dex_page;
int eidos_ui_dex_page(int species, int elapsed)
{
    dex_page.species = species;
    dex_page.open = elapsed >= 16 ? 256 : elapsed*16;
    dex_page.frame = bw_input_frame_number();
    return bw_input_player_buttons();
}

extern int bw_lookout_view(unsigned, int, int, int, int) __attribute__((weak));
extern int bmap_npc_picture(unsigned, int, u8 **, int *, int *, float *, float *) __attribute__((weak));

/* A small bounded cache for the field actors visible through the lenses. */
static const UiImage *lookout_actor(unsigned code, unsigned dir)
{
    static struct { unsigned code, dir; UiImage image; } cache[16];
    static unsigned next;
    if (!bmap_npc_picture || dir > 3) return NULL;
    for (unsigned i=0; i<16; i++)
        if (cache[i].image.rgba && cache[i].code == code && cache[i].dir == dir) return &cache[i].image;
    u8 *pixels = NULL;
    int w, h;
    float ww, wh;
    if (bmap_npc_picture(code, dir, &pixels, &w, &h, &ww, &wh) != 0) return NULL;
    unsigned i = next++ % 16;
    free((void *)cache[i].image.rgba);
    cache[i].image = (UiImage){w,h,pixels};
    cache[i].code = code;
    cache[i].dir = dir;
    return &cache[i].image;
}

int eidos_ui_pixels(const char *data, unsigned size, unsigned w, unsigned h, s16 *click)
{
    u32 now = bw_input_frame_number();
    int live = pixel_screen.w && now - pixel_screen.frame <= 1;
    click[0] = live ? pixel_screen.x : -1;
    click[1] = live ? pixel_screen.y : -1;
    pixel_screen.x = pixel_screen.y = -1;
    pixel_screen.w = w;
    pixel_screen.h = h;
    pixel_screen.frame = now;
    pixel_screen.units = (size - 768 - w*h) / 12;
    const u8 *p = (const u8 *)data + 768 + w*h;
    pixel_screen.lookout = pixel_screen.units && p[0] == 5;
    if (pixel_screen.lookout && (!bw_lookout_view || !bw_lookout_view(
            p[2] | p[3]<<8, p[4] | p[5]<<8, p[6] | p[7]<<8,
            (s16)(p[8] | p[9]<<8), (s16)(p[10] | p[11]<<8)))) {
        pixel_screen.w = 0;
        return -1;
    }
    memcpy(pixel_screen.pixels, data, size);
    return bw_input_player_buttons();
}

static int draw_pixel_screen(EidosUiCanvas *canvas)
{
    int w = pixel_screen.w, h = pixel_screen.h;
    if (!w || bw_input_frame_number() - pixel_screen.frame > 1) {
        pixel_screen.w = 0;
        return 0;
    }
    int cw = canvas->w, ch = canvas->h;
    int dw = cw, dh = ch;
    if (cw*h > ch*w) dw = ch*w/h;
    else dh = cw*h/w;
    if (!dw || !dh) return 0;
    int left = (cw-dw)/2, top = (ch-dh)/2;
    if (g_ui_pressed && g_ui_mx >= left && g_ui_mx < left+dw && g_ui_my >= top && g_ui_my < top+dh) {
        pixel_screen.x = (g_ui_mx-left)*w/dw;
        pixel_screen.y = (g_ui_my-top)*h/dh;
    }
    const u8 *palette = pixel_screen.pixels;
    for (int y = 0; y < ch; y++) {
        u8 *out = canvas->rgba + 4*y*cw;
        int sy = (y-top)*h/dh;
        for (int x = 0; x < cw; x++, out += 4) {
            unsigned index = 0;
            if (x >= left && x < left+dw && y >= top && y < top+dh)
                index = palette[768 + sy*w + (x-left)*w/dw];
            if (pixel_screen.lookout && !index && x>=left && x<left+dw && y>=top && y<top+dh) {
                memset(out, 0, 4);
                continue;
            }
            memcpy(out, palette + index*3, 3);
            out[3] = 255;
        }
    }
    /* Look up the live game icons at paint time. Only identifiers cross
     * the mod boundary. Clip moving images to the requested row range. */
    const u8 *p = palette + 768 + w*h;
    for (int i = 0; i < pixel_screen.units; i++, p += 12) {
        int size = p[1], id = p[2] | (p[3] << 8);
        int x = (s16)(p[4] | p[5] << 8), y = (s16)(p[6] | p[7] << 8);
        int lo = p[8] | p[9] << 8, hi = p[10] | p[11] << 8;
        int width = size, height = size;
        const UiImage *icon;
        UiImage label;
        if (p[0] == 3 || p[0] == 4) {
            int keycap = p[0] == 4;
            /* Render the same NFTR glyphs as the menus, then use the same
             * scaling and clipping as moving icons. Labels occupy four units. */
            if (i + 4 > pixel_screen.units) break;
            const u8 *record = p;
            i += 3;
            p += 36;
            int font = record[2];
            if (font > 2 || !size || size > 4) continue;
            char text[35] = {0};
            memcpy(text, record+14, 34);
            int tw = keycap ? ui_keycap_w(text) : ui_text_w(text, font);
            if (tw < 1 || tw > 512) continue;
            static u8 ink[512*16*4];
            memset(ink, 0, tw*16*4);
            EidosUiCanvas tmp = {.w=tw, .h=16, .k=1, .rgba=ink};
            EidosUiCtx ctx = {.canvas=&tmp, .clip={0,0,tw,16}};
            if (keycap) {
                ui_keycap(&ctx, 0, 2, text);
            } else {
                const u8 *rgb = palette + 3*record[3];
                u32 color = (rgb[0]<<16) | (rgb[1]<<8) | rgb[2];
                /* Dark ink takes a light shadow, as in the game's own windows. */
                u32 shadow = (color & 0xfefefe) >> 1;
                if (rgb[0] + rgb[1] + rgb[2] < 288)
                    shadow = ((rgb[0]*3 + 4*255)/7 << 16) | ((rgb[1]*3 + 4*255)/7 << 8) | (rgb[2]*3 + 4*255)/7;
                ui_text(&ctx, 0, ui_text_y(16,font), text, color, shadow, font, 1);
            }
            label = (UiImage){tw,16,ink};
            icon = &label;
            width = tw*size;
            int limit = record[12] | record[13]<<8;
            if (limit && width > limit) width = limit;
            height = 16*size;
            x -= width/2;
            y -= height/2;
        } else {
            if (!size || !id || size > 96) continue;
            if (pixel_screen.lookout && p[0] >= 6 && p[0] <= 9)
                icon = lookout_actor(id, p[0]-6);
            else icon = p[0] == 2 ? ui_item_icon(id) :
                   p[0] <= 1 ? ui_mon_icon(id, 0, p[0]) : NULL;
        }
        if (!icon || !icon->rgba || x >= w || y >= h || x+width <= 0 || y+height <= 0) continue;
        for (int j = 0; j < height; j++) {
            int row = y+j;
            if (row < lo || row >= hi || row >= h) continue;
            for (int k = 0; k < width; k++) {
                int col = x+k;
                if (col < 0 || col >= w) continue;
                if (pixel_screen.lookout && icon != &label && palette[768+row*w+col]) continue;
                const u8 *src = icon->rgba + 4*((j*icon->h/height)*icon->w + k*icon->w/width);
                if (!src[3]) continue;
                for (int yy = (row*dh+h-1)/h; yy < ((row+1)*dh+h-1)/h; yy++)
                    for (int xx = (col*dw+w-1)/w; xx < ((col+1)*dw+w-1)/w; xx++)
                        memcpy(canvas->rgba + 4*((top+yy)*cw+left+xx), src, 4);
            }
        }
    }
    return 1;
}
#endif

void eidos_ui_frame(const EidosUiFrame *in, EidosUiView *view,
                    const EidosUiCanvas **canvas)
{
    const EidosUiRecipe *r = NULL;
    int w, h;
    u32 i;

    g_in = in;

    {
        /* the built-in themes, and EIDOS_UI_THEME's choice (engine/ui/theme.h) */
        static int themes_ready;

        if (!themes_ready) {
            extern const UiThemeOps ui_theme_debug_outline, ui_theme_plasma, ui_theme_harmonia;

            themes_ready = 1;
            (void)ui_theme_add(&ui_theme_plasma);
            (void)ui_theme_add(&ui_theme_harmonia);
            (void)ui_theme_add(&ui_theme_debug_outline);
            if (ui_getenv("EIDOS_UI_THEME") != NULL) {
                ui_theme_select(ui_getenv("EIDOS_UI_THEME"));
            }
        }
        if (ui_getenv("EIDOS_UI_THEME") == NULL) {
            /* the player's choice (settings.h's EIDOS_OPT_UI_THEME) */
            static const char *const ids[3] = { "kosmos", "plasma", "harmonia" };
            static int shown = -1;
            int want = eidos_settings_get(EIDOS_OPT_UI_THEME);

            if (want != shown && want >= 0 && want < 3) {
                shown = want;
                ui_theme_select(ids[want]);
            }
        }
    }
    eidos_ui_mark_active();          /* settings.h: for game-side patches */
    g_ui_k = eidos_ui_scale(in->win_w, in->win_h);
    /* rounded up: the canvas reaches the window's right and bottom edges
     * (a bar along the bottom sits on the edge, not k - 1 pixels above it) */
    w = (in->win_w + g_ui_k - 1) / g_ui_k;
    h = (in->win_h + g_ui_k - 1) / g_ui_k;
    ui_touchpad_restore(&g_ui_canvas);  /* the canvas's own generation back */
    ui_begin(&g_ui_ctx, &g_ui_canvas, w, h, g_ui_k);
    ui_hints_frame();
    set_safe(in);
    ui_read_mouse(in);
    ui_speed_button_input();
    ui_touch_scroll_update();
    g_ui_st_speed = UI_SPEED_NONE;                 /* ui_steady_over: this frame's requests */
    g_ui_st_card = NULL;
    g_ui_want_text = 0;
    g_ui_want_objs = 0;
    g_ui_want_3d = 0;
    g_ui_keys_now = bw_input_player_buttons();
    g_ui_keys_edge = (g_ui_keys_now & ~g_ui_keys_prev) | g_ui_tap_keys;     /* (with the hints tapped last frame) */
    g_ui_tap_keys = 0;
    if (g_ui_keys_edge & BW_KEY_B) {
        g_ui_b_frame = bw_input_frame_number();
    }
    if (g_ui_mx != g_ui_last_mx || g_ui_my != g_ui_last_my) {
        /* a move (not the first sighting of the pointer) */
        if (g_ui_last_mx >= 0 && g_ui_mx >= 0) {
            g_ui_mouse_live = 1;
        }
        g_ui_last_mx = g_ui_mx;
        g_ui_last_my = g_ui_my;
    }
    if (g_ui_pressed || g_ui_down || g_ui_wheel != 0 || g_ui_right) {
        g_ui_mouse_live = 1;
    }
    if (g_ui_keys_edge != 0) {
        g_ui_mouse_live = 0;
    }
    {
        /* the arrows repeat while held, as the game's own lists do: after
         * KEY_REPEAT_WAIT frames, one step every KEY_REPEAT_STEP */
        static u32 held_frames;
        u32 arrows = g_ui_keys_now & (BW_KEY_UP | BW_KEY_DOWN | BW_KEY_LEFT | BW_KEY_RIGHT);

        if (arrows != 0 && arrows == (g_ui_keys_prev & arrows) && (g_ui_keys_edge & arrows) == 0) {
            held_frames++;
            if (held_frames >= KEY_REPEAT_WAIT
                && (held_frames - KEY_REPEAT_WAIT) % KEY_REPEAT_STEP == 0) {
                g_ui_keys_edge |= arrows;
            }
        } else {
            held_frames = 0;
        }
    }
    g_ui_keys_prev = g_ui_keys_now;
    g_ui_take_last = g_ui_take;
    g_ui_take = 0;

    memset(view, 0, sizeof(*view));
    view->mode = EIDOS_VIEW_FALLBACK;
    view->world_screen = screen_with_3d();
    view->zoom = 1.0f;
#ifdef EIDOS_LUA_UI
    if (dex_page.species && bw_input_frame_number() - dex_page.frame <= 1) {
        view->mode = EIDOS_VIEW_WORLD;
        ui_dex_registration(&g_ui_ctx, view, in, dex_page.species, 0, 0, dex_page.open, 31, 1, 1);
        g_ui_take = BW_KEY_GAME;
        bw_input_set_host_mask(g_ui_take);
        *canvas = &g_ui_canvas;
        return;
    }
    if (draw_records(&g_ui_ctx) || draw_pixel_screen(&g_ui_canvas)) {
        view->mode = EIDOS_VIEW_WORLD;
        g_ui_take = BW_KEY_GAME;
        bw_input_set_host_mask(g_ui_take);
        *canvas = &g_ui_canvas;
        return;
    }
#endif

    for (i = 0; i < eidos_ui_group_count && r == NULL; i++) {
        const EidosUiRecipeGroup *g = &eidos_ui_groups[i];
        u32 j;

        for (j = 0; j < *g->count; j++) {
            /* For checks only: EIDOS_UI_SKIP="name,name" leaves recipes out. */
            const char *skip = ui_getenv("EIDOS_UI_SKIP");

            if (skip != NULL && strstr(skip, g->recipes[j]->name) != NULL) {
                continue;
            }
            if (g->recipes[j]->match != NULL && g->recipes[j]->match()) {
                r = g->recipes[j];
                break;
            }
        }
    }
    if (r != NULL && (r->round_scale || g_ds_scale_req)) {
        /* round_scale: the window's height over 270, rounded; a scene that
         * shows the game's text (eidos_ui_want_ds_scale): the DS screen's
         * own scale, so the letters are as big as the game's; neither
         * wider than the window (the DS screen's 256 columns, the 360 of
         * eidos_ui_scale) */
        int k = g_ds_scale_req ? in->win_h / g_ds_scale_rows : (in->win_h + 135) / 270;
        int kw = g_ds_scale_req ? in->win_w / g_ds_scale_cols : (in->win_w + 180) / 360;

        if (kw < k) {
            k = kw;
        }

        if (k > g_ui_k) {
            g_ui_k = k;
            w = (in->win_w + g_ui_k - 1) / g_ui_k;
            h = (in->win_h + g_ui_k - 1) / g_ui_k;
            ui_begin(&g_ui_ctx, &g_ui_canvas, w, h, g_ui_k);
            set_safe(in);
            ui_read_mouse(in);
        }
    }
    g_ds_scale_req = 0;
    g_ds_scale_rows = 192;
    g_ds_scale_cols = 256;
    /* a recipe that draws the game's text windows itself leaves them out
     * of the screen again this frame (engine/ui/textbox.c) */
    if (g2d_hw_hide_main_bgs != NULL) {
        g2d_hw_hide_main_bgs(0);
    }
    if (eidos_ui_field_weather_release != NULL) {
        eidos_ui_field_weather_release();
    }
    if (r == NULL && g_last_view_ok && g_gap < GAP_FRAMES && g_ui_leaving && ui_before_due() && g_ui_before_k > 0
        && g_ui_before_k != g_ui_k) {
        /* an app closing back to the scene before (ui_leave_picture): the
         * canvas at that scene's scale, so its picture is copied as it was */
        g_ui_k = g_ui_before_k;
        w = (in->win_w + g_ui_k - 1) / g_ui_k;
        h = (in->win_h + g_ui_k - 1) / g_ui_k;
        ui_begin(&g_ui_ctx, &g_ui_canvas, w, h, g_ui_k);
        set_safe(in);
        ui_read_mouse(in);
    }
    if (r != NULL && r != g_ui_shown) {
        /* the scenes before this one: an app closing goes back to the last,
         * and shows it at once while the game fades and loads */
        ui_history_step(r);
        g_ui_shown = r;
    }
    /* the pictures kept from earlier frames, at this canvas's size (the
     * scale changed with the scene): the crossfades still find them */
    refit(&g_ui_prev, &g_ui_prev_w, &g_ui_prev_h, w, h);
    refit(&g_ui_fade_from, &g_ui_fade_w, &g_ui_fade_h, w, h);
    if (r != g_last) {
        if (r != NULL) {
            g_ui_leaving = 0;      /* a gap keeps it: the app is still closing */
        }
        /* a new scene: a press that began in the old one is not a click */
        g_ui_down_x = g_ui_down_y = g_ui_down_wx = g_ui_down_wy = -1;
        g_last = r;
        g_ui_scene_frames = 0;
        if (r != NULL || !g_ui_leaving) {
            ui_fade_start();       /* (a closing app's crossfade runs on) */
        }
    } else {
        g_ui_scene_frames++;
    }
    if (g_ui_tap_end != 0 && in->frame >= g_ui_tap_end) {
        g_ui_tap_end = 0;
        if (UI_GetInputMode != NULL && UI_SetInputMode != NULL && UI_GetInputMode() != 0) {
            UI_SetInputMode(0);
        }
    }
    if (r != NULL) {
        g_ui_scene = r->name;
        /* the phone's controller: on or off for the battle and the rest apart */
        ui_touchpad_scene(strncmp(g_ui_scene, "battle", 6) == 0);
        EidosUiFrame f = *in;
        const char *typed = ui_getenv("EIDOS_UI_TEXT");

        /* For checks only: EIDOS_UI_TEXT="frame:text" types text at that
         * frame, as if from the PC keyboard ("\" before n or b gives Return
         * or Backspace). */
        if (typed != NULL && (u32)strtoul(typed, NULL, 10) == in->frame) {
            static char buf[128];
            const char *s = strchr(typed, ':');
            int o = 0;

            for (s = s != NULL ? s + 1 : ""; *s != '\0' && o < 126; s++) {
                if (s[0] == '\\' && (s[1] == 'n' || s[1] == 'b')) {
                    buf[o++] = s[1] == 'n' ? '\n' : '\b';
                    s++;
                } else {
                    buf[o++] = *s;
                }
            }
            buf[o] = '\0';
            f.text = buf;
        }
        if (g_ui_us_type[0] != '\0') {
            /* a script's `type` step (the text then goes: a password is
             * not kept) */
            static char tbuf[sizeof g_ui_us_type];

            memcpy(tbuf, g_ui_us_type, sizeof tbuf);
            memset(g_ui_us_type, 0, sizeof g_ui_us_type);
#ifdef EIDOS_LUA_UI
            if (lua_console_input(CONSOLE_QUERY, 0, 0, NULL))
                lua_console_input(CONSOLE_TEXT, 0, 0, tbuf);
            else
#endif
                f.text = tbuf;
        }
        if (ui_getenv("EIDOS_UI_TRACE") != NULL) {
            fprintf(stderr, "eidos: ui trace %u run %s\n", (unsigned)in->frame, r->name);
            fflush(stderr);
        }
        view->menu_active = 0;
#ifdef EIDOS_LUA_UI
        if (!strcmp(r->name, "field")) draw_field_light(&g_ui_ctx);
#endif
#ifdef EIDOS_FIELD_PANEL
        /* A mod's window owns the pointer: the scene under it sees none. */
        int *const pointer[] = {&g_ui_mx, &g_ui_my, &g_ui_down, &g_ui_pressed, &g_ui_released, &g_ui_wheel, &g_ui_right};
        int held[7], covered = field_panel_live() && field_panel.take == BW_KEY_GAME;
        for (int n = 0; covered && n < 7; n++) {
            held[n] = *pointer[n];
            *pointer[n] = n < 2 ? -1 : 0;
        }
#endif
        r->run(&g_ui_ctx, view, &f);
#ifdef EIDOS_FIELD_PANEL
        for (int n = 0; covered && n < 7; n++) *pointer[n] = held[n];
#endif
        view->menu_active = bw_mod_normal_speed &&
            (bw_mod_normal_speed(r->name) || (view->menu_active && bw_mod_normal_speed("@choice")));
#ifdef EIDOS_LUA_UI
        if (view->mode == EIDOS_VIEW_WORLD) draw_field_overlay(&g_ui_ctx);
#endif
#ifdef EIDOS_FIELD_PANEL
        if (view->mode == EIDOS_VIEW_WORLD) draw_field_panel(&g_ui_ctx, view);
#endif
#ifdef EIDOS_LUA_UI
        lua_ui_draw_mods(&g_ui_ctx);
#endif
        ui_try_overlay(&g_ui_ctx);
        ui_save_failing_notice(&g_ui_ctx);
        g_ui_badge_kn = eidos_ui_scale(in->win_w, in->win_h);
        if (!view->menu_active) ui_speed_note(&g_ui_ctx, r->name);
        /* a mod's pop-up, under the speed badge (engine/ui/popup.c) */
        /* (not over the title screens, whose cards reach the top right in
         * some styles: the pop-ups wait for the game) */
        if (strncmp(r->name, "title", 5) != 0 && strcmp(r->name, "boot") != 0) {
            const int battle = strncmp(r->name, "battle", 6) == 0;

            int top = ui_top_bar_h() + (!view->menu_active && ui_speed_shown(r->name) ? 28 : 6);

            if (battle) {
                /* the top right, or under the foes' plates when they stand
                 * there (Harmonia); the speed badge is at the top's middle */
                const int under = eidos_ui_battle_right_free_y();

                top = under > 0 ? under + 4 : 6;
            }
            eidos_ui_popup_draw(&g_ui_ctx, in->frame, top, 0);
        }
        if (ui_getenv("EIDOS_UI_TRACE") != NULL) {
            fprintf(stderr, "eidos: ui trace %u done\n", (unsigned)in->frame);
            fflush(stderr);
        }
        ui_leave_check(view);
        g_ui_own_reveal = 0;
        g_ui_no_hold = 0;
        if (ui_getenv("EIDOS_UI_BARE") != NULL) {
            /* For mock-ups only: the world alone, no interface and none of
             * the game's 2D, as a background to draw designs over. */
            memset(g_ui_canvas.rgba, 0, (size_t)g_ui_canvas.w * (size_t)g_ui_canvas.h * 4);
            view->hide_2d = 1;
        }
        if (view->hide_2d) {
            g_hide_tail = HIDE_TAIL_FRAMES;
        } else if (g_hide_tail > 0) {
            g_hide_tail--;
            if (view->mode == EIDOS_VIEW_WORLD) {
                view->hide_2d = 1;
            }
        }
        g_last_view = *view;
        g_last_view_ok = 1;
        g_gap = 0;
        g_ui_fallback_run = 0;
    } else {
        g_ui_scene = "fallback";
        /* Between two scenes the game fades and loads (a menu closing, an
         * app opening): no recipe matches for a moment.  The last view
         * holds through that gap, so the window does not jump to the two
         * DS screens and back; a scene with no recipe gets the fallback
         * once the gap is over. */
        if (g_last_view_ok && g_gap < GAP_FRAMES) {
            *view = g_last_view;
            g_gap++;
            /* the last picture of the interface too: an empty canvas would
             * show the game's own DS screen under it for those frames */
            if (g_ui_prev != NULL && g_ui_prev_w == g_ui_canvas.w && g_ui_prev_h == g_ui_canvas.h) {
                memcpy(g_ui_canvas.rgba, g_ui_prev, (size_t)g_ui_prev_w * (size_t)g_ui_prev_h * 4);
            }
            /* the game faded its screen to white (the flash before a
             * battle): the whole window takes it, not a DS-sized box of it
             * (a fade to black keeps the held picture: an app opening
             * over the world does not take the game's fades) */
            if (screen_white(view->world_screen & 1)) {
                ui_fill(&g_ui_ctx, 0, 0, g_ui_canvas.w, g_ui_canvas.h, 0xFFFFFFu, 255);
                g_ui_fade_left = 0;        /* nothing to blend from: it is all white */
            }
            /* an app closed (its proc is ending or gone, its recipe let
             * go): the scene it goes back to (the menu) shows at once, and
             * stays while the game rebuilds the field, over a sharp world */
            if (((g_last_view.blur && app_ending()) || g_ui_leaving) && g_ui_before != NULL &&
                g_ui_before_w == g_ui_canvas.w && g_ui_before_h == g_ui_canvas.h) {
                if (!g_ui_leaving) {
                    g_ui_leaving = 1;
                    g_ui_leave_frame = bw_input_frame_number();
                    g_ui_before_shown = 0;
                }
                (void)ui_leave_picture(view);
                view->hold_world = 1;
                view->hide_2d = 1;
                view->no_fade = 1;
            }
        } else {
            g_last_view_ok = 0;
            ui_fallback_note();
        }
        if (ui_getenv("EIDOS_UI_FORCE_WORLD") != NULL) {
            view->mode = EIDOS_VIEW_WORLD;
        }
    }
    /* An app opens from a modal (the start menu, a blurred modal) with the
     * game's fade to black, and closes the same way back to the field.  The
     * one-screen world does not take those fades: the modal moves over the
     * world, which stays as it was, for a while after a modal too (the
     * field fading back in).  A full-screen app (the PC boxes) counts as a
     * modal too: the field it closes to fades in under its last picture,
     * and showed a frame of that fade between the picture and the field. */
    const int field_zone = eidos_ui_field_zone != NULL ? eidos_ui_field_zone() : -1;

    if (view->blur || view->no_fade) {
        g_modal_age = 0;
    } else if (view->mode == EIDOS_VIEW_WORLD) {
        if (g_modal_age < MODAL_FADE_FRAMES) {
            g_modal_age++;
            view->no_fade = 1;
            if (ui_game_darkness() != 0u && field_zone >= 0 && field_zone == g_kept_zone) {
                /* the field still fading in: its kept picture covers it
                 * until the fade is over (no_fade leaves out the master
                 * brightness, not the darken blend in the field's own
                 * screen, which showed a dark frame after the PC boxes).
                 * Laid over the live world, not held in its place: a held
                 * world is not drawn, and came back black for two frames
                 * and then from an old camera. */
                view->cap_mix = 16;
            }
        }
    }
    if (view->mode == EIDOS_VIEW_WORLD && !view->blur && view->cap_mix == 0 && field_zone >= 0) {
        /* (the platform keeps the live world's picture on such frames: it
         * shows this map; after Fly or an Escape Rope the field fades in on
         * another, and is not covered with the old one) */
        g_kept_zone = field_zone;
    }
    if (ui_getenv("EIDOS_UI_FADE_LOG") != NULL && (g_modal_age < MODAL_FADE_FRAMES || view->no_fade)) {
        fprintf(stderr, "eidos: ui view: frame %u mode %d blur %d no_fade %d hold_world %d modal age %u\n",
                (unsigned)bw_input_frame_number(), (int)view->mode, view->blur, view->no_fade, view->hold_world,
                (unsigned)g_modal_age);
    }
    {
        /* the blur behind a modal eases in and out (eight frames) instead
         * of snapping on and off: view->blur becomes its strength, 1..16 */
        static int amount;
        int target = (view->blur && view->mode == EIDOS_VIEW_WORLD) ? 16 : 0;

        if (amount < target) {
            amount = amount + 2 < target ? amount + 2 : target;
        } else if (amount > target) {
            amount = amount - 2 > target ? amount - 2 : target;
        }
        if (view->mode == EIDOS_VIEW_WORLD) {
            view->blur = amount;
        } else {
            amount = 0;
        }
    }
    if (g_ui_released) {
        g_ui_down_x = g_ui_down_y = g_ui_down_wx = g_ui_down_wy = -1;
    }
    ui_screens_done(view);
    g_ui_text_wanted = g_ui_want_text;
    g_ui_objs_wanted = g_ui_want_objs;
    g_ui_3d_wanted = g_ui_want_3d;
    bw_input_set_host_mask(g_ui_take);
    /* a phone's taller hint bar lies over the world, as on a computer: the
     * world keeps the whole window, so it does not move as bars come and
     * go (view->bottom stays 0, as the frame's start left it).  A recipe
     * that shows the game's screen in its own box sets it (the Musical's
     * dress-up, #50: it was zeroed here, so the stage's 3D was drawn at the
     * window's size behind a stage-sized box and a click landed elsewhere) */
    ui_try_frame(&g_ui_ctx);
    ui_ring_apply(&g_ui_ctx);
    ui_fade_apply(&g_ui_canvas);
    if (view->black_world) {
        ui_black_under(&g_ui_canvas);
    }
    ui_keep_prev(&g_ui_canvas);
    /* the phone's controller over all of it, never in the kept picture;
     * with the frame's steady parts on the second canvas when the canvas
     * has the game's text scale */
    ui_steady_over(in, &g_ui_canvas);
    if (eidos_settings_get(EIDOS_OPT_FPS) != 0) {
        char t[16];
        int w, x;

        snprintf(t, sizeof t, "%d FPS", eidos_platform_fps());
        w = ui_text_w(t, UI_FONT_LARGE) + 8;
        x = g_ui_canvas.w - g_ui_ctx.safe_r - w;
        ui_fill(&g_ui_ctx, x, g_ui_ctx.safe_t, w, 18, UI_RAW(0x000000u), 170);
        ui_text(&g_ui_ctx, x + 4, g_ui_ctx.safe_t + ui_text_y(18, UI_FONT_LARGE), t, UI_WHITE, UI_EDGE, UI_FONT_LARGE, 1);
    }
    *canvas = &g_ui_canvas;
}
