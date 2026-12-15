#include "console.h"
#include "overlay.h"
#include "lua/runtime.h"
#include "mod_loader.h"
#include <stdio.h>
#include <string.h>

enum { HISTORY = 32, ROW = 15, BADGE = 78 };
static struct {
    int open, dragging, scroll, target;
    int width, height, canvas_w, canvas_h, x, y, w, h, errors;
    char input[BW_LUA_INPUT], draft[BW_LUA_INPUT], history[HISTORY][BW_LUA_INPUT];
    int count, back;
} ui = {.target = -1};

static int next_mod(int slot)
{
    for (int j = 0; j < BW_MOD_LOADER_MAX; ++j) {
        slot = (slot+1) % BW_MOD_LOADER_MAX;
        if (bw_lua_name(slot)) return slot;
    }
    return -1;
}

static int clamp(int n, int lo, int hi)
{
    return n > hi ? hi : n < lo ? lo : n;
}

static void history(int delta)
{
    if (!ui.back) strcpy(ui.draft, ui.input);
    ui.back = clamp(ui.back + delta, 0, ui.count);
    strcpy(ui.input, ui.back ? ui.history[ui.count-ui.back] : ui.draft);
}

static void submit(void)
{
    if (!*ui.input || ui.target < 0) return;
    if (ui.count == HISTORY) {
        memmove(ui.history, ui.history+1, (HISTORY-1)*BW_LUA_INPUT);
        --ui.count;
    }
    strcpy(ui.history[ui.count++], ui.input);
    bw_lua_eval(ui.target, ui.input);
    ui.input[0] = 0;
    ui.back = ui.scroll = 0;
}

int lua_console_input(int action, int x, int y, const char *text)
{
    if (action == CONSOLE_TOGGLE || action == CONSOLE_CLOSE) {
        ui.open = action == CONSOLE_TOGGLE && !ui.open;
        ui.dragging = 0;
        ui.scroll = 0;
        return ui.open;
    }
    if (action == CONSOLE_DOWN || action == CONSOLE_DRAG) {
        x = x * ui.canvas_w / 10000 - ui.x;
        y = y * ui.canvas_h / 10000 - ui.y;
    }
    if (!ui.open) {
        if (action == CONSOLE_DOWN && ui.errors && x >= ui.w-BADGE && x < ui.w && y >= 0 && y < 22) {
            ui.open = 1;
            ui.scroll = 0;
        }
        return ui.open;
    }
    size_t n = strlen(ui.input);
    switch (action) {
    case CONSOLE_TEXT:
        if (text && n + strlen(text) < sizeof ui.input) strcpy(ui.input+n, text);
        break;
    case CONSOLE_BACKSPACE:
        if (n) {
            while (--n && ((unsigned char)ui.input[n] & 0xc0) == 0x80) {}
            ui.input[n] = 0;
        }
        break;
    case CONSOLE_ENTER: submit(); break;
    case CONSOLE_PREV: history(1); break;
    case CONSOLE_NEXT: history(-1); break;
    case CONSOLE_TAB: bw_lua_complete(ui.target, ui.input); ui.scroll = 0; break;
    case CONSOLE_PAGE: ui.scroll = clamp(ui.scroll+x, 0, 65535); break;
    case CONSOLE_MOD: ui.target = next_mod(ui.target); break;
    case CONSOLE_UP: ui.dragging = 0; break;
    case CONSOLE_DRAG:
        if (ui.dragging) {
            ui.width = x > 220 ? x : 220;
            ui.height = y > 100 ? y : 100;
        }
        break;
    case CONSOLE_DOWN:
        if (x < 0 || y < 0 || x >= ui.w || y >= ui.h) break;
        if (x >= ui.w-24 && y >= ui.h-24) ui.dragging = 1;
        break;
    }
    return ui.open;
}

static void label(EidosUiCtx c, int x, int y, int width, const char *text, u32 color)
{
    if (width <= 0) return;
    ui_clip(&c, x, y, width, ROW);
    ui_text(&c, x, y, text, color, UI_INK, UI_FONT_MEDIUM, 1);
}

/* Measure with the same font as label(). Only split inside a word if
 * the word alone exceeds the available width. */
