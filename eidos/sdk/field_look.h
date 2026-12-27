/* sdk/field_look.h -- the look a mod gives the field (engine/g3d/look.h, docs/look.md). */
#ifndef EIDOS_FIELD_LOOK_H
#define EIDOS_FIELD_LOOK_H

#include "types.h"

enum { LOOK_PART_PARAMS, LOOK_PART_LIGHTS, LOOK_PART_TEXTURES };

/* Mod.Game.SetLook: one part of the look, replaced whole; `n` 0 takes it away.
 * PARAMS: a LookParams, reached over `frames` 1/60 s.  LIGHTS: up to 128
 * LookLight.  TEXTURES: up to 1024 records (field_look.c TexRule).
 * 0 when the bytes are no such part. */
int eidos_look_set(u32 slot, int part, const void *bytes, u32 n, u32 frames);
/* 1: the renderer draws the field with it. */
int eidos_look_shown(void);
/* A mod stopped: what it had set goes. */
void eidos_look_release(u32 slot);

#endif
