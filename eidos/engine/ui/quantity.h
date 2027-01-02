#ifndef EIDOS_UI_QUANTITY_H
#define EIDOS_UI_QUANTITY_H

#include "theme_pages.h"

/* The game owns the counter, bounds and repeat behaviour. Pointer input
 * produces the same keys as the directional pad, including steps of ten. */
void ui_quantity_input(EidosUiRect area, UiQuantitySpots spots);

typedef struct UiQuantityDialog {
    const char *prompt;
    const char *detail;   /* optional price, target level, etc. */
    const char *back;
    int amount;
    int live;             /* false while the game is printing the prompt */
} UiQuantityDialog;

void ui_quantity_dialog(EidosUiCtx *c, EidosUiRect area, const UiQuantityDialog *q);

#endif
