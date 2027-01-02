#ifndef EIDOS_QUANTITY_STEP_H
#define EIDOS_QUANTITY_STEP_H

/* For menus without a native quantity handler. Pass KEY_GetRepeat() and
 * inclusive bounds. One direction wins even when two keys are held. */
static inline int bw_quantity_step(int amount, int minimum, int maximum, unsigned keys)
{
    if (keys & 0x40) amount++;
    else if (keys & 0x80) amount--;
    else if (keys & 0x10) amount += 10;
    else if (keys & 0x20) amount -= 10;
    return amount < minimum ? minimum : amount > maximum ? maximum : amount;
}
#endif
