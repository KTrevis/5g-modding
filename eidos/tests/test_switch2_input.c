/* Run without a window or Bluetooth hardware. */
#include "../host/switch2_input.h"
#undef NDEBUG
#include <assert.h>

int main(void)
{
    Uint16 products[] = { PRO2, GC2, JC_LEFT, JC_RIGHT };
    assert(SDL_Init(SDL_INIT_GAMEPAD));
    for (unsigned i = 0; i < SDL_arraysize(products); ++i) {
        Uint16 product = products[i];
        Uint8 adv[] = {0x53,5,0,0,0,0x7e,5,product & 255,product >> 8};
        assert(!switch2_product(adv, 8));
        assert(switch2_product(adv, sizeof adv) == product);
        adv[5] = 0;
        assert(!switch2_product(adv, sizeof adv));
        SDL_Joystick *stick = switch2_open(product);
        assert(stick);
        SDL_JoystickID id = SDL_GetJoystickID(stick);
        SDL_Gamepad *pad = SDL_OpenGamepad(id);
        assert(pad);
        SDL_GamepadType expected[] = { SDL_GAMEPAD_TYPE_NINTENDO_SWITCH_PRO,
            SDL_GAMEPAD_TYPE_GAMECUBE, SDL_GAMEPAD_TYPE_NINTENDO_SWITCH_JOYCON_LEFT,
            SDL_GAMEPAD_TYPE_NINTENDO_SWITCH_JOYCON_RIGHT };
        assert(SDL_GetGamepadTypeForID(id) == expected[i]);
        Uint8 data[62] = {0};
        if (product != JC_LEFT) data[4] = 8;
        if (product != JC_RIGHT) data[6] = 2;
        data[10] = data[13] = 255;
        data[11] = data[14] = 15;
        data[60] = 255;
        int button = product == JC_LEFT ? SDL_GAMEPAD_BUTTON_DPAD_UP :
                     product == GC2 ? SDL_GAMEPAD_BUTTON_SOUTH : SDL_GAMEPAD_BUTTON_EAST;
        switch2_report(stick, product, data, 61);
        SDL_UpdateJoysticks();
        assert(!SDL_GetGamepadButton(pad, button));
        switch2_report(stick, product, data, sizeof data);
        SDL_UpdateJoysticks();
        assert(SDL_GetGamepadButton(pad, button));
        assert(SDL_GetGamepadButton(pad, SDL_GAMEPAD_BUTTON_DPAD_UP) == (product != JC_RIGHT));
        assert(SDL_GetGamepadAxis(pad, SDL_GAMEPAD_AXIS_LEFTX) == (product == JC_RIGHT ? 0 : 32752));
        assert(SDL_GetGamepadAxis(pad, SDL_GAMEPAD_AXIS_RIGHTY) == (product == JC_LEFT ? 0 : 32767));
        if (product == GC2) assert(SDL_GetGamepadAxis(pad, SDL_GAMEPAD_AXIS_LEFT_TRIGGER) == 32767);
        data[4] = data[6] = 0;
        switch2_report(stick, product, data, sizeof data);
        SDL_UpdateJoysticks();
        assert(!SDL_GetGamepadButton(pad, button));
        SDL_CloseGamepad(pad);
        switch2_close(stick);
        assert(!SDL_IsJoystickVirtual(id));
    }
    SDL_Quit();
    return 0;
}
