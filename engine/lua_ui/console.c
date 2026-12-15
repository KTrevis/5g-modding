#include "console.h"
#include "overlay.h"
#include "lua/runtime.h"
#include "mod_loader.h"
#include <stdio.h>
#include <string.h>

enum { HISTORY = 32, ROW = 15, BADGE = 78, TAB_ROW = 23, TAB_TOP = 5, ALL_MODS = -1 };
typedef struct {
    char input[BW_LUA_INPUT], draft[BW_LUA_INPUT], history[HISTORY][BW_LUA_INPUT];
    int count, back;
    char name[80];
} Editor;

static struct {
    int open, dragging, scroll, target, selected;
    int width, height, canvas_w, canvas_h, x, y, w, h, errors;
    Editor editors[BW_MOD_LOADER_MAX];
    struct { int x, w, slot; } tabs[BW_MOD_LOADER_MAX+3];
    int tab_count;
} ui = {.target = -1, .selected = ALL_MODS};

static int adjacent_mod(int slot, int direction)
{
    for (int j = slot+direction; j >= 0 && j < BW_MOD_LOADER_MAX; j += direction)
        if (bw_lua_name(j)) return j;
    return direction < 0 ? ALL_MODS : slot;
}

static void select_tab(int slot)
{
    ui.selected = slot;
    if (slot != ALL_MODS) ui.target = slot;
    ui.scroll = 0;
}

static int clamp(int n, int lo, int hi)
{
    return n > hi ? hi : n < lo ? lo : n;
}

static void history(Editor *ed, int delta)
{
    if (!ed->back) strcpy(ed->draft, ed->input);
    ed->back = clamp(ed->back + delta, 0, ed->count);
    strcpy(ed->input, ed->back ? ed->history[ed->count-ed->back] : ed->draft);
}

static void submit(Editor *ed)
{
    if (!*ed->input) return;
    if (ed->count == HISTORY) {
        memmove(ed->history, ed->history+1, (HISTORY-1)*BW_LUA_INPUT);
        --ed->count;
    }
    strcpy(ed->history[ed->count++], ed->input);
    bw_lua_eval(ui.target, ed->input);
    ed->input[0] = 0;
    ed->back = ui.scroll = 0;
}

