/*
 * engine/ui/battle/action.c -- the action menu (FIGHT, BAG, POKEMON, RUN).
 */

#include "battle.h"
#include "battle_profile.h"

extern u32 ov093_BTL_MAIN_GetOwnClientId(void *btlMain) __attribute__((weak));
extern int bw_ui_battle_auto_move(void) __attribute__((weak));

/* "What will X do?" for the Pokemon that is choosing.  The game's line
 * names the Pokemon itself, not the look Illusion gives it (its tag is
 * kind 12, which BTL_MSG fills from BTL_POKEPARAM_GetMon). */
extern void *ov093_BTL_MAIN_GetTrainerHandle(void *btlMain, int slot) __attribute__((weak));
extern const u16 *MYSTATUS_GetName(const void *mystatus) __attribute__((weak));

const char *bt_prompt_choosing(const Bt *b, char *buf, int cap)
{
    u8 *poke = rdp(b->core, 0xBC);
    MonView m;

    if (b->rule == 3 && ov093_BTL_MAIN_GetOwnClientId != NULL && ov093_BTL_MAIN_GetTrainerHandle != NULL
        && MYSTATUS_GetName != NULL) {
        /* a rotation battle: the game's line names the player, not a Pokemon (BTL_CLIENT_BuildActionPromptMessage:
         * bank 15 line 70, its tag the client's trainer name) */
        const void *me = ov093_BTL_MAIN_GetTrainerHandle(b->main, (int)ov093_BTL_MAIN_GetOwnClientId(b->main));
        const u16 *units = gptr_ok((u8 *)me) ? MYSTATUS_GetName(me) : NULL;
        char who[40];

        if (units != NULL) {
            (void)ui_utf8(units, 16, who, sizeof(who), 0);
            if (!msg_line_sub(15, 70, who, buf, cap)) {
                snprintf(buf, (size_t)cap, ui_trf("What will %s do?"), who);
            }
            return buf;
        }
    }
    bt_mon_view(gptr_ok(poke) ? poke : NULL, &m);
    if (!msg_line_sub(15, 69, m.own, buf, cap)) {
        snprintf(buf, (size_t)cap, ui_trf("What will %s do?"), m.own);
    }
    return buf;
}

/* ------------------------------------------------------------------ */
/* Action menu                                                         */
/* ------------------------------------------------------------------ */

static int action_match(void)
{
    Bt b;

    return bt_read(&b) && b.in != NULL && b.screen == 1;
}
extern int bw_battle_view_mon_box(int pos, float box[4]) __attribute__((weak));

/* The canvas box of the Pokemon at view position vp, or 0. */
int bt_mon_rect(EidosUiCtx *c, int vp, EidosUiRect *r)
{
    float box[4];
    int cw = c->canvas->w, ch = c->canvas->h;

    if (bw_battle_view_mon_box == NULL || !bw_battle_view_mon_box(vp, box)) {
        return 0;
    }
    r->x = (int)(box[0] * (float)cw) - 2;
    r->y = (int)(box[1] * (float)ch) - 2;
    r->w = (int)(box[2] * (float)cw) + 2 - r->x;
    r->h = (int)(box[3] * (float)ch) + 2 - r->y;
    return r->w > 4 && r->h > 4;
}

/* The view position of the Pokemon choosing now, or -1. */
int bt_chooser_vp(const Bt *b)
{
    u8 *poke = rdp(b->core, 0xBC);
    int vp;

    for (vp = 2; gptr_ok(poke) && vp <= 7; vp += 2) {
        if (bt_poke_at_view(b, vp) == poke) {
            return vp;
        }
    }
    return -1;
}

/* Several Pokemon on a side: the one choosing has corners (drawn first, so
 * the interface stays over them). */
void bt_chooser_corners(EidosUiCtx *c, const Bt *b)
{
    EidosUiRect r;
    int vp = b->rule == 1 || b->rule == 2 ? bt_chooser_vp(b) : -1;

    if (vp >= 0 && bt_mon_rect(c, vp, &r)) {
        ui_cursor_corners(c, r.x, r.y, r.w, r.h, UI_CYAN);
    }
}

void bt_command_prompt(char *buf, size_t size)
{
    const BwBattleCommand *command = bw_scripted_command(bw_battle.active ? bw_battle.choice : bw_battle.reaction);
    int status = bw_battle.mood >= 0 && bw_battle.mood <= 3 ? bw_battle.mood : 0;
    const char *text = command && *command->message ? command->message : bw_battle_profile.status[status];
    if (!*text) text = bw_battle_profile.status[0];
    if (*bw_battle_profile.stock)
        snprintf(buf, size, "%s  %s: %d", text, bw_battle_profile.stock, bw_battle.stock);
    else
        snprintf(buf, size, "%s", text);
}

