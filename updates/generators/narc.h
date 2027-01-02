#pragma once
#include "input.h"

static inline u32 word(const u8 *p) {
    u32 value;
    memcpy(&value, p, 4);
    return value;
}

// One archive member with the expected length.
static inline const u8 *member(const u8 *arc, u32 size, u32 id, u32 length) {
    if (size < 28 || memcmp(arc, "NARC", 4) || id >= word(arc + 24)) return NULL;
    u32 names = 16 + word(arc + 20);
    if (size < 8 || names > size - 8 || names < 28 + 8 * (id + 1)) return NULL;
    u32 skip = word(arc + names + 4);
    if (skip > size - names - 8) return NULL;
    u32 bank = names + skip + 8;
    u32 start = word(arc + 28 + 8 * id), end = word(arc + 32 + 8 * id);
    if (start > end || end > size - bank || end - start != length) return NULL;
    return arc + bank + start;
}
