/* All quantity pickers send the same directional keys to their owners. */
#include <assert.h>
#include "../engine/ui/quantity.c"

static const UiSpot *tap;
static int wheel;
static u32 pressed;

int ui_spot_hit(const UiSpot *spot) { return spot == tap ? EIDOS_UI_CLICK : 0; }
int eidos_ui_wheel(EidosUiRect area) { return wheel; }
void ui_game_key(u32 key)
{
    assert(!pressed);
    pressed = key;
}

int main(void)
{
    UiSpot target[4] = {0};
    UiQuantitySpots spots = {target, target + 1, target + 2, target + 3};
    const u32 keys[] = {BW_KEY_LEFT, BW_KEY_DOWN, BW_KEY_UP, BW_KEY_RIGHT};
    EidosUiRect area = {0, 0, 320, 180};

    for (int i = 0; i < 4; i++) {
        tap = &target[i];
        pressed = 0;
        ui_quantity_input(area, spots);
        assert(pressed == keys[i]);
    }
    tap = NULL;
    for (wheel = -1; wheel <= 1; wheel++) {
        pressed = 0;
        ui_quantity_input(area, spots);
        assert(pressed == (wheel < 0 ? BW_KEY_DOWN : wheel > 0 ? BW_KEY_UP : 0));
    }
}
