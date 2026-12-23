/* A sheet inside the one-screen X menu. All pointers below are borrowed
 * for one draw only. Reloading a mod replaces its entire snapshot. */
#include "mod_loader.h"
extern const char *bw_lua_journal(u32 slot) WEAK;

typedef struct {
    const char *group, *status, *color, *title, *detail;
} JournalRow;

enum { JOURNAL_SLOT = 7 }; /* 6 already means Back in the touch table. */
static int journal_open, journal_tab, journal_index, journal_scroll, journal_focus;

static const char *journal_field(const char **cursor)
{
    const char *value = *cursor;
    *cursor += strlen(value) + 1;
    return value;
}

static const char *journal_header(void)
{
    if (!bw_lua_journal || eidos_ui_try_state()) return NULL;
    for (u32 slot = 0; slot < BW_MOD_LOADER_MAX; slot++) {
        const char *p = bw_lua_journal(slot);
        if (p) return p;
    }
    return NULL;
}

static void journal_icon(const char *pixels)
{
    MenuIcon *icon = &g_icons[JOURNAL_SLOT];
    /* One sprite pixel per canvas pixel, like the six native menu icons. */
    enum { W = 22, H = 24 };
    if (icon->ok || strlen(pixels) != W * H) return;
    icon->w = W;
    icon->h = H;
    for (int i = 0; i < W * H; i++) {
        char ch = pixels[i];
        u32 rgb;
        switch (ch) {
        case 's': rgb = 0x2050A0; break;
        case 'b': rgb = 0x3878D8; break;
        case 'l': rgb = 0x60A8F8; break;
        case 'p': rgb = 0xA8D8FF; break;
        case 'w': rgb = 0xD8F0FF; break;
        default:  rgb = 0x102858; break;
        }
        u8 *out = icon->px + i * 4;
        out[0] = rgb >> 16;
        out[1] = rgb >> 8;
        out[2] = rgb;
        out[3] = ch == '.' ? 0 : 255;
    }
    icon->ok = 1;
}

static void journal_rows(int counts[2], JournalRow *rows, int first, int capacity)
{
    counts[0] = counts[1] = 0;
    for (u32 slot = 0; slot < BW_MOD_LOADER_MAX; slot++) {
        const char *p = bw_lua_journal(slot);
        if (!p) continue;
        for (int i = 0; i < 7; i++) journal_field(&p);
        while (*p) {
            JournalRow row;
            row.group = journal_field(&p);
            row.status = journal_field(&p);
            row.color = journal_field(&p);
            row.title = journal_field(&p);
            row.detail = journal_field(&p);
            int tab = !strcmp(row.group, "archive");
            int n = counts[tab]++;
            if (tab == journal_tab && n >= first && n - first < capacity) rows[n - first] = row;
        }
    }
}

typedef struct {
    EidosUiCtx c;
    int x, y, font;
    u32 color;
} JournalText;

static void journal_line(void *user, const char *start, int len)
{
    JournalText *t = user;
    char line[512];
    int n = len < (int)sizeof line ? len : (int)sizeof line - 1;
    while (n && n < len && ((unsigned char)start[n] & 0xC0) == 0x80) n--;
    memcpy(line, start, n);
    line[n] = 0;
    if (t->y + 16 >= t->c.clip.y && t->y < t->c.clip.y + t->c.clip.h)
        ui_text(&t->c, t->x, t->y, line, t->color, UI_INK, t->font, 1);
    t->y += t->font == UI_FONT_SMALL ? 12 : 16;
}

static void journal_block(JournalText *t, int width, const char *text, int font, u32 color)
{
    if (!*text) return;
    t->font = font;
    t->color = color;
    ui_wrap(text, width, font, journal_line, t);
    t->y += 4;
}

