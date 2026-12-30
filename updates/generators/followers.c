#include "input.h"

typedef struct {
    u8 field, battle;
    int16_t delta;
} Correction;

typedef struct {
    uint16_t member;
    int8_t west, east;
    u8 reverse;
    Correction shiny[14]; // Zero battle slot terminates the list.
} Follower;

static const Follower followers[494] = {
#include "followers.inc"
};

static u32 word(const u8 *p) {
    u32 value;
    memcpy(&value, p, 4);
    return value;
}

static const u8 *member(const u8 *arc, u32 size, u32 id, u32 *len) {
    if (size < 36 + 8*id || memcmp(arc, "NARC", 4)) return NULL;
    u32 fat = word(arc+20);
    if (fat < 20 + 8*id || fat > size-32) return NULL;
    u32 names = word(arc+16+fat+4);
    if (names > size-24-fat) return NULL;
    u32 bank = 24 + fat + names;
    u32 start = word(arc+28+8*id), end = word(arc+32+8*id);
    if (start > end || end > size-bank) return NULL;
    *len = end-start;
    return arc+bank+start;
}

// Copy one 4bpp pose, preserving the original field alignment and step order.
static void pose(u8 *dst, const u8 *src, int side, int dx, int mirror) {
    if (!dx && !mirror) {
        memcpy(dst, src, side*side/2);
        return;
    }
    memset(dst, 0, side*side/2);
    for (int y=0; y<side; y++) {
        for (int x=0; x<side; x++) {
            int from = mirror ? side-1-x+dx : x-dx;
            if (from < 0 || from >= side) continue;
            u8 pixel = (src[from/2] >> (4*(from&1))) & 15;
            dst[x/2] |= pixel << (4*(x&1));
        }
        dst += side/2;
        src += side/2;
    }
}

// Black a/0/4/9 supplies the poses and normal colours. Black a/0/0/4
// supplies shiny battle colours, adjusted for the field palette slots.
int generate(const u8 *p, u32 size, u8 *out, u32 cap) {
    if (size != 4+3645668+4+7889304) return 0;
    const u8 *end = p+size;
    u32 nf, nb, pos = 494*4;
    const u8 *field = take(&p, end, &nf);
    if (!field || nf != 3645668 || cap < pos) return 0;
    const u8 *battle = take(&p, end, &nb);
    if (!battle || nb != 7889304) return 0;
    for (u32 i=1; i<=493; i++) {
        const Follower *rule = &followers[i];
        u32 len, plen;
        const u8 *b = member(field, nf, rule->member, &len);
        const u8 *pal = member(battle, nb, 20*i+19, &plen);
        if (!b || len < 384 || memcmp(b,"BTX0",4) || !pal ||
            plen != 72 || memcmp(pal,"RLCN",4)) return 0;
        u32 count = b[81], start = count == 6 ? 328 : 384;
        if ((count != 6 && count != 8) || word(b+40) != start-20 ||
            word(b+76) != len-84 || len < start+64) return 0;
        u32 stride = (len-start-64)/count;
        if ((stride != 512 && stride != 2048) || start+count*stride+64 != len ||
            8*stride+64 > cap-pos) return 0;
        memcpy(out+(i-1)*4, &pos, 4);
        memcpy(out+pos, b+start, 4*stride);
        int side = stride == 512 ? 32 : 64;
        for (u32 step=0; step<2; step++) {
            u8 *west = out+pos+(4+step)*stride;
            u8 *east = west+2*stride;
            pose(west, b+start+(4+step)*stride, side, rule->west, 0);
            if (count == 6) {
                pose(east, west, side, 0, 1);
            } else {
                pose(east, b+start+(6+(step^rule->reverse))*stride, side, rule->east, 0);
                // Tyrogue's west foot differs. Mirror the matching east pose.
                if (i == 236) pose(west, east, side, 0, 1);
            }
        }
        pos += 8*stride;
        u8 *normal = out+pos, *shiny = normal+32;
        memcpy(normal, b+len-64, 32);
        // Keep Fearow's legacy transparent slot for byte-identical packs.
        if (i == 22) {
            uint16_t transparent;
            memcpy(&transparent, normal, 2);
            transparent -= 7170;
            memcpy(normal, &transparent, 2);
        }
        memcpy(shiny, normal, 32);
        for (const Correction *c=rule->shiny; c->battle; c++) {
            uint16_t colour;
            memcpy(&colour, pal+40+2*c->battle, 2);
            colour += c->delta;
            memcpy(shiny+2*c->field, &colour, 2);
        }
        pos += 64;
    }
    memcpy(out+493*4, &pos, 4);
    return (int)pos;
}
