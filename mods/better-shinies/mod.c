#include "eidos_wasm.h"

static const char archive[] = "a/0/0/4";

typedef struct {
    uint8_t header[40];
    uint16_t colors[16];
} Palette;

#define COUNT(a) (sizeof(a) / sizeof((a)[0]))
#include "catalog.h"

static unsigned shiny(unsigned index)
{
    return species[index] * 20 + 19;
}

static int read_palette(unsigned index)
{
    Palette *p = &original[index];
    return eidos_vfs_member_get(archive, shiny(index), p, sizeof *p) == sizeof *p
        && __builtin_memcmp(p->header, "RLCN", 4) == 0
        && __builtin_memcmp(p->header + 16, "TTLP", 4) == 0
        && __builtin_memcmp(p->header + 32, "\x20\0\0\0\x10\0\0\0", 8) == 0;
}

static int fail(const char *message, unsigned index)
{
    char line[64];
    unsigned n = 0, id = species[index];
    while (*message) line[n++] = *message++;
    line[n++] = '0' + id / 100;
    line[n++] = '0' + id / 10 % 10;
    line[n++] = '0' + id % 10;
    eidos_log(line, n);
    return -1;
}

int32_t eidos_mod_start(void)
{
    // Snapshot once per species before any overrides, even for cyclic references.
    for (unsigned i = 0; i < COUNT(species); ++i) {
        if (!read_palette(i))
            return fail("Invalid shiny palette for species ", i);
        for (unsigned j = 0; j < sizeof(Palette); ++j)
            ((uint8_t *)&result[i])[j] = ((const uint8_t *)&original[i])[j];
    }
    recolor();
    for (unsigned i = 0; i < COUNT(targets); ++i) {
        unsigned index = targets[i];
        if (eidos_vfs_member_set(archive, shiny(index), &result[index], sizeof(Palette))) {
            while (i > 0)
                eidos_vfs_member_clear(archive, shiny(targets[--i]));
            return fail("Cannot override shiny palette for species ", index);
        }
    }
    return 0;
}

void eidos_mod_stop(void) {}
