/* Lighting modes shared by settings, the first-run previews and the SDK. */
#ifndef EIDOS_ENGINE_WORLD_SHADOW_STYLE_H
#define EIDOS_ENGINE_WORLD_SHADOW_STYLE_H

/* Keep the existing look = original / hd-2d profile values. */
enum { EIDOS_LOOK_ORIGINAL, EIDOS_LOOK_HD_2D, EIDOS_LOOK_COUNT };

/* Legacy IDs used by the sun renderer. These are not lighting mode indices. */
#define EIDOS_SHADOWS_SOFT     0
#define EIDOS_SHADOWS_SHARP    1
#define EIDOS_SHADOWS_ORIGINAL 2

/* Soft shadows are intentionally disabled. They cost too much on large maps
 * with classic lighting. Keep the renderer and its ID for compatibility.
 * Sharp is still used for sprite lighting and explicit renderer tests. */
static inline int eidos_shadow_style(int style)
{
    return style == EIDOS_SHADOWS_SHARP ? style : EIDOS_SHADOWS_ORIGINAL;
}

/* Only the classic sun pass projects battle sprites onto the ground.
 * HD-2D casts map shadows and lights sprites, so keep their own shadows. */
static inline int eidos_sun_replaces_sprite_shadows(int sun_valid, int hd_2d)
{
    return sun_valid && !hd_2d;
}

#endif
