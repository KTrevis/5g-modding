/*
 * engine/g3d/look.h -- the field's look: what the GPU renderer adds to the DS
 * picture (docs/look.md).
 *
 * The game's own light stays baked in the vertex colours.  A look puts on top
 * of it a sun with cast shadows, lights standing in the map, glowing
 * textures, mist, light shafts and a camera's finish (depth of field, bloom,
 * colour).  A mod describes one as a list of numbers (LOOK_PARAMS, in this
 * order; Mod.Game.SetLook); sdk/field_look.c fades from one to the next, finds
 * the lamps in the frame and fills G3dLook, which travels in the snapshot;
 * engine/platform/plat_gl_look.c draws it.
 *
 * Lengths are map units: 16 a tile.  Colours are linear light, 1 = the
 * texture as the game draws it.
 */
#ifndef EIDOS_G3D_LOOK_H
#define EIDOS_G3D_LOOK_H

#include "types.h"

/* X(name, floats).  mods/visual-effects/look.lua packs the same list, and
 * tests/test_look.py compares the two. */
#define LOOK_PARAMS(X) \
    X(sunDir, 3)        /* towards the sun: x east, y up, z south */ \
    X(sunColor, 3) \
    X(shadow, 1)        /* 0 none .. 1: no sun at all in the shadow */ \
    X(shadowSoft, 1)    /* the edge's width, map units */ \
    X(skyColor, 3)      /* the ambient light on what faces up ... */ \
    X(groundColor, 3)   /* ... and on what faces down */ \
    X(tint, 1)          /* how much of the game's own light colour stays */ \
    X(relief, 1)        /* how much the sun's angle shades a wall */ \
    X(cookie, 1)        /* the light's patches: 0 none .. 1 */ \
    X(cookieSize, 1) \
    X(cookieSpeed, 1) \
    X(cookieLeaves, 1)  /* 0 wide clouds, 1 broken foliage, 2 a window's panes */ \
    X(lamps, 1)         /* the gain of the lights in the map */ \
    X(glow, 1)          /* the gain of the glowing textures */ \
    X(halo, 1)          /* the light seen in the air round a lamp */ \
    X(playerColor, 3)   /* a light carried by the player */ \
    X(playerRadius, 1) \
    X(fogColor, 3) \
    X(fogDensity, 1)    /* with the distance past the player, a tile */ \
    X(mist, 1)          /* a drifting bank on the ground: its thickness */ \
    X(mistHeight, 1) \
    X(shafts, 1)        /* the sun seen in the air */ \
    X(rim, 1)           /* the lit outline of the people */ \
    X(bloom, 1) \
    X(bloomThreshold, 1) \
    X(focusBlur, 1)     /* depth of field: the widest blur, 1/1000 of the height */ \
    X(focusNear, 1)     /* sharp up to this far before the player ... */ \
    X(focusFar, 1)      /* ... and behind, tiles */ \
    X(occlusion, 1)     /* the dark of the corners */ \
    X(exposure, 1) \
    X(contrast, 1) \
    X(saturation, 1) \
    X(gain, 3)          /* the colour of the light tones ... */ \
    X(lift, 3)          /* ... and of the dark ones */ \
    X(vignette, 1) \
    X(water, 1)         /* the glints on the water */ \
    X(room, 4)          /* a room under a ceiling: its west, north, east and south walls ... */ \
    X(ceiling, 1)       /* ... and its height; 0: the open sky.  The sun then comes in by the sides alone, \
                           through the panes (LOOK_PANE) or where the map has no wall */ \
    X(beams, 1)         /* the light seen in the air of that room: a beam from each window of the sunny side ... */ \
    X(beamAt, 1)        /* ... the middle of the first window, along z ... */ \
    X(beamStep, 1)      /* ... and the way to the next */

typedef struct LookParams {
#define X(name, n) float name[n];
    LOOK_PARAMS(X)
#undef X
} LookParams;
#define LOOK_FLOATS (sizeof(LookParams) / sizeof(float))

/* A light standing in the map. */
typedef struct LookLight {
    float pos[3], radius;
    float color[3], halo;
} LookLight;
#define LOOK_LIGHTS 24          /* drawn at once */

/* A texture that glows, or water: which of its texels, and as what. */
typedef struct LookGlow {
    float from[3], range;       /* texels this near (0..1) this colour; range 0: all of them */
    float emit[3], keep;        /* the light they give; keep: how much of the texel's own colour in it */
} LookGlow;
#define LOOK_GLOWS 64           /* in one frame */

/* One polygon of the frame. */
typedef struct LookPoly {
    float n[3];                 /* its normal in the map, facing the camera */
    float code;                 /* LOOK_SPRITE | LOOK_WATER | LOOK_SIGN | LOOK_PANE | (LookGlow + 1) * LOOK_GLOW */
    float lights;               /* a bit for each of the frame's lights that reaches it (a float holds 24) */
} LookPoly;
#define LOOK_SPRITE 1
#define LOOK_WATER 2
#define LOOK_SIGN 4             /* a sign to the player, not a thing of the map: its own colours, sharp */
#define LOOK_PANE 8             /* glass: the sun shines through it, and only its frame has a shadow */
#define LOOK_GLOW 16

typedef struct G3dLook {
    u32 on;
    u32 battle;                 /* a battle on the real map: the light is put on the finished picture, from its depth
                                   (the camera below is the battle's, in the field's own coordinates) */
    float to_map[3][4];         /* ... a point of the battle's space in them: x, y, z = row . (p, 1) */
    /* the camera: clip x = px * (x to the right) + sx * depth, clip y = py * (y up), clip w = depth */
    float eye[3], target[3];
    float eye_mid[3], target_mid[3];    /* the same half a view earlier (g3d_hw_snapshot's midpoint) */
    float right[3], up[3], fwd[3];
    float px, py, sx, znear, zfar;
    float time;                 /* seconds, for what drifts */
    float light[3];             /* the zone's own light colour, taken out of the lamps' */
    LookParams p;
    u32 n_lights;
    LookLight lights[LOOK_LIGHTS];
    u32 n_glows;
    LookGlow glows[LOOK_GLOWS];
    const LookPoly *polys;      /* one a polygon of the snapshot */
    const u8 *tex_kind;         /* a battle: one a texture of its map: 1 water, + (LookGlow + 1) * 2 */
    u32 n_tex_kind;
} G3dLook;

#endif
