/* Flash writes can span many presentations. Publish the browser profile
 * only when Eidos has also committed the matching mod state. */
#include <stdint.h>

void __real_bw_mod_savedata_save_start(void);
int __real_bw_mod_savedata_save_done(int ok, uint32_t check);

static int state;

void __wrap_bw_mod_savedata_save_start(void)
{
    if (state >= 0) state = 1;
    __real_bw_mod_savedata_save_start();
}

int __wrap_bw_mod_savedata_save_done(int ok, uint32_t check)
{
    int result = __real_bw_mod_savedata_save_done(ok, check);
    if (state == 1) state = ok && result == 0 ? 0 : -1;
    return result;
}

__attribute__((export_name("web_save_state")))
int web_save_state(void)
{
    return state;
}

/* A rejected browser transaction disables writes for the rest of the
 * session. The in-memory flash image is no longer a saved game. */
__attribute__((export_name("web_save_failed")))
void web_save_failed(void)
{
    state = -1;
}
