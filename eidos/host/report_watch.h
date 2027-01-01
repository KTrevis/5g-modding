#pragma once
#include <SDL3/SDL.h>

/* SDL can deliver focus, window and app events in different orders.
 * Only the matching resume event ends each suspension. */
typedef struct {
    SDL_AtomicInt background, minimized, unfocused, heartbeat;
    int last;
    Uint64 since, previous;
} ReportWatch;

static inline void watch_event(ReportWatch *w, Uint32 type)
{
    switch (type) {
    case SDL_EVENT_WILL_ENTER_BACKGROUND:
    case SDL_EVENT_DID_ENTER_BACKGROUND: SDL_SetAtomicInt(&w->background, 1); break;
    case SDL_EVENT_DID_ENTER_FOREGROUND: SDL_SetAtomicInt(&w->background, 0); break;
    case SDL_EVENT_WINDOW_MINIMIZED: SDL_SetAtomicInt(&w->minimized, 1); break;
    case SDL_EVENT_WINDOW_RESTORED:
    case SDL_EVENT_WINDOW_MAXIMIZED: SDL_SetAtomicInt(&w->minimized, 0); break;
    case SDL_EVENT_WINDOW_FOCUS_LOST: SDL_SetAtomicInt(&w->unfocused, 1); break;
    case SDL_EVENT_WINDOW_FOCUS_GAINED: SDL_SetAtomicInt(&w->unfocused, 0); break;
    default: return;
    }
    SDL_AddAtomicInt(&w->heartbeat, 1);
}

/* Only the watchdog thread owns the clock. Report once per stall. */
static inline bool watch_stalled(ReportWatch *w, Uint64 now, bool playing)
{
    int tick = SDL_GetAtomicInt(&w->heartbeat);
    if (!playing || !tick || tick != w->last || now - w->previous > 2000 ||
        SDL_GetAtomicInt(&w->background) || SDL_GetAtomicInt(&w->minimized) ||
        SDL_GetAtomicInt(&w->unfocused))
        w->since = now;
    w->last = tick;
    w->previous = now;
    if (!w->since || now - w->since < 15000) return false;
    w->since = 0;
    return true;
}
