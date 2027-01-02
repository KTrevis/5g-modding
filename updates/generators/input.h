#pragma once
#include <stdint.h>
#include <string.h>
#include <math.h>
typedef uint8_t u8;
typedef uint32_t u32;

// Length-prefixed inputs, padded to four-byte boundaries.
static inline const u8 *take(const u8 **p, const u8 *end, u32 *n) {
    if (end-*p < 4) return NULL;
    memcpy(n,*p,4);
    *p += 4;
    if (*n > (u32)(end-*p)) return NULL;
    const u8 *data = *p;
    *p += (*n+3)&~3u;
    return data;
}
typedef struct { int16_t xyz[9]; u8 rgb[3], metal; } Face;
_Static_assert(sizeof(Face)==22,"BDG1");
