/* Nintendo input report 05 over BLE or USB, without the USB report ID.
 * Protocol reference: github.com/murphyjt/wavebird (see wavebird.LICENSE). */
#pragma once
#include <SDL3/SDL.h>

enum { JC_RIGHT = 0x2066, JC_LEFT = 0x2067, PRO2 = 0x2069, GC2 = 0x2073 };

static inline Uint16 switch2_product(const Uint8 *data, size_t size)
{
    if (size < 9 || data[5] != 0x7e || data[6] != 5) return 0;
    Uint16 product = data[7] | (data[8] << 8);
    switch (product) {
    case JC_LEFT: case JC_RIGHT: case PRO2: case GC2: return product;
    default: return 0;
    }
}

static SDL_Joystick *switch2_open(Uint16 product)
{
    SDL_VirtualJoystickDesc desc;
    SDL_INIT_INTERFACE(&desc);
    desc.type = SDL_JOYSTICK_TYPE_GAMEPAD;
    desc.vendor_id = 0x057e;
    desc.product_id = product;
    desc.name = product == GC2 ? "Nintendo GameCube" :
                product == JC_LEFT ? "Joy-Con 2 (L)" :
                product == JC_RIGHT ? "Joy-Con 2 (R)" : "Nintendo Switch 2 Pro";
    desc.nbuttons = SDL_GAMEPAD_BUTTON_DPAD_RIGHT + 1;
    desc.naxes = SDL_GAMEPAD_AXIS_COUNT;
    SDL_JoystickID id = SDL_AttachVirtualJoystick(&desc);
    if (!id) return NULL;
    SDL_Joystick *stick = SDL_OpenJoystick(id);
    if (!stick) SDL_DetachVirtualJoystick(id);
    return stick;
}

static void switch2_close(SDL_Joystick *stick)
{
    if (!stick) return;
    SDL_JoystickID id = SDL_GetJoystickID(stick);
    SDL_CloseJoystick(stick);
    SDL_DetachVirtualJoystick(id);
}

static void switch2_report(SDL_Joystick *stick, Uint16 product, const Uint8 *data, size_t size)
{
    if (size < 62 || !stick) return;
    /* Wire bit number for each SDL position, south through d-pad right.
     * GameCube's large A is south, B west, X east and Y north. */
    static const Uint8 standard[] = {2,3,0,1,8,12,9,11,10,22,6,17,16,19,18};
    static const Uint8 cube[] = {3,1,2,0,14,12,9,11,10,23,7,17,16,19,18};
    const Uint8 *bits = product == GC2 ? cube : standard;
    for (int i = 0; i < (int)SDL_arraysize(standard); ++i) {
        int bit = bits[i];
        SDL_SetJoystickVirtualButton(stick, i, (data[4 + bit/8] >> (bit%8)) & 1);
    }
    for (int side = 0; side < 2; ++side) {
        if (product == (side ? JC_LEFT : JC_RIGHT)) continue;
        const Uint8 *p = data + 10 + 3*side;
        int x = p[0] | ((p[1] & 15) << 8);
        int y = (p[1] >> 4) | (p[2] << 4);
        SDL_SetJoystickVirtualAxis(stick, 2*side, (Sint16)(16*x - 32768));
        SDL_SetJoystickVirtualAxis(stick, 2*side+1, (Sint16)(32767 - 16*y));
        int trigger = product == GC2 ? data[60+side] : (data[side ? 4 : 6] & 128 ? 255 : 0);
        SDL_SetJoystickVirtualAxis(stick, SDL_GAMEPAD_AXIS_LEFT_TRIGGER+side,
                                   (Sint16)(257*trigger - 32768));
    }
}