static void journal_run(EidosUiCtx *c, const EidosUiFrame *in, const char *title, const char *header)
{
    static const char *const keys[] = {"B", "Back", "Arrows", "Tab", "L", "Up", "R", "Down"};
    const char *tabs[2], *empty[2];
    for (int i = 0; i < 2; i++) tabs[i] = journal_field(&header);
    for (int i = 0; i < 2; i++) empty[i] = journal_field(&header);
    int cw = c->canvas->w, ch = c->canvas->h;
    int x = ui_safe_left(c) + 6, y = c->safe_t + 6;
    int w = cw - x - c->safe_r - 6, h = ch - ui_bar_h(c) - y - 6;
    JournalRow rows[8];
    int counts[2];
    journal_rows(counts, NULL, 0, 0);
    int max_height = 70 + 40 * ui_clamp(counts[0] > counts[1] ? counts[0] : counts[1], 4, 8);
    if (w > 500) { x += (w - 500) / 2; w = 500; }
    if (h > max_height) { y += (h - max_height) / 2; h = max_height; }
    int top = y + 60, body = h - 65, left = ui_clamp(w * 36 / 100, 110, 180);
    int pitch = body < 160 ? 32 : 40;
    int visible = ui_clamp(body / pitch, 1, 8);
    u32 k = eidos_ui_keys_pressed();
    eidos_ui_take_keys(BW_KEY_GAME);
    int hint = field_hint_bar(c, ch - ui_bar_h(c), cw, keys, 4);
    if (hint == 0 || field_right_click(in) || (k & (BW_KEY_B | BW_KEY_X | BW_KEY_Y))) {
        journal_open = 0;
        return;
    }
    ui_fill(c, 0, 0, cw, ch - ui_bar_h(c), UI_INK, 85);
    ui_panel(c, x + 3, y + 4, w, h, UI_CUT_TL | UI_CUT_BR, 6, UI_INK, UI_INK, 130);
    ui_panel(c, x, y, w, h, UI_CUT_TL | UI_CUT_BR, 6, UI_BODY, UI_EDGE2, 250);

    ui_text(c, x + 12, y + 6, title, UI_WHITE, UI_INK, UI_FONT_LARGE, 1);
    int next = journal_tab;
    if (hint == 1 || (k & (BW_KEY_LEFT | BW_KEY_RIGHT))) next = 1 - journal_tab;
    int tab_width = (w - 12) / 2;
    int hits[2];
    for (int i = 0; i < 2; i++) {
        EidosUiRect box = {x + 6 + i * tab_width, y + 27, tab_width, 26};
        hits[i] = eidos_ui_hit(box);
        if (hits[i] & EIDOS_UI_CLICK) next = i;
    }
    if (next != journal_tab) {
        journal_tab = next;
        journal_index = journal_scroll = 0;
        eidos_ui_sound(0x548);
    }
    for (int i = 0; i < 2; i++) {
        int tx = x + 6 + i * tab_width;
        int active = i == journal_tab;
        char label[80];
        snprintf(label, sizeof label, "%s  (%d)", tabs[i], counts[i]);
        ui_fill(c, tx, y + 27, tab_width, 24, active ? UI_NAVY2 :
                (hits[i] & EIDOS_UI_HOVER) ? UI_EDGE : UI_BODY2, 255);
        ui_fill(c, tx, y + 51, tab_width, 2, active ? UI_CYAN : UI_EDGE, 255);
        ui_text(c, tx + (tab_width - ui_text_w(label, UI_FONT_MEDIUM)) / 2, y + 32,
                label, active ? UI_WHITE : UI_LIGHT, UI_INK, UI_FONT_MEDIUM, 1);
    }
    int count = counts[journal_tab];
    if (!count) {
        const char *message = empty[journal_tab];
        ui_text(c, x + (w - ui_text_w(message, UI_FONT_MEDIUM)) / 2, top + body / 2 - 7,
                message, UI_LIGHT, UI_INK, UI_FONT_MEDIUM, 1);
        return;
    }
    int old = journal_index;
    int move = (k & BW_KEY_DOWN ? 1 : k & BW_KEY_UP ? -1 : 0)
        - eidos_ui_wheel((EidosUiRect){x, top, left, body});
    journal_index = (ui_clamp(old, 0, count - 1) + count + move % count) % count;
    int first = ui_clamp(journal_index - visible / 2, 0, count > visible ? count - visible : 0);
    journal_rows(counts, rows, first, visible);
    for (int i = 0; i < visible && first + i < count; i++) {
        EidosUiRect box = {x + 6, top + i * pitch, left - 8, pitch - 3};
        int hit = eidos_ui_hit(box);
        if (hit & EIDOS_UI_CLICK) journal_index = first + i;
    }
    if (old != journal_index) {
        journal_scroll = 0;
        eidos_ui_sound(0x548);
    }
    char position[40];
    snprintf(position, sizeof position, "%d / %d", journal_index + 1, count);
    ui_text(c, x + w - 10 - ui_text_w(position, UI_FONT_MEDIUM), y + 6,
            position, UI_CYAN, UI_INK, UI_FONT_MEDIUM, 1);
    for (int i = 0; i < visible && first + i < count; i++) {
        int ry = top + i * pitch;
        int selected = first + i == journal_index;
        u32 color = (u32)strtoul(rows[i].color, NULL, 16);
        EidosUiCtx label = *c;
        ui_panel(c, x + 6, ry, left - 8, pitch - 3, UI_CUT_BR, 4, selected ? UI_NAVY : UI_BODY2,
                 selected ? UI_CYAN : UI_EDGE, 255);
        if (selected) ui_fill(c, x + 6, ry + 1, 3, pitch - 5, UI_CYAN, 255);
        ui_clip(&label, x + 14, ry, left - 21, pitch - 3);
        ry += (pitch - 32) / 2;
        ui_text(&label, x + 14, ry + 2, rows[i].title, UI_WHITE, UI_INK, UI_FONT_MEDIUM, 1);
        ui_text(&label, x + 14, ry + 16, rows[i].status, color, UI_INK, UI_FONT_SMALL, 1);
    }
    const JournalRow *row = &rows[journal_index - first];
    int dx = x + left + 12, dw = w - left - 26;
    EidosUiRect detail = {dx, top, dw, body - 5};
    int scroll = (hint == 3 || (k & BW_KEY_R) ? 1 :
                 hint == 2 || (k & BW_KEY_L) ? -1 : 0) * 32
                 - eidos_ui_wheel(detail) * 16;
    JournalText text = {*c, dx, top + 2 - journal_scroll, 0, 0};
    ui_clip(&text.c, dx, top, dw, detail.h);
    /* Lua specifies the blocks and their order. Wrap at the actual font
     * width, using the same clipping and image cache as the field menu. */
    const char *p = row->detail;
    while (*p) {
        char style = *p++, block[1024];
        size_t size = strcspn(p, "\x1f");
        size_t len = size < sizeof block ? size : sizeof block - 1;
        while (len && len < size && ((unsigned char)p[len] & 0xC0) == 0x80) len--;
        memcpy(block, p, len);
        block[len] = 0;
        p += size;
        if (*p) p++;
        if (style == 'I') {
            text.y += 6;
            int item = atoi(block);
            const UiImage *icon = item ? ui_item_icon((u16)item) : field_pokedex_icon();
            if (icon && dw >= 115) {
                ui_image(&text.c, dx, text.y, icon, 1);
                text.x += 40;
                dw -= 40;
            }
        } else {
            if (style == 'H') text.y += 5;
            int font = style == 'T' ? UI_FONT_LARGE :
                       style == 'H' || style == 'R' ? UI_FONT_SMALL : UI_FONT_MEDIUM;
            u32 color = style == 'H' ? UI_CYAN : style == 'R' ? UI_HP_Y :
                        style == 'D' ? UI_LIGHT : UI_WHITE;
            journal_block(&text, dw, block, font, color);
        }
    }
    int height = text.y + journal_scroll - top;
    if (height > detail.h && detail.h > 0) {
        journal_scroll = ui_clamp(journal_scroll + scroll, 0, height - detail.h);
        int thumb = ui_clamp(detail.h * detail.h / height, 5, detail.h);
        int offset = journal_scroll * (detail.h - thumb) / (height - detail.h);
        ui_fill(c, x + w - 6, top, 2, detail.h, UI_EDGE, 255);
        ui_fill(c, x + w - 6, top + offset, 2, thumb, UI_CYAN, 255);
    } else journal_scroll = 0;
}
