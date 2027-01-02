#ifndef EIDOS_DISPLAY_VIEWPORT_H
#define EIDOS_DISPLAY_VIEWPORT_H

/* Rendering and stylus input must round the letterbox to the same pixels. */
typedef struct {
    int x, y, w, h;
} EidosDisplayViewport;

static inline EidosDisplayViewport eidos_ds_screen_viewport(int width, int height)
{
    int w = width < height * 4 / 3 ? width : height * 4 / 3;
    int h = height < width * 3 / 4 ? height : width * 3 / 4;
    EidosDisplayViewport view = { (width - w) / 2, (height - h) / 2, w, h };
    return view;
}

static inline int eidos_display_touch(EidosDisplayViewport view, float px, float py, int *x, int *y)
{
    px -= view.x;
    py -= view.y;
    if (!(px >= 0 && px < view.w && py >= 0 && py < view.h)) {
        return 0;
    }
    *x = (int)(px * 256 / view.w);
    *y = (int)(py * 192 / view.h);
    return 1;
}

#endif
