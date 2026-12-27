/* Exercise the worker -> SDL boundary without a USB or Bluetooth device. */
#undef NDEBUG
#include <assert.h>
#include <SDL3/SDL.h>
void switch2_start(void);
void switch2_stop(void);
void switch2_pump(void);
void nintendo_report(Uint64, Uint16, const Uint8 *, size_t);

static int count(void)
{
    int n = 0;
    SDL_free(SDL_GetGamepads(&n));
    return n;
}

int main(void)
{
    assert(SDL_Init(SDL_INIT_GAMEPAD));
    int base = count();
    switch2_start();
    Uint8 data[64] = {0x21,0x10,1,1,128,128,128,128};
    data[10] = 0x20;
    nintendo_report(4, 0x0337, data, 36);
    switch2_pump();
    assert(count() == base);
    nintendo_report(4, 0x0337, data, 37);
    switch2_pump();
    assert(count() == base + 2);
    SDL_JoystickID *ids = SDL_GetGamepads(NULL);
    int pressed = 0;
    for (int i = 0; ids[i]; ++i) {
        if (!SDL_IsJoystickVirtual(ids[i])) continue;
        SDL_Gamepad *pad = SDL_OpenGamepad(ids[i]);
        SDL_UpdateJoysticks();
        if (SDL_GetGamepadButton(pad, SDL_GAMEPAD_BUTTON_SOUTH)) {
            assert(SDL_GetGamepadButton(pad, SDL_GAMEPAD_BUTTON_START));
            pressed++;
        }
        SDL_CloseGamepad(pad);
    }
    SDL_free(ids);
    assert(pressed == 1);
    data[1] = 0;
    nintendo_report(4, 0x0337, data, 37);
    switch2_pump();
    assert(count() == base + 1);
    nintendo_report(4, 0x0337, NULL, 0);
    switch2_pump();
    assert(count() == base);
    nintendo_report(16, 0x2069, data, sizeof data);
    switch2_pump();
    assert(count() == base + 1);
    switch2_stop();
    assert(count() == base);
    SDL_Quit();
    return 0;
}
