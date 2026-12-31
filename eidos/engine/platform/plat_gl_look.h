/* engine/platform/plat_gl_look.h -- the look of the field on OpenGL (plat_gl_look.c, docs/look.md). */
#ifndef EIDOS_PLAT_GL_LOOK_H
#define EIDOS_PLAT_GL_LOOK_H

#include "hw3d.h"
#include "plat_gl_int.h"

/* 1: this GPU draws looks (its programs compiled, float targets work).  Asked at the first frame that has one. */
int eidos_look_ready(EidosGl *g);
/* The two sources of the polygons' program with the look in: k_fs3 with the look's own part put before main().
 * NULL when it does not fit. */
const char *eidos_look_vertex(void);
const char *eidos_look_fragment(const char *fs3);
/* The source of a battle map's program with the light of its water and glowing textures (k_fsb with LOOK), or NULL. */
const char *eidos_look_map_fragment(const char *fsb);
/* The look's uniforms for the program in use, and the sun's shadows on texture unit 5. */
void eidos_look_uniforms(EidosGl *g, GLuint prog, const G3dSnapshot *s);
/* The polygons' normals and kinds as vertex attribute 4 of the bound vertex array, one a vertex in the order the
 * polygons' own vertices are sent (each a fan). */
int eidos_look_vertices(EidosGl *g, const G3dSnapshot *s);
/* The opaque polygons' depth, laid before they are lit, so that what another one hides is not lit first. Into the
 * bound target, with eidos_look_vertices's array bound. */
void eidos_look_depth(EidosGl *g, const G3dSnapshot *s);
/* The sun's shadow map, from the vertices bound (attributes 0 and 1).  Changes the framebuffer, the viewport, the
 * program and the depth state. */
void eidos_look_shadows(EidosGl *g, const G3dSnapshot *s);
/* The camera's finish: `src` (sw x sh, light in half floats, its depth) to `dst`'s colour at w x h.  plain: the
 * colours alone, for the DS-size picture.  With G3dLook.battle `src` is a picture drawn without a look: it takes the
 * light here first, from its depth, its `pid` tells the game's own sprites from the map, and its `sign` holds what
 * the map and the sprites said of themselves (GlFb.sign). */
void eidos_look_finish(EidosGl *g, const GlFb *src, GlFb *dst, int w, int h, const G3dSnapshot *s, int plain);
/* The size to draw the polygons at for a picture of w x h: up to twice as large, less where the GPU has not the time.
 * The time is measured between eidos_look_time(g, battle, 1) and eidos_look_time(g, battle, 0).  The field and the
 * battles have a size each. */
void eidos_look_size(int battle, int w, int h, int *sw, int *sh);
void eidos_look_time(EidosGl *g, int battle, int begin);
/* The sun's shadow map of a battle's map, which stands still: 1 when it has to be drawn (a new scene, another sun),
 * with the target set and `rows` a battle point's place in it (clip x, y, z = row . (p, 1)); 0 when it is there. */
int eidos_look_battle_shadow(EidosGl *g, const G3dSnapshot *s, float rows[3][4]);
void eidos_look_destroy(EidosGl *g);

#endif
