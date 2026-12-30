/* Scenery behind the field, in the same camera as the loaded blocks. No new
 * grid cells, collisions or map files. Each picture comes from a texture
 * bank already installed by the campaign. */
#include "port.h"
#include "mod_loader.h"

enum MarginKind { FOREST, OCEAN, ROCK, SNOW, SUMMIT, BAY };
enum MarginImage { GRASS, SHADE, BRANCH, CROWN, FIR, WATER, STONE, WALL, ICE, FROST, BOUGH, TIP, PINE, CLOUD, SKY, N_IMAGES };
static struct {
    unsigned bank;
    const char *name;
    G3dTexture image;
} margins[N_IMAGES] = {
    {282,"grass01ax"}, {282,"ki02c"}, {282,"ki02bx"}, {282,"ki02dx"}, {282,"ki02ax"},
    {282,"sea_mizu1"}, {282,"km058_075"}, {282,"km058_076"}, {288,"grass01gs"}, {288,"ki02c"},
    {288,"ki03bx"}, {288,"ki03dx"}, {288,"ki03ax"}, {288,"sea_un"}, {73,"km_sky"}
};

/* One read per bank. Snapshot textures are borrowed for the process lifetime. */
static void margin_bank(unsigned bank)
{
    static unsigned attempted[3];
    unsigned slot = bank == 73 ? 0 : bank == 282 ? 1 : 2;
    if (attempted[slot]) return;
    attempted[slot] = 1;
    BwArcFile arc;
    if (bw_arc_open(&arc, bank == 73 ? "a/1/7/6" : "a/0/1/4") != 0) return;
    long n = bank < arc.count ? bw_arc_member_size(&arc, bank) : -1;
    u8 *data = n > 0 ? malloc((size_t)n) : NULL;
    if (data && bw_arc_read_member(&arc, bank, data, (u32)n) == n) {
        G3dTex0 sheet;
        u32 size;
        const u8 *block = g3d_container_block(data, (u32)n, "TEX0", &size);
        if (block && !g3d_tex0_parse(&sheet, block, size)) {
            for (u32 j = 0; j < sheet.tex_dict.count; ++j) {
                char name[17];
                g3d_dict_name(&sheet.tex_dict, j, name);
                for (int i = 0; i < N_IMAGES; ++i) {
                    if (margins[i].bank == bank && !strcmp(name, margins[i].name) && !margins[i].image.rgba)
                        g3d_tex0_decode(&sheet, j, &margins[i].image);
                }
            }
        }
    }
    free(data);
    bw_arc_close(&arc);
}

static int margin_kind(unsigned zone)
{
    switch (zone) {
    case 428: case 458: case 468: case 469: case 471: case 495: case 496:
    case 509: case 514: case 518: case 521: case 530: case 533: case 536:
    case 575: case 620: case 680: case 681: case 682: case 683: case 748:
    case 429: case 434: case 440: case 442: case 443: case 473: case 515:
    case 545: case 887: case 888: case 968: case 969: case 972: case 983:
        return FOREST;
    case 539: case 524: case 527: case 542: case 650: case 725: case 726: case 740:
    case 741: case 747: case 810: case 811: case 812: case 813: case 814:
    case 815: case 816: case 817: case 818:
        return OCEAN;
    case 451: case 452: case 454: case 750: case 754: case 870: case 874:
        return ROCK;
    case 971: return SNOW;
    case 977: return SUMMIT;
    case 675: return BAY;
    default: return -1;
    }
}

/* Continue an edge along its own plane, including perspective and the
 * animated texture offset. Only the renderer's copy of the vertices changes. */
static void extend_edge(G3dVertex *a, const G3dVertex *b, int spans)
{
    a->x += spans * (a->x - b->x);
    a->y += spans * (a->y - b->y);
    a->z += spans * (a->z - b->z);
    a->w += spans * (a->w - b->w);
    a->s += spans * (a->s - b->s);
    a->t += spans * (a->t - b->t);
}