/* The item leaves the trainer's projected hand and lands on the wild sprite. */
static void command_projectile(EidosUiCtx *c)
{
    int w = c->canvas->w, h = c->canvas->h;
    int t = bw_battle.choice && bw_battle.ready && bw_battle.reacting ?
            bw_battle_profile.throwFrames + 1 - bw_battle.delay : 0;
    int u = t - bw_battle_profile.releaseFrame, duration = bw_battle_profile.flightFrames;
    if (t > 0 && duration > 0 && u >= 0 && u <= duration) {
        const BwBattleCommand *command = bw_scripted_command(bw_battle.choice);
        if (!command || !command->icon) return;
        const UiImage *item = ui_item_icon(command->icon);
        EidosUiRect foe, trainer;
        int x = w/3, y = h/2;
        int tx = 7*w/10, ty = h/3;
        if (u == 0 && bw_battle_profile.release) eidos_ui_sound(bw_battle_profile.release);
        if (u == duration && command->impact) eidos_ui_sound(command->impact);
        if (bt_mon_rect(c, 1, &foe)) {
            tx = foe.x + foe.w/2;
            ty = foe.y + foe.h/2;
        }
        if (bw_battle_profile.trainer && bt_mon_rect(c, BW_NEAR_TRAINER, &trainer)) {
            x = trainer.x + trainer.w;
            y = trainer.y + trainer.h/5;
        }
        int px = x + (tx-x)*u/duration;
        int py = y + (ty-y)*u/duration - (int)((long long)h*u*(duration-u)/((long long)duration*duration));
        if (item) ui_image(c, px-item->w/2, py-item->h/2, item, 1);
    }
}

static void action_run(EidosUiCtx *c, EidosUiView *view, const EidosUiFrame *in)
{
    static const char *const hints[] = { "A", "Select", "B", "Back" };
    static const u32 keys[] = { BW_KEY_A, BW_KEY_B };
    /* result order of the game: 0 FIGHT, 1 BAG, 2 POKEMON, 3 RUN; on the
     * sheet the same order, two by two */
    static const int tap_x[4] = { 127, 40, 215, 128 };
    static const int tap_y[4] = { 84, 167, 167, 171 };
    Bt b;
    Shell sh;
    UiBattleLayout l;
    const UiThemeOps *theme = ui_theme_active();
    int i, hovered = -1, cur, can_back;
    const char *names[4];
    u32 colors[4] = { UI_FIGHT, UI_BAGY, UI_MON, UI_RUN };
    char run_label[16];
    char prompt_buf[96];
    int en[4];

    if (!bt_read(&b) || b.in == NULL) {
        return;
    }
    view->mode = EIDOS_VIEW_WORLD;
    view->hide_2d = 1;
    bt_shell_layout(c, &b, &sh);
    bt_battle_begin(c, &sh, &l, UI_BATTLE_COMMANDS);
    if (bw_battle.active) {
        command_projectile(c);
    } else {
        bt_chooser_corners(c, &b);
    }
    keys_live(&b);
    cur = bt_input_cursor(&b);
    bt_note_key_choice(&b, cur);
    can_back = b.aux != NULL ? b.aux[0x8B] : 0;
    names[0] = ui_tr("FIGHT");
    names[1] = ui_tr("BAG");
    names[2] = ui_tr("POK\xC3\x89MON");
    snprintf(run_label, sizeof(run_label), "%s", can_back ? ui_tr("BACK") : ui_tr("RUN"));
    names[3] = run_label;
    if (bw_scripted_turn()) {
        for (i = 0; i < 4; i++) {
            const char *label = bw_battle_profile.commands[i].label;
            if (*label) names[i] = label;
        }
    }
    for (i = 0; i < 4; i++) {
        en[i] = b.in[0x25A + i] != 0;
    }

    /* hit regions first so the hover is known when drawing */
    for (i = 0; i < 4; i++) {
        int st = hit(c, l.cmd[i].x, l.cmd[i].y, l.cmd[i].w, l.cmd[i].h);

        if (st & EIDOS_UI_HOVER) {
            hovered = i;
        }
        if ((st & EIDOS_UI_CLICK) && en[i]) {
            bt_tap_request(tap_x[i], tap_y[i], bt_sig(&b, 1), in->frame);
            bt_note_click(&b, i);
            cur = i;
        }
    }
    if (bw_ui_battle_auto_move != NULL && bw_ui_battle_auto_move() != 0 && en[0]) {
        int t = auto_tick(1, in->frame);

        eidos_ui_take_keys(BW_KEY_A | BW_KEY_B);

        if (t >= 40 && (t - 40) % 60 == 0) {
            bt_tap_request(tap_x[0], tap_y[0], bt_sig(&b, 1), in->frame);
            bt_note_click(&b, 0);
            cur = 0;
        }
    }
    {
        int to = bt_grid_step(en, cur, theme->battle_layout != NULL ? l.cmd : NULL);

        if (to >= 0) {
            bt_set_input_cursor(&b, to);
            cur = to;
        }
    }
    for (i = 0; i < 4; i++) {
        int sel = g_bt_click_cur >= 0 ? cur == i : hovered >= 0 ? hovered == i : cur == i;
        const EidosUiRect *r = &l.cmd[i];

        if (theme->battle_command != NULL) {
            theme->battle_command(c, r->x, r->y, r->w, r->h, i, names[i], colors[i], sel && en[i], en[i]);
        } else {
            bt_action_tile(c, r->x, r->y - (sel && en[i] ? 1 : 0), r->w, r->h, names[i], colors[i],
                        sel && en[i], en[i]);
        }
    }
    bt_tap_service(bt_sig(&b, 1), in->frame);
    if (eidos_ui_right_click() && can_back) {
        eidos_ui_press(BW_KEY_B, 2);
    }
    if (bw_battle_profile.commandsEnabled) bt_command_prompt(prompt_buf, sizeof prompt_buf);
    else bt_prompt_choosing(&b, prompt_buf, sizeof(prompt_buf));
    bt_shell_draw(c, &b, &sh, prompt_buf, bw_battle_profile.commandsEnabled);
    bt_draw_hint_strip(c, 0, c->canvas->w, hints, can_back ? 2 : 1, keys);
}

const EidosUiRecipe bt_recipe_action = { "battle_action", action_match, action_run, NULL, 0 };
