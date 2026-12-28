/* Shared map, portrait and badge assets for regional displays. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "logo_cutin.h"
#include "port.h"
#include "region_assets.h"
#include "vfs.h"

_Static_assert(BW_REGION_BADGES == 8, "overlay 111 has eight portrait and badge slots");
enum {
    BADGE_TILES = BW_REGION_BADGES * 32 * 64 / 2,
    BADGE_PALETTES = BW_REGION_BADGES * 16 * 2
};

FILE *bw_region_open(const char *key, const char *suffix)
{
    char path[1024], file[48];
    if (!key || snprintf(file, sizeof file, "%s.%s", key, suffix) >= (int)sizeof file ||
        bw_data_path(path, sizeof path, file)) return NULL;
    return fopen(path, "rb");
}

int bw_region_load_asset(const char *key, const char *suffix, u8 *dest, size_t size)
{
    FILE *f = bw_region_open(key, suffix);
    if (!f) return 0;
    int ok = fread(dest, 1, size, f) == size && fgetc(f) == EOF;
    fclose(f);
    return ok;
}

/* Lua reads the positions when publishing a map. The UI also needs the
 * translated names. Parse both once, in exactly the same order. */
int bw_region_labels(const char *key, const BwMapLabel **labels)
{
    static BwMapLabel index[BW_REGION_MARKERS];
    static u32 generation;
    static char loaded[24];
    static int count;
    *labels = index;
    if (generation == bw_data_generation() && !strcmp(loaded, key)) return count;
    generation = bw_data_generation();
    snprintf(loaded, sizeof loaded, "%s", key);
    count = 0;
    FILE *f = bw_region_open(key, "txt");
    if (!f) return 0;
    char line[128];
    while (fgets(line, sizeof line, f)) {
        int zone, x, y;
        BwMapLabel label = {0};
        if (sscanf(line, "%5d %3d %3d %63[^\r\n]", &zone, &x, &y, label.name) != 4 ||
            (unsigned)zone >= 65535 || (unsigned)x >= 256 || (unsigned)y >= 168) continue;
        if (count == BW_REGION_MARKERS) { count = 0; break; }
        label.pos = (BwMarkerPosition){(u16)zone, (u8)x, (u8)y};
        index[count++] = label;
    }
    fclose(f);
    return count;
}

int bw_region_load_faces(const char *key, u8 *dest)
{
    return bw_region_load_asset(key, "leaders", dest, BW_LEADER_BYTES);
}

const u8 *bw_region_model_faces(const u8 *model, u32 length)
{
    if (!model || length < 24 || memcmp(model, "BMD0", 4)) return NULL;
    u32 offset = bw_rd32(model + 20);
    if (offset > length - 24) return NULL;
    const u8 *tex = model + offset;
    u32 size = bw_rd32(tex + 4), start = bw_rd32(tex + 20);
    if (memcmp(tex, "TEX0", 4) || size > length - offset || start < 300 ||
        start > size || size - start < BW_LEADER_BYTES || memcmp(tex + 172, "face1", 5))
        return NULL;
    return tex + start;
}

/* DS tiles store two pixels per byte. The plate has a 32-tile header
 * and eight 32 x 64 slots centered vertically in a 256 x 80 panel. */
static int badge_pixel(const u8 *skin, int x, int y)
{
    if ((unsigned)x >= 256 || (unsigned)y >= 64) return 0;
    int tile = (x / 32) * 32 + (y / 8) * 4 + (x % 32) / 8;
    u8 pair = skin[32 * tile + (y % 8) * 4 + (x % 8) / 2];
    return (pair >> (4 * (x & 1))) & 15;
}

static void badge_plate(u8 *tiles, const u8 *skin)
{
    for (int y = 5; y < 75; ++y) {
        for (int x = 2; x < 255; ++x) {
            if (x == 127 || x == 128) continue;
            int tile = 32 + (y / 8) * 32 + x / 8;
            u8 *p = tiles + 32 * tile + (y % 8) * 4 + (x % 8) / 2;
            int shift = 4 * (x & 1), color = 2, v = y - 8;
            if (badge_pixel(skin, x, v)) color = 1;
            else if (badge_pixel(skin, x-1, v) || badge_pixel(skin, x+1, v) ||
                     badge_pixel(skin, x, v-1) || badge_pixel(skin, x, v+1)) color = 6;
            *p = (u8)((*p & ~(15 << shift)) | (color << shift));
        }
    }
}

/* Overlay 111 has two versions of the rotating portrait model. It also
 * reloads palettes from three external banks as the badges are polished. */