static void extend_panorama(const G3dSnapshot *s, int kind)
{
    s32 nearest = INT32_MAX;
    for (u32 i = 0; i < s->n_polys; ++i) {
        const G3dPoly *p = &s->polys[i];
        if (p->count != 4 || s->poly_tex[i] < 0) continue;
        const G3dSnapTex *tex = &s->tex[s->poly_tex[i]];
        const u32 *idx = s->idx + p->first;
        G3dVertex *a = &s->verts[idx[0]], *b = &s->verts[idx[1]];
        G3dVertex *c = &s->verts[idx[2]], *d = &s->verts[idx[3]];
        if (kind == BAY) {
            /* The last sky panel stops three tiles into a mirrored 40-tile
             * span. Finish that span at the same texel density. */
            if (tex->w == 128 && tex->h == 128 && abs(b->s-a->s) == 154 &&
                c->t-b->t == 98*16 && a->x > b->x) {
                extend_edge(a, b, 11);
                extend_edge(d, c, 11);
            }
        } else if (tex->w == 64 && tex->h == 64 && a->t-b->t == 63*16 &&
                   a->s-d->s == 64*16 && a->w < b->w && a->w < nearest) {
            nearest = a->w;
        }
    }
    if (nearest == INT32_MAX) return;

    /* Prop 321 tiles the cloud bank across the summit. Keep its horizontal
     * parallax and tint. Adjacent quads share vertical edges in a strip.
     * Each edge must be transformed once, including the end of each strip. */
    for (u32 i = 0; i < s->n_polys; ++i) {
        const G3dPoly *p = &s->polys[i];
        if (p->count != 4 || s->poly_tex[i] < 0) continue;
        const G3dSnapTex *tex = &s->tex[s->poly_tex[i]];
        if (tex->w != 64 || tex->h != 64) continue;
        const u32 *idx = s->idx + p->first;
        for (int j = 0; j < 2; ++j) {
            G3dVertex *low = &s->verts[idx[j ? 3 : 0]];
            G3dVertex *high = &s->verts[idx[j ? 2 : 1]];
            if (low->w != nearest || high->w <= nearest || low->t-high->t != 63*16) continue;
            low->y = -nearest;
            high->y = nearest;
            /* Rows 0..7 of the texture fade to transparent. */
            low->t = 63 * 16;
            high->t = 9 * 16;
            low->s /= 2;
            high->s /= 2;
            high->z = low->z;
            high->w = nearest;
        }
    }
}

/* Keep the field's texel density and anchor every repeat to world coordinates.
 * The far-depth layers only show through uncovered pixels. The camera can
 * cross the edge of a block without taking the scenery along. */
static void margin_quad(const Cam *c, int id, const float xyz[4][3], float u, float v,
                        float width, float height, const u8 rgb[3], int distant)
{
    const G3dTexture *tex = &margins[id].image;
    s32 clip[4][4], st[4][2];
    if (!tex->rgba) return;
    for (int i = 0; i < 4; ++i) {
        float q[4];
        project(c, xyz[i], c->kx, c->ky, c->sx, q);
        for (int j = 0; j < 4; ++j) clip[i][j] = (s32)(q[j] * 4096.f);
        clip[i][2] = clip[i][3] - (distant ? 4 : 512);
        st[i][0] = (s32)((u + ((i == 1 || i == 2) ? width : 0)) * 16);
        st[i][1] = (s32)((v + (i >= 2 ? height : 0)) * 16);
    }
    g3d_hw_snapshot_add_quad_tiled(clip, st, tex->rgba, tex->width, tex->height,
                                   G3D_MARGIN_TEXTURE + id, 0, rgb);
}

