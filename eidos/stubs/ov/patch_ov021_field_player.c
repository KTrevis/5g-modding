/*
 * patches: src/game/ov021/field_player.c FIELD_PLAYER_MoveGrid
 *
 * Only change the held keys delivered to grid movement. Menus, scripts
 * and battles still receive the actual B button. While a scene owns the
 * directions, the player walks: neither B nor the run toggle applies, and
 * a B press that closes a message does not flip the toggle.
 *
 * symbols:
 *   FIELD_PLAYER_GetGrid  0x021A36E0  thumb  ov021
 *   FIELD_PLAYER_GetFormCode  0x021A3098  thumb  ov021
 *   FIELD_PLAYER_GRID_Move  0x021A41B0  thumb  ov021
 */
typedef unsigned int u32;
extern void *FIELD_PLAYER_GetGrid(void *player);
extern u32 FIELD_PLAYER_GetFormCode(void *player);
extern void FIELD_PLAYER_GRID_Move(void *grid, u32 trigger, u32 held, u32 flags);
extern int eidos_settings_get(int id);
extern int bw_input_dpad_guided(void);
extern int bw_input_dpad_stop_pending(void);

enum { OPT_RUN_MODE = 26, BUTTON_B = 2, DPAD = 0xf0 };

void FIELD_PLAYER_MoveGrid(void *player, u32 trigger, u32 held, u32 flags)
{
    static int running;

    int toggle = eidos_settings_get(OPT_RUN_MODE);

    if (!toggle)
        running = 0;
    /* A player.step scene can take control after KEY_GetCont was sampled.
     * Do not start another tile before the next pad publication. */
    if (bw_input_dpad_stop_pending()) {
        trigger &= ~DPAD;
        held &= ~(DPAD | BUTTON_B);
    } else if (bw_input_dpad_guided()) {
        held &= ~BUTTON_B;
    } else if (toggle && (flags & 1) && FIELD_PLAYER_GetFormCode(player) == 0) {
        /* Sample every press, even between two steps. */
        if (trigger & BUTTON_B)
            running = !running;
        held = running ? held | BUTTON_B : held & ~BUTTON_B;
    }
    FIELD_PLAYER_GRID_Move(FIELD_PLAYER_GetGrid(player), trigger, held, flags);
}
