#include <stdio.h>
#include "quantity.h"
#include "game_state.h"
#include "input.h"
#include "ui_lang.h"

void ui_quantity_input(EidosUiRect area, UiQuantitySpots spots)
{
    const int wheel = eidos_ui_wheel(area);

    if (ui_spot_hit(spots.less10) & EIDOS_UI_CLICK) {
        ui_game_key(BW_KEY_LEFT);
    } else if (ui_spot_hit(spots.more10) & EIDOS_UI_CLICK) {
        ui_game_key(BW_KEY_RIGHT);
    } else if (wheel > 0 || (ui_spot_hit(spots.more) & EIDOS_UI_CLICK)) {
        ui_game_key(BW_KEY_UP);
    } else if (wheel < 0 || (ui_spot_hit(spots.less) & EIDOS_UI_CLICK)) {
        ui_game_key(BW_KEY_DOWN);
    }
}

/* The shop's standard buttons and number field. */
static int button(EidosUiCtx *c, EidosUiRect r, const char *label)
{
    const int st = eidos_ui_hit(r);

    ui_panel(c, r.x, r.y, r.w, r.h, UI_CUT_TL | UI_CUT_BR, 3,
             (st & EIDOS_UI_HOVER) ? 0x124A7Au : 0x0B2646u,
             (st & EIDOS_UI_HOVER) ? UI_WHITE : 0x0A4F82u, 255);
    ui_text(c, r.x + (r.w - ui_text_w(label, UI_FONT_LARGE)) / 2, r.y + ui_text_y(r.h, UI_FONT_LARGE),
            label, UI_WHITE, 0x041428u, UI_FONT_LARGE, 1);
    return (st & EIDOS_UI_CLICK) != 0;
}

static void standard_row(EidosUiCtx *c, EidosUiRect row, int amount, UiQuantitySpots *spots)
{
    char num[24];
    const int x = row.x, y = row.y, h = row.h;

    spots->less10->r = ui_rect(x, y, 28, h);
    spots->less->r = ui_rect(x + 32, y, 24, h);
    spots->more->r = ui_rect(x + 116, y, 24, h);
    spots->more10->r = ui_rect(x + 144, y, 28, h);
    button(c, spots->less10->r, "-10");
    button(c, spots->less->r, "-");
    snprintf(num, sizeof num, "\xC3\x97%d", amount);
    ui_panel(c, x + 60, y, 52, h, UI_CUT_TL | UI_CUT_BR, 3, 0x07182Cu, 0x0A4F82u, 255);
    ui_text(c, x + 60 + (52 - ui_text_w(num, UI_FONT_LARGE)) / 2, y + ui_text_y(h, UI_FONT_LARGE),
            num, UI_WHITE, 0x041428u, UI_FONT_LARGE, 1);
    button(c, spots->more->r, "+");
    button(c, spots->more10->r, "+10");
}

void ui_quantity_dialog(EidosUiCtx *c, EidosUiRect area, const UiQuantityDialog *q)
{
    const UiThemePages *pages = ui_theme_pages();
    const int themed = pages && pages->quantity;
    const int rw = themed ? 236 : 172, rh = themed ? 48 : 20;
    const int w = ui_min(area.w - 24, themed ? 380 : 320);
    const int lines = ui_max(1, ui_wrap(q->prompt, w - 24, UI_FONT_LARGE, NULL, NULL));
    const int detail = q->detail ? ui_text_w(q->detail, UI_FONT_LARGE) : 0;
    const int below = detail && rw + 12 + detail > w - 24;
    const int h = 20 + 16 * lines + rh + 34 + (below ? 20 : 0);
    const int x = area.x + (area.w - w) / 2, y = area.y + (area.h - h) / 2;
    const int right = x + w - 12, by = y + h - 28;
    UiSpot targets[4] = {0};
    UiQuantitySpots spots = {targets, targets + 1, targets + 2, targets + 3};
    EidosUiRect row = ui_rect(x + 12, y + 20 + 16 * lines, rw, rh);

    ui_fill(c, area.x + 6, area.y + 6, area.w - 12, area.h - 12, UI_INK, 120);
    ui_panel(c, x, y, w, h, UI_CUT_TL | UI_CUT_BR, 8, 0x06142Au, UI_SKY, 255);
    ui_text_wrapped(c, x + 12, y + 10, w - 24, 16, lines, q->prompt, UI_LIGHT, 0x041428u, UI_FONT_LARGE);
    if (themed) pages->quantity(c, row, q->amount, &spots);
    else standard_row(c, row, q->amount, &spots);
    if (detail) {
        int ty = below ? row.y + rh + 3 : row.y + ui_text_y(rh, UI_FONT_LARGE);
        ui_text(c, right - detail, ty, q->detail, UI_WHITE, 0x041428u, UI_FONT_LARGE, 1);
    }
    int ok = button(c, ui_rect(right - 118, by, 56, 20), ui_tr("OK"));
    int back = button(c, ui_rect(right - 56, by, 56, 20), q->back);
    if (!q->live) return;
    if (ok) ui_game_key(BW_KEY_A);
    else if (back) ui_game_key(BW_KEY_B);
    else ui_quantity_input(area, spots);
}
