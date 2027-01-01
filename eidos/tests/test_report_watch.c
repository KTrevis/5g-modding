/* Advance a virtual clock. No window, sleep or network access. */
#include "../host/report_watch.h"
#undef NDEBUG
#include <assert.h>

static ReportWatch monitor;
static Uint64 now;

static int sample(int count, bool active, bool pumping)
{
    int reports = 0;
    while (count--) {
        now += 500;
        if (pumping) SDL_AddAtomicInt(&monitor.heartbeat, 1);
        reports += watch_stalled(&monitor, now, active);
    }
    return reports;
}

int main(void)
{
    watch_event(&monitor, SDL_EVENT_WINDOW_MINIMIZED);
    watch_event(&monitor, SDL_EVENT_WINDOW_FOCUS_LOST);
    watch_event(&monitor, SDL_EVENT_WILL_ENTER_BACKGROUND);
    watch_event(&monitor, SDL_EVENT_DID_ENTER_BACKGROUND);
    watch_event(&monitor, SDL_EVENT_WINDOW_FOCUS_GAINED);
    assert(!sample(40, true, false));
    watch_event(&monitor, SDL_EVENT_WINDOW_RESTORED);
    assert(!sample(40, true, false));
    watch_event(&monitor, SDL_EVENT_DID_ENTER_FOREGROUND);
    assert(!sample(30, true, false));
    assert(sample(1, true, false) == 1);
    assert(!sample(40, true, false));
    watch_event(&monitor, SDL_EVENT_WINDOW_FOCUS_LOST);
    watch_event(&monitor, SDL_EVENT_DID_ENTER_FOREGROUND);
    assert(!sample(40, true, false));
    watch_event(&monitor, SDL_EVENT_WINDOW_FOCUS_GAINED);
    assert(!sample(40, true, true));
    assert(!sample(40, false, false));
    now += 30000;
    assert(!sample(30, true, false));
    assert(sample(1, true, false) == 1);
    return 0;
}
