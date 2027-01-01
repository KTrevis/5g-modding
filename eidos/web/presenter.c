/* The software renderer produces the DS world. Use Eidos's own single-screen
 * recipes for the two RGBA interface layers, without a native GL context. */
#include "platform.h"
#include "ui.h"
#include "hw3d.h"
#include "dsmem.h"

__attribute__((import_module("eidos"), import_name("view")))
void web_view(int screen, int black, const EidosUiCanvas *canvas,
              const EidosUiCanvas *over, const char *scene,
              int hold, int keep, int hide, const u8 *frame3d, unsigned scale, int blur);

int __wrap_eidos_platform_presents_ui(const EidosPlatform *p)
{
    return p != NULL;
}

void __real_eidos_ui_frame(const EidosUiFrame *, EidosUiView *, const EidosUiCanvas **);

void __wrap_eidos_ui_frame(const EidosUiFrame *in, EidosUiView *view,
                           const EidosUiCanvas **canvas)
{
    __real_eidos_ui_frame(in, view, canvas);
    int screen = view->follow_3d ? !(bw_io_read16(0x04000304u) & 0x8000u) : view->world_screen;
    web_view(view->mode == EIDOS_VIEW_WORLD ? screen : 0, view->black_world,
             *canvas, eidos_ui_over(), eidos_ui_scene_name(),
             view->hold_world, view->keep_world, view->hide_2d,
             view->hide_2d ? g3d_hw_frame() : NULL, g3d_hw_frame_scale(), view->blur);
}

#include <SDL3/SDL.h>

// Use SDL's own layout and constants for events delivered by the web worker.
__attribute__((export_name("web_key")))
void web_key(SDL_Event *e, int scancode, int down)
{
    SDL_zero(*e);
    e->type = down ? SDL_EVENT_KEY_DOWN : SDL_EVENT_KEY_UP;
    e->key.scancode = (SDL_Scancode)scancode;
    e->key.down = down != 0;
}

__attribute__((export_name("web_pointer")))
int web_pointer(SDL_Event *e, int kind, int finger, int id, int button,
                float x, float y, int w, int h)
{
    SDL_zero(*e);
    if (kind == 3) {
        e->type = SDL_EVENT_MOUSE_WHEEL;
        e->wheel.integer_y = id;
        e->wheel.y = (float)id;
    } else if (finger) {
        e->type = kind == 0 ? SDL_EVENT_FINGER_DOWN :
                  kind == 1 ? SDL_EVENT_FINGER_MOTION : SDL_EVENT_FINGER_UP;
        e->tfinger.touchID = 1;
        e->tfinger.fingerID = (SDL_FingerID)id + 1;
        e->tfinger.x = x / (float)w;
        e->tfinger.y = y / (float)h;
        e->tfinger.pressure = kind == 2 ? 0.f : 1.f;
    } else if (kind == 1) {
        e->type = SDL_EVENT_MOUSE_MOTION;
        e->motion.x = x;
        e->motion.y = y;
    } else {
        e->type = kind == 0 ? SDL_EVENT_MOUSE_BUTTON_DOWN : SDL_EVENT_MOUSE_BUTTON_UP;
        e->button.which = button == 0 ? SDL_TOUCH_MOUSEID : 1;
        e->button.button = button == 3 ? SDL_BUTTON_RIGHT : SDL_BUTTON_LEFT;
        e->button.down = kind == 0;
        e->button.x = x;
        e->button.y = y;
    }
    return eidos_ui_touchpad_on();
}