static void field_margin(const Cam *c, int kind)
{
    const float x = 32.f * floorf(c->target[0] / 32.f);
    const float z = 32.f * floorf(c->target[2] / 32.f);
    const float left = x - 512, right = x + 512, top = z - 384, bottom = z + 384;
    const float ground = kind == OCEAN ? -6 : kind == ROCK ? 30 : 0;
    const u16 light = g3d_hw_light_color(0);
    u8 rgb[3];
    for (int i = 0; i < 3; ++i)
        rgb[i] = (u8)(110 + ((light >> (i * 5)) & 31) * 4);
    int base = kind == OCEAN ? WATER : kind == ROCK ? STONE : kind == SNOW ? ICE :
               kind == SUMMIT ? CLOUD : kind == BAY ? SKY : GRASS;
    if (!margins[base].image.rgba) margin_bank(margins[base].bank);
    if (kind == BAY || kind == SUMMIT) {
        const float y = c->target[1], far = z - 512;
        const float wall[4][3] = {{x-2048,y+1024,far},{x+2048,y+1024,far},
                                   {x+2048,y-2048,far},{x-2048,y-2048,far}};
        if (kind == SUMMIT) {
            for (int i = 0; i < 3; ++i) rgb[i] = (u8)(rgb[i] + (255-rgb[i])*0.55f);
            margin_quad(c, CLOUD, wall, 0, 0, 384, 288, rgb, 1);
        } else {
            /* Continue the deck panorama at 3.2 texels per tile. */
            const float horizon = (16.5f - 125) * 16;
            const float high = 34.225f * 16, low = 3.6f * 16;
            const u8 white[] = {255,255,255};
            for (int i = -5; i <= 5; ++i) {
                float a = (3.5f + 40*i) * 16, b = a + 640;
                const float sky[4][3] = {{a,high,horizon},{b,high,horizon},
                                         {b,low,horizon},{a,low,horizon}};
                margin_quad(c, SKY, sky, i%2 ? 128 : 0, 2, i%2 ? -128 : 128, 98, white, 1);
            }
            margin_quad(c, SKY, wall, 0, 2, 1024, 192, rgb, 1);
        }
        return;
    }
    const float floor[4][3] = {{left,ground,top},{right,ground,top},
                               {right,ground,bottom},{left,ground,bottom}};
    margin_quad(c, base, floor, left, top, right-left, bottom-top, rgb, 0);
    if (kind == ROCK) {
        /* Stagger the ledges. Each rise uses the same dimensions and UVs as
         * Kenon upper cliffs, including both returns, in world coordinates. */
        for (int j = -2; j <= 2; ++j) {
            float a = floorf(z / 128) * 128 + j * 128;
            for (int i = -2; i <= 2; ++i) {
                float l = floorf(x / 160) * 160 + i * 160 + (fmodf(a, 256) ? 64 : 0);
                float r = l + 112, b = a + (fmodf(l, 320) ? 80 : 96);
                if (l > x+256 || r < x-256 || a > z+160 || b < z-160) continue;
                float y = ground + 30;
                const float roof[4][3] = {{l,y,a},{r,y,a},{r,y,b-8},{l,y,b-8}};
                const float lip[4][3] = {{l,y,b-8},{r,y,b-8},{r-8,y,b},{l+8,y,b}};
                margin_quad(c, STONE, roof, 0, 0, r-l, b-a-8, rgb, 0);
                margin_quad(c, STONE, lip, 0, b-a-8, r-l, 8, rgb, 0);
                const float *rim[] = {roof[0],roof[1],lip[1],lip[2],lip[3],lip[0],roof[0]};
                for (int k = 0; k < 6; ++k) {
                    const float *u = rim[k], *v = rim[k+1];
                    const float side[4][3] = {{u[0],y,u[2]},{v[0],y,v[2]},
                                              {v[0],ground,v[2]},{u[0],ground,u[2]}};
                    margin_quad(c, WALL, side, 0, 0, hypotf(u[0]-v[0], u[2]-v[2]), 64, rgb, 0);
                }
            }
        }
    }
    if (kind != FOREST && kind != SNOW) return;
    /* Mesh::tree in Kenon. Batch contiguous two-tile firs by material.
     * Each tree gets both crossed trunks, two crowns and its ground shadow. */
    const int shade = kind == SNOW ? FROST : SHADE;
    const int fir = kind == SNOW ? PINE : FIR;
    const float heights[] = {1, 22, 46.5f};
    for (int i = 0; i < 3; ++i) {
        float y = heights[i];
        const float leaves[4][3] = {{left,y,top},{right,y,top},{right,y,bottom},{left,y,bottom}};
        margin_quad(c, shade+i, leaves, 0, 0, right-left, bottom-top, rgb, 0);
    }
    for (int row = -6; row <= 6; ++row) {
        float mid = z + row * 32.f + 16;
        const float card[4][3] = {{left,56,mid},{right,56,mid},{right,0,mid},{left,0,mid}};
        margin_quad(c, fir, card, 0, 0, right-left, 64, rgb, 0);
    }
    for (int col = -10; col <= 10; ++col) {
        float mid = x + col * 32.f + 16;
        const float card[4][3] = {{mid,56,top},{mid,56,bottom},{mid,0,bottom},{mid,0,top}};
        margin_quad(c, fir, card, 0, 0, bottom-top, 64, rgb, 0);
    }
}
