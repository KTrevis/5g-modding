#pragma once
#include <SDL3/SDL.h>
#include "../engine/lua_ui/overlay.h"

void reports_init(const char *profile);
void reports_context(int map, int x, int y, int z, const char *quest, int ready, const char *name,
                     const char *current, const char *source, const char *flags);
void reports_lua(const char *trace);
void reports_crash(const char *kind, const char *trace);
void reports_open(void);
void reports_tick(void);
void reports_progress(void);
void reports_game_event(unsigned code, unsigned value);
void reports_command(unsigned op, unsigned pc);
void reports_pause(int paused);
void reports_draw(EidosUiCtx ctx);
bool reports_event(SDL_Event *event);
bool reports_modal(void);
