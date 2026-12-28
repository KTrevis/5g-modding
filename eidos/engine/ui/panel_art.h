/* engine/ui/panel_art.h -- pictures and grounds of a mod's window (panel_art.c). */
#ifndef EIDOS_UI_PANEL_ART_H
#define EIDOS_UI_PANEL_ART_H

#include "kit.h"

/* A picture of a numbered archive, kept by the kit; NULL when there is none.
 * tw x th tiles of 4 bpp characters with their palette member, or 0 x 0 for
 * the first texture of a model or texture file. */
const UiImage *ui_panel_picture(const char *path, int image, int palette, int tw, int th);
/* `shape`: only the outline, filled with `color`. */
void ui_panel_image(EidosUiCtx *c, int x, int y, const UiImage *im, int scale, int shape, u32 color);
void ui_panel_shade(EidosUiCtx *c, int x, int y, int w, int h, u32 top, u32 bottom, int light);

#endif