static void regional_faces(const char *key, u8 *img, u32 total)
{
    u8 *textures[2], *palettes[3];
    u8 *faces = malloc(BW_LEADER_BYTES);
    if (!faces || !bw_region_load_faces(key, faces)) goto done;

    /* Validate both models and every palette before modifying the archive. */
    const u8 *part;
    u32 len;
    for (int i = 0; i < 2; ++i) {
        if (bw_narc_member(img, total, 49 + i, &part, &len)) goto done;
        textures[i] = (u8 *)bw_region_model_faces(part, len);
        if (!textures[i]) goto done;
    }
    for (int i = 0; i < 3; ++i) {
        if (bw_narc_member(img, total, 21 + i, &part, &len) ||
            len < 40 + 9*32 || memcmp(part, "RLCN", 4)) goto done;
        palettes[i] = (u8 *)part + 40;
    }
    for (int i = 0; i < 2; ++i) memcpy(textures[i], faces, BW_LEADER_BYTES);
    for (int i = 0; i < 3; ++i) {
        u8 *dst = palettes[i];
        for (int j = 0; j < 9*16; ++j) {
            /* The last leader occupies either palette 7 or 8. */
            unsigned rgb = bw_rd16(faces + BW_LEADER_IMAGES + (j < 128 ? j : j-16)*2);
            unsigned gray = ((rgb & 31) + 2*((rgb >> 5) & 31) + (rgb >> 10))/4;
            if (i == 2) rgb = gray * 0x421;
            else if (i == 1) rgb = ((rgb & 0x7bde) + ((gray * 0x421) & 0x7bde)) >> 1;
            dst[2*j] = (u8)rgb;
            dst[2*j+1] = (u8)(rgb >> 8);
        }
    }
done:
    free(faces);
}

/* A Trainer Card can be opened in different regions in a single session.
 * Keep patched copies transient so the native archive never inherits a skin. */
extern const char *bw_region_badge_key(void) __attribute__((weak));
extern int eidos_ui_active(void) __attribute__((weak));
extern u8 *bw_badge_cutin_archive(const char *rel, u32 *size) __attribute__((weak));
int bw_region_archive_acquire(const char *rel, const u8 **data, u32 *size, u32 *handle)
{
    u8 *cutin = bw_badge_cutin_archive ? bw_badge_cutin_archive(rel, size) : NULL;
    if (!cutin) cutin = bw_logo_cutin_archive(rel, size);
    if (cutin) {
        *handle = bw_vfs_adopt(rel, cutin, *size, 1);
        *data = cutin;
        if (*handle) return 1;
        free(cutin);
        *data = NULL;
        *size = 0;
    }
    if (strcmp(rel, "a/0/4/0")) return 0;
    /* The one-screen card selects its own resources per page. */
    if (eidos_ui_active && eidos_ui_active()) return 0;
    const char *key = bw_region_badge_key ? bw_region_badge_key() : NULL;
    if (!key) return 0;
    u8 skin[BADGE_TILES + BADGE_PALETTES];
    if (!bw_region_load_asset(key, "badgecase", skin, sizeof skin)) return 0;
    u32 len, total;
    const u8 *member;
    u8 *img = bw_vfs_archive_copy(rel, &total);
    if (!img || bw_narc_member(img, total, 27, &member, &len) ||
        len < 48 + BADGE_TILES || memcmp(member, "RGCN", 4)) goto fallback;
    memcpy((u8 *)member + 48, skin, BADGE_TILES);
    if (bw_narc_member(img, total, 25, &member, &len) ||
        len < 48 + 352*32 || memcmp(member, "RGCN", 4)) goto fallback;
    /* Zero nibbles preserve the original frame and hinge. */
    u8 plate[352*32];
    if (bw_region_load_asset(key, "plate", plate, sizeof plate)) {
        u8 *tiles = (u8 *)member + 48;
        for (size_t i = 0; i < sizeof plate; ++i) {
            int mask = (plate[i] & 15 ? 15 : 0) | (plate[i] & 240 ? 240 : 0);
            tiles[i] = (tiles[i] & ~mask) | plate[i];
        }
    } else badge_plate((u8 *)member + 48, skin);
    /* The three polish levels share tile indices. Keep the UI palettes. */
    for (int level = 0; level < 3; ++level) {
        if (bw_narc_member(img, total, 2 + level, &member, &len) ||
            len < 40 + BADGE_PALETTES || memcmp(member, "RLCN", 4)) goto fallback;
        u8 *dst = (u8 *)member + 40;
        for (int i = 0; i < BADGE_PALETTES; i += 2) {
            unsigned rgb = bw_rd16(skin + BADGE_TILES + i), out = 0;
            for (int shift = 0; shift < 15; shift += 5)
                out |= (((rgb >> shift) & 31) * (5-level) / 5) << shift;
            dst[i] = (u8)out;
            dst[i+1] = (u8)(out >> 8);
        }
    }
    regional_faces(key, img, total);
    *handle = bw_vfs_adopt(rel, img, total, 1);
    if (!*handle) goto fallback;
    *data = img;
    *size = total;
    return 1;

fallback:
    free(img);
    return 0;
}
