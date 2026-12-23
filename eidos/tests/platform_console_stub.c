/* Platform tests have no live game. Keep console input from pulling the
 * renderer and its game-only PC box functions into these executables. */
#include "../engine/lua_ui/console.h"

int lua_console_input(int action, int x, int y, const char *text)
{
    (void)action;
    (void)x;
    (void)y;
    (void)text;
    return 0;
}
