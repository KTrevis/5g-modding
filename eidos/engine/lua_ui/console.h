#pragma once

/* Pointer coordinates are fractions of the window in units of 1/10000.
 * Return whether the console owns keyboard and pointer input. */
enum {
    CONSOLE_QUERY, CONSOLE_TOGGLE, CONSOLE_CLOSE, CONSOLE_TEXT,
    CONSOLE_BACKSPACE, CONSOLE_ENTER, CONSOLE_PREV, CONSOLE_NEXT,
    CONSOLE_TAB, CONSOLE_PAGE, CONSOLE_DOWN, CONSOLE_DRAG, CONSOLE_UP,
    CONSOLE_MOD
};
int lua_console_input(int action, int x, int y, const char *text);
