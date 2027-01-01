/* A single simulated DS plate. Use its cached result without scheduling
 * a game callback that would need the party heap to still be alive. */
#include <assert.h>
#include "party.h"
static u8 fixture_plate[0x44];
#define rdp(p,off) (fixture_plate)
#include "list.c"

int main(void)
{
    PartyView v = {.mode = 16};
    fixture_plate[5] = 0x8c;
    assert(party_label(&v, 0) == 0x8c);
    fixture_plate[5] = 0x8d;
    assert(party_label(&v, 0) == 0x8d);
    v.mode = 6;
    fixture_plate[5] = 0x8a;
    assert(party_label(&v, 0) == 0x8a);
    fixture_plate[5] = 0;
    assert(party_label(&v, 0) == 0);
}