int lua_console_input(int action, int x, int y, const char *text)
{
    if (action == CONSOLE_TOGGLE || action == CONSOLE_CLOSE) {
        ui.open = action == CONSOLE_TOGGLE && !ui.open;
        ui.dragging = 0;
        select_tab(ALL_MODS);
        return ui.open;
    }
    if (action == CONSOLE_DOWN || action == CONSOLE_DRAG) {
        x = x * ui.canvas_w / 10000 - ui.x;
        y = y * ui.canvas_h / 10000 - ui.y;
    }
    if (!ui.open) {
        if (action == CONSOLE_DOWN && ui.errors && x >= ui.w-BADGE && x < ui.w && y >= 0 && y < 22) {
            ui.open = 1;
            select_tab(ALL_MODS);
        }
        return ui.open;
    }
    Editor *ed = ui.target >= 0 ? &ui.editors[ui.target] : NULL;
    if (!ed && action != CONSOLE_DOWN && action != CONSOLE_DRAG &&
        action != CONSOLE_UP && action != CONSOLE_PAGE) return ui.open;
    size_t n = ed ? strlen(ed->input) : 0;
    switch (action) {
    case CONSOLE_TEXT:
        if (text && n + strlen(text) < sizeof ed->input) strcpy(ed->input+n, text);
        break;
    case CONSOLE_BACKSPACE:
        if (n) {
            while (--n && ((unsigned char)ed->input[n] & 0xc0) == 0x80) {}
            ed->input[n] = 0;
        }
        break;
    case CONSOLE_ENTER: submit(ed); break;
    case CONSOLE_PREV: history(ed, 1); break;
    case CONSOLE_NEXT: history(ed, -1); break;
    case CONSOLE_TAB: bw_lua_complete(ui.target, ed->input); ui.scroll = 0; break;
    case CONSOLE_PAGE: ui.scroll = clamp(ui.scroll+x, 0, 65535); break;
    case CONSOLE_MOD:
        if (x == -1 || x == 1) select_tab(adjacent_mod(ui.selected, x));
        break;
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
        else if (y >= TAB_TOP && y < TAB_TOP+TAB_ROW) {
            for (int i = 0; i < ui.tab_count; ++i) {
                int dx = x - ui.tabs[i].x;
                int slot = ui.tabs[i].slot;
                if (dx >= 0 && dx < ui.tabs[i].w && (slot == ALL_MODS || bw_lua_name(slot))) {
                    select_tab(slot);
                    break;
                }
            }
        }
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

/* Keep hit boxes in canvas coordinates relative to the console. */
static void tab(EidosUiCtx c, int x, int w, int slot, const char *name, int error)
{
    int i = ui.tab_count++;
    ui.tabs[i].x = x;
    ui.tabs[i].w = w;
    ui.tabs[i].slot = slot;
    int active = slot == ui.selected;
    int y = ui.y+TAB_TOP;
    u32 fill = error ? 0x922d32 : active ? 0x21565b : 0x172b38;
    u32 edge = active ? 0x8fe6dc : error ? 0xff746e : 0x385566;
    ui_panel(&c, ui.x+x, y, w, TAB_ROW-2, 0, 4, fill, edge, 240);
    char alert[88];
    if (error) {
        snprintf(alert, sizeof alert, "! %s", name);
        name = alert;
    }
    int pad = clamp((w-ui_text_w(name, UI_FONT_MEDIUM))/2, 4, w/2);
    label(c, ui.x+x+pad, y+4, w-pad-4, name, active || error ? UI_WHITE : 0xb1c5d2);
}

static void draw_tabs(EidosUiCtx c)
{
    int slots[BW_MOD_LOADER_MAX+1] = {ALL_MODS}, count = 1, active = 0, width = 60;
    int first_error = BW_MOD_LOADER_MAX+1, last_error = -1;
    ui.tab_count = 0;
    for (int j = 0; j < BW_MOD_LOADER_MAX; ++j) {
        const char *name = bw_lua_name(j);
        if (!name) continue;
        if (j == ui.selected) active = count;
        if (bw_lua_error(j)) {
            if (count < first_error) first_error = count;
            last_error = count;
        }
        slots[count++] = j;
        int need = ui_text_w(name, UI_FONT_MEDIUM)+24;
        if (need > width) width = need;
    }
    int available = ui.w-10;
    int x = 5, first = 0, end = count;
    if (count*(width+3)-3 > available) {
        /* Reserve room for page arrows. The selected tab is always visible. */
        int capacity = clamp((available-48)/(width+3), 1, count);
        first = active/capacity*capacity;
        end = clamp(first+capacity, 0, count);
        width = clamp(width, 0, (available-48)/capacity-3);
        if (first) tab(c, x, 21, slots[first-1], "<", first_error < first);
        if (end < count) tab(c, ui.w-26, 21, slots[end], ">", last_error >= end);
        x += 24;
    }
    for (int j = first; j < end; ++j, x += width+3)
        tab(c, x, width, slots[j], j == 0 ? "Tous" : bw_lua_name(slots[j]),
            j != 0 && bw_lua_error(slots[j]) != NULL);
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
    int rows = (ui.h-28-TAB_ROW)/ROW, seen = 0;
    const BwLuaLog *entry;
    for (unsigned age = 0; (entry = bw_lua_log(age)); ++age) {
        if (ui.selected != ALL_MODS && (entry->slot != (u32)ui.selected ||
            strcmp(entry->name, ui.editors[ui.selected].name))) continue;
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
    for (int j = 0; j < BW_MOD_LOADER_MAX; ++j) {
        ui.errors += bw_lua_error(j) != NULL;
        /* Loader slots can be reused after a mod is disabled. */
        const char *name = bw_lua_name(j);
        Editor *ed = &ui.editors[j];
        if (strcmp(ed->name, name ? name : "")) {
            if (ui.selected == j) select_tab(ALL_MODS);
            memset(ed, 0, sizeof *ed);
            if (name) snprintf(ed->name, sizeof ed->name, "%s", name);
        }
    }
    if (!bw_lua_name(ui.target)) ui.target = adjacent_mod(-1, 1);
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
    draw_tabs(c);
    if (ui.target >= 0) {
        const char *input = ui.editors[ui.target].input;
        int prefix = 0;
        if (ui.selected == ALL_MODS) {
            const char *name = bw_lua_name(ui.target);
            prefix = clamp(ui_text_w(name, UI_FONT_MEDIUM)+6, 0, w/3);
            label(c, x+8, y+h-20, prefix, name, UI_WHITE);
        }
        int start = (int)strlen(input) - (w-60-prefix)/8;
        if (start < 0) start = 0;
        while (((unsigned char)input[start] & 0xc0) == 0x80) ++start;
        snprintf(buf, sizeof buf, "> %s_", input+start);
        label(c, x+8+prefix, y+h-20, w-34-prefix, buf, 0x8fe6dc);
    } else label(c, x+8, y+h-20, w-34, "No mod", UI_WHITE);
    label(c, x+w-20, y+h-20, 18, "//", UI_WHITE);
}