static int wrap_line(char *text, int width)
{
    int len = (int)strcspn(text, "\n");
    int newline = text[len] == '\n';
    text[len] = 0;
    if (ui_text_w(text, UI_FONT_MEDIUM) <= width) return len + newline;

    int lo = 0, hi = len;
    while (lo+1 < hi) {
        int mid = (lo+hi)/2;
        while (mid > lo && ((unsigned char)text[mid] & 0xc0) == 0x80) --mid;
        if (mid == lo) {
            ++mid;
            while (mid < hi && ((unsigned char)text[mid] & 0xc0) == 0x80) ++mid;
            if (mid == hi) break;
        }
        char saved = text[mid];
        text[mid] = 0;
        int fits = ui_text_w(text, UI_FONT_MEDIUM) <= width;
        text[mid] = saved;
        if (fits) lo = mid;
        else hi = mid;
    }
    if (newline) text[len] = '\n';
    for (int j = lo; j > 0; --j) {
        if (text[j] == ' ' || text[j] == '\t') {
            text[j] = 0;
            return j+1;
        }
    }
    return lo ? lo : hi; /* Always advance, even on malformed Lua strings. */
}

/* Walk newest-first, wrapping each entry before laying it out bottom-up. */
static void draw_log(EidosUiCtx c)
{
    int rows = (ui.h-28)/ROW, seen = 0;
    const BwLuaLog *entry;
    for (unsigned age = 0; (entry = bw_lua_log(age)); ++age) {
        char line[880];
        snprintf(line, sizeof line, "[%s] %s", entry->name, entry->text);
        int offsets[881], count = 0;
        for (int i = 0; line[i]; i += wrap_line(line+i, ui.w-16))
            offsets[count++] = i;
        for (int j = count-1; j >= 0; --j) {
            int row = seen++ - ui.scroll;
            if (row < 0) continue;
            if (row >= rows) return;
            if (j+1 < count) line[offsets[j+1]] = 0;
            u32 color = entry->level == BW_LUA_ERROR ? 0xffad81 :
                        entry->level == BW_LUA_COMMAND ? 0x8fe6dc : UI_WHITE;
            label(c, ui.x+8, ui.y+ui.h-23-(row+1)*ROW, ui.w-16, line+offsets[j], color);
        }
    }
    if (ui.scroll && seen <= ui.scroll) {
        ui.scroll = seen > rows ? seen-rows : 0;
        draw_log(c);
    }
}

void lua_console_draw(EidosUiCtx c)
{
    ui.canvas_w = c.canvas->w;
    ui.canvas_h = c.canvas->h;
    ui.x = c.safe_l;
    ui.y = c.safe_t;
    ui.w = ui.canvas_w-ui.x-c.safe_r;
    ui.h = ui.canvas_h-ui.y-c.safe_b;
    ui.errors = 0;
    for (int j = 0; j < BW_MOD_LOADER_MAX; ++j) ui.errors += bw_lua_error(j) != NULL;
    if (!bw_lua_name(ui.target)) ui.target = next_mod(-1);
    char buf[600];
    if (!ui.open) {
        if (ui.errors && ui.w >= BADGE) {
            int x = ui.x + ui.w-BADGE;
            ui_panel(&c, x, ui.y, BADGE, 22, 0, 4, 0x802d28, 0xffad81, 235);
            snprintf(buf, sizeof buf, "! %d   F1", ui.errors);
            label(c, x+8, ui.y+4, BADGE-12, buf, UI_WHITE);
        }
        return;
    }
    ui.w = clamp(ui.width ? ui.width : 620, 0, ui.w);
    ui.h = clamp(ui.height ? ui.height : 300, 0, ui.h);
    if (ui.w < 100 || ui.h < 84) return;
    int x = ui.x, y = ui.y, w = ui.w, h = ui.h;
    ui_panel(&c, x, y, w, h, 0, 4, 0x101923, 0x63849b, 212);
    draw_log(c);
    ui_panel(&c, x+5, y+h-23, w-32, 20, 0, 4, 0x09121d, 0x385566, 230);
    const char *target = ui.target < 0 ? "No mod" : bw_lua_name(ui.target);
    int prefix = clamp(((int)strlen(target)+3)*8, 0, w/3);
    label(c, x+8, y+h-20, prefix, target, UI_WHITE);
    int start = (int)strlen(ui.input) - (w-60-prefix)/8;
    if (start < 0) start = 0;
    while (((unsigned char)ui.input[start] & 0xc0) == 0x80) ++start;
    snprintf(buf, sizeof buf, "> %s_", ui.input+start);
    label(c, x+8+prefix, y+h-20, w-34-prefix, buf, 0x8fe6dc);
    label(c, x+w-20, y+h-20, 18, "//", UI_WHITE);
}
