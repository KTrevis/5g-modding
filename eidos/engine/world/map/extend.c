/*
 * engine/world/map/extend.c -- a small room made larger for a battle.
 *
 * A cabin of six tiles has no place for the battle's cameras and trainers.
 * The field keeps its room; the battle's copy of it opens along a line and
 * the two halves move apart, until the room has ROOM_MIN tiles each way.
 * What stands on the far side (the furniture by the other wall) goes with
 * it, whole.  The gap is filled with the tile next to the line and its mirror
 * image, in turn: every edge then meets its own reflection, so no picture
 * shows a seam.  The line is the one nearest the middle whose tile has only
 * floor and plain wall (find_line).  docs/battle-backdrop.md: "Small rooms".
 */

#include "map.h"

/* The least room a battle fits in, tiles: narrower, the bed or the wall fills the view; less deep, the camera of
 * the player's throw stands outside. */
#define ROOM_MIN 8

static int g_next;

void bmap_set_extend(int on)
{
    g_next = on;
}

/* A polygon of the cut, on either list: the drawn triangles' vertices or the ground's (position alone). */
typedef struct { BmapVertex v[8]; int n; } Poly;

static BmapVertex between(const BmapVertex *a, const BmapVertex *b, float t)
{
    BmapVertex o = *a;

    o.x = a->x + (b->x - a->x) * t;
    o.y = a->y + (b->y - a->y) * t;
    o.z = a->z + (b->z - a->z) * t;
    o.u = a->u + (b->u - a->u) * t;
    o.v = a->v + (b->v - a->v) * t;
    o.r = (u8)((float)a->r + ((float)b->r - (float)a->r) * t + 0.5f);
    o.g = (u8)((float)a->g + ((float)b->g - (float)a->g) * t + 0.5f);
    o.b = (u8)((float)a->b + ((float)b->b - (float)a->b) * t + 0.5f);
    o.a = (u8)((float)a->a + ((float)b->a - (float)a->a) * t + 0.5f);
    return o;
}

static float *along(BmapVertex *v, int axis)
{
    return axis == 0 ? &v->x : &v->z;
}

/* The part of p on one side of the line: side 1 at or over it, -1 at or under it. */
static void cut(Poly *p, int axis, float line, float side)
{
    Poly o;
    int i;

    o.n = 0;
    for (i = 0; i < p->n; i++) {
        BmapVertex *a = &p->v[i], *b = &p->v[(i + 1) % p->n];
        const float da = (*along(a, axis) - line) * side, db = (*along(b, axis) - line) * side;

        if (da >= 0.0f) {
            o.v[o.n++] = *a;
        }
        if ((da > 0.0f && db < 0.0f) || (da < 0.0f && db > 0.0f)) {
            o.v[o.n++] = between(a, b, da / (da - db));
        }
    }
    *p = o;
}

/* Part `k` of a triangle: 0 the near half, 1 to tiles the filling, tiles + 1 the far half.  Returns its corners. */
static int part(Poly *p, const BmapVertex tri[3], int axis, float line, int tiles, int k)
{
    int i;

    memcpy(p->v, tri, 3u * sizeof *tri);
    p->n = 3;
    if (k == 0) {
        cut(p, axis, line, -1.0f);
    } else {
        cut(p, axis, line, 1.0f);
        if (k <= tiles) {
            cut(p, axis, line + TILE, -1.0f);
        }
    }
    for (i = 0; i < p->n && k > 0; i++) {
        float *x = along(&p->v[i], axis);

        if (k > tiles) {
            *x += (float)tiles * TILE;
        } else if (k & 1) {
            *x += (float)(k - 1) * TILE;
        } else {
            *x = 2.0f * line + (float)k * TILE - *x;
        }
    }
    if (k > 0 && k <= tiles && !(k & 1)) {      /* the mirror image: its front stays the front */
        for (i = 0; i < p->n / 2; i++) {
            const BmapVertex t = p->v[i];

            p->v[i] = p->v[p->n - 1 - i];
            p->v[p->n - 1 - i] = t;
        }
    }
    return p->n;
}

/* A sliver the cut leaves when a corner lies on the line. */
static int flat(const BmapVertex *a, const BmapVertex *b, const BmapVertex *c)
{
    const float ux = b->x - a->x, uy = b->y - a->y, uz = b->z - a->z, vx = c->x - a->x, vy = c->y - a->y, vz = c->z - a->z;
    const float nx = uy * vz - uz * vy, ny = uz * vx - ux * vz, nz = ux * vy - uy * vx;

    return nx * nx + ny * ny + nz * nz < 1e-6f;
}

typedef struct { BmapVertex *v; TriTag *tag; size_t nv, vcap, ntag, tcap; } Out;

static int put(Out *o, const BmapVertex *a, const BmapVertex *b, const BmapVertex *c, const TriTag *tag)
{
    BmapVertex *v = (BmapVertex *)grow(o->v, &o->vcap, o->nv + 3u, sizeof *v);
    TriTag *t;

    if (v == NULL) {
        return -1;
    }
    o->v = v;
    t = (TriTag *)grow(o->tag, &o->tcap, o->ntag + 1u, sizeof *t);
    if (t == NULL) {
        return -1;
    }
    o->tag = t;
    v[o->nv++] = *a;
    v[o->nv++] = *b;
    v[o->nv++] = *c;
    t[o->ntag++] = *tag;
    return 0;
}

/* Which placed objects stand on the far side of the line: by the middle of each. */
static u8 *far_objects(Ctx *c, int axis, float line, unsigned *n)
{
    unsigned top = 0, i;
    float (*box)[2];
    u8 *far;
    size_t k;

    for (k = 0; k < c->nv; k++) {
        top = c->v[k].obj > top ? c->v[k].obj : top;
    }
    *n = top + 1u;
    far = (u8 *)calloc(*n, 1u);
    box = (float (*)[2])malloc(*n * sizeof *box);
    if (far == NULL || box == NULL) {
        free(far);
        free(box);
        return NULL;
    }
    for (i = 0; i < *n; i++) {
        box[i][0] = 1e30f;
        box[i][1] = -1e30f;
    }
    for (k = 0; k < c->nv; k++) {
        const float x = *along(&c->v[k], axis);
        float *b = box[c->v[k].obj];

        b[0] = fminf(b[0], x);
        b[1] = fmaxf(b[1], x);
    }
    for (i = 1u; i < *n; i++) {
        far[i] = box[i][1] >= box[i][0] && (box[i][0] + box[i][1]) * 0.5f >= line;
    }
    free(box);
    return far;
}

static int extend_mesh(Ctx *c, int axis, float line, int tiles)
{
    const float add = (float)tiles * TILE;
    unsigned nobj;
    u8 *far = far_objects(c, axis, line, &nobj);
    Out o;
    size_t i;
    int k, q;

    if (far == NULL) {
        return -1;
    }
    memset(&o, 0, sizeof o);
    for (i = 0; i < c->ntag; i++) {
        BmapVertex *v = &c->v[i * 3u];
        TriTag tag = c->tag[i];

        if (v[0].obj != 0u || tag.bb != 0) {
            const int move = v[0].obj != 0u ? far[v[0].obj] : tag.pivot[axis] >= line;

            if (move) {
                for (q = 0; q < 3; q++) {
                    *along(&v[q], axis) += add;
                }
                tag.pivot[axis] += add;
            }
            if (put(&o, &v[0], &v[1], &v[2], &tag) != 0) {
                goto fail;
            }
            continue;
        }
        for (k = 0; k <= tiles + 1; k++) {
            Poly p;

            (void)part(&p, v, axis, line, tiles, k);
            for (q = 1; q + 1 < p.n; q++) {
                if (!flat(&p.v[0], &p.v[q], &p.v[q + 1]) && put(&o, &p.v[0], &p.v[q], &p.v[q + 1], &tag) != 0) {
                    goto fail;
                }
            }
        }
    }
    free(far);
    free(c->v);
    free(c->tag);
    c->v = o.v;
    c->nv = o.nv;
    c->vcap = o.vcap;
    c->tag = o.tag;
    c->ntag = o.ntag;
    c->tcap = o.tcap;
    return 0;
fail:
    free(far);
    free(o.v);
    free(o.tag);
    return -1;
}

/* The ground's own triangles, the same way (a placed model's by its middle: they carry no object). */
static int extend_ground(Ctx *c, int axis, float line, int tiles)
{
    const size_t n = c->ngt;
    size_t i;
    int k, q, e;

    for (i = 0; i < n; i++) {
        const GTri g = c->gt[i];
        BmapVertex v[3];
        int first = 1;

        if (g.placed) {
            if ((g.p[0][axis] + g.p[1][axis] + g.p[2][axis]) / 3.0f >= line) {
                for (q = 0; q < 3; q++) {
                    c->gt[i].p[q][axis] += (float)tiles * TILE;
                }
            }
            continue;
        }
        memset(v, 0, sizeof v);
        for (q = 0; q < 3; q++) {
            v[q].x = g.p[q][0];
            v[q].y = g.p[q][1];
            v[q].z = g.p[q][2];
        }
        for (k = 0; k <= tiles + 1; k++) {
            Poly p;

            (void)part(&p, v, axis, line, tiles, k);
            for (q = 1; q + 1 < p.n; q++) {
                const BmapVertex *w[3] = { &p.v[0], &p.v[q], &p.v[q + 1] };
                GTri t = g;

                if (flat(w[0], w[1], w[2])) {
                    continue;
                }
                for (e = 0; e < 3; e++) {
                    t.p[e][0] = w[e]->x;
                    t.p[e][1] = w[e]->y;
                    t.p[e][2] = w[e]->z;
                }
                if (first) {
                    c->gt[i] = t;       /* (the triangle's own place in the list) */
                    first = 0;
                } else {
                    GTri *m = (GTri *)grow(c->gt, &c->gcap, c->ngt + 1u, sizeof *m);

                    if (m == NULL) {
                        return -1;
                    }
                    c->gt = m;
                    c->gt[c->ngt++] = t;
                }
            }
        }
    }
    return 0;
}

/* The walk tiles: the line's own tile repeated.  (A room lies in one chunk; what leaves it is outside the room.) */
static void extend_walk(Ctx *c, int axis, float line, int tiles)
{
    const int at = (int)floorf(line / TILE);
    size_t w;
    int i, k, pl;

    for (w = 0; w < c->nwalk; w++) {
        WalkChunk *g = &c->walk[w];
        const int first = (axis == 0 ? g->cx : g->cz) * 32;

        for (i = 31; i >= 0; i--) {
            const int t = first + i, from = (t < at ? t : t < at + tiles ? at : t - tiles) - first;

            for (k = 0; k < 32 && from >= 0 && from != i; k++) {
                const int to = axis == 0 ? k * 32 + i : i * 32 + k, of = axis == 0 ? k * 32 + from : from * 32 + k;

                g->cls[to] = g->cls[of];
                for (pl = 0; pl < 2; pl++) {
                    g->y[pl][to] = g->y[pl][of];
                    g->enc[pl][to] = g->enc[pl][of];
                }
            }
        }
    }
}

/* The room's first and last tile that can be walked on, along an axis. */
static int room_span(const Ctx *c, int axis, int span[2])
{
    size_t w;
    int i;

    span[0] = 1 << 30;
    span[1] = -(1 << 30);
    for (w = 0; w < c->nwalk; w++) {
        const WalkChunk *g = &c->walk[w];

        for (i = 0; i < 32 * 32; i++) {
            const int t = axis == 0 ? g->cx * 32 + i % 32 : g->cz * 32 + i / 32;

            if ((g->cls[i] & 3u) == BMAP_TILE_OPEN) {
                span[0] = t < span[0] ? t : span[0];
                span[1] = t > span[1] ? t : span[1];
            }
        }
    }
    return span[1] >= span[0];
}

#define NEAR_EDGE 0.05f

/* A triangle's reach along an axis (0 x, 1 y, 2 z). */
static void reach_of(const BmapVertex v[3], int axis, float r[2])
{
    int q;

    r[0] = 1e30f;
    r[1] = -1e30f;
    for (q = 0; q < 3; q++) {
        const float x = axis == 0 ? v[q].x : axis == 1 ? v[q].y : v[q].z;

        r[0] = fminf(r[0], x);
        r[1] = fmaxf(r[1], x);
    }
}

/* The map's own mesh cut across at `at`: for its pictures together, how much of the cut each covers and where (a
 * picture weighs by its number, so that one is not taken for another).  It does not depend on how a floor is divided
 * into triangles, and a floor of one row need not be divided as the next one's is. */
typedef struct { double len, side, up; } Cross;

static Cross mesh_at(const Ctx *c, int axis, float at)
{
    Cross x = { 0.0, 0.0, 0.0 };
    size_t i;
    int q;

    for (i = 0; i < c->ntag; i++) {
        const BmapVertex *v = &c->v[i * 3u];
        double o[3], y[3], w, len;
        int n = 0;

        if (v[0].obj != 0u || c->tag[i].bb != 0) {
            continue;
        }
        for (q = 0; q < 3; q++) {
            BmapVertex a = v[q], b = v[(q + 1) % 3];
            const float da = *along(&a, axis) - at, db = *along(&b, axis) - at;

            if ((da < 0.0f) != (db < 0.0f)) {
                const BmapVertex m = between(&a, &b, da / (da - db));

                o[n] = axis == 0 ? m.z : m.x;
                y[n++] = m.y;
            }
        }
        if (n < 2) {
            continue;
        }
        len = hypot(o[1] - o[0], y[1] - y[0]);
        w = len * (1.0 + (double)(((u32)(c->tag[i].tex + 2) * 2654435761u) >> 16) / 65536.0);
        x.len += w;
        x.side += w * (o[0] + o[1]) / 2.0 / (double)TILE;
        x.up += w * (y[0] + y[1]) / 2.0 / (double)TILE;
    }
    return x;
}

static int same_mesh(const Ctx *c, int axis, float at)
{
    const Cross a = mesh_at(c, axis, at - NEAR_EDGE), b = mesh_at(c, axis, at + NEAR_EDGE);

    return fabs(a.len - b.len) < 0.5 && fabs(a.side - b.side) < 0.5 && fabs(a.up - b.up) < 0.5;
}

/* A flat thing on a wall (a door, a poster) is in the tile from `line` on: it fills its place in the wall, and the
 * tile is not a plain one.  (Furniture is not flat: it stands before the wall and only moves.) */
static int on_wall(const Ctx *c, int axis, float line)
{
    size_t i = 0;

    while (i < c->ntag) {
        const unsigned obj = c->v[i * 3u].obj;
        float a[2] = { 1e30f, -1e30f }, d[2] = { 1e30f, -1e30f };

        /* (an object's triangles follow one another) */
        for (; i < c->ntag && c->v[i * 3u].obj == obj; i++) {
            float r[2];

            reach_of(&c->v[i * 3u], axis, r);
            a[0] = fminf(a[0], r[0]);
            a[1] = fmaxf(a[1], r[1]);
            reach_of(&c->v[i * 3u], 2 - axis, r);
            d[0] = fminf(d[0], r[0]);
            d[1] = fmaxf(d[1], r[1]);
        }
        if (obj != 0u && d[1] - d[0] < TILE * 0.5f && a[1] > line + NEAR_EDGE && a[0] < line + TILE - NEAR_EDGE) {
            return 1;
        }
    }
    return 0;
}

/* The tile from `line` on is the same all along, and so are its two edges: no door, rug's end or book in it. */
static int plain_tile(const Ctx *c, int axis, float line)
{
    size_t i;
    int q;

    if (on_wall(c, axis, line)) {
        return 0;
    }
    for (i = 0; i < c->ntag; i++) {
        const BmapVertex *v = &c->v[i * 3u];
        float r[2];

        if (v[0].obj != 0u || c->tag[i].bb != 0) {
            continue;
        }
        reach_of(v, axis, r);
        if (r[1] - r[0] < NEAR_EDGE) {
            if (r[1] > line - NEAR_EDGE && r[0] < line + TILE + NEAR_EDGE) {
                return 0;               /* a face across the room */
            }
            continue;
        }
        for (q = 0; q < 2; q++) {
            if (r[q] > line - NEAR_EDGE && r[q] < line + TILE + NEAR_EDGE
                && !same_mesh(c, axis, r[q])) {
                return 0;
            }
        }
    }
    return 1;
}

/* The line nearest the room's middle with a plain tile after it, by quarters of a tile; 0: there is none. */
static int find_line(const Ctx *c, int axis, const int span[2], float *line)
{
    const float lo = (float)span[0] * TILE, hi = (float)span[1] * TILE, mid = (lo + hi) * 0.5f;
    int k;

    for (k = 0; (float)k * 4.0f <= hi - mid; k++) {
        if (plain_tile(c, axis, mid + (float)k * 4.0f)) {
            *line = mid + (float)k * 4.0f;
            return 1;
        }
        if (k > 0 && plain_tile(c, axis, mid - (float)k * 4.0f)) {
            *line = mid - (float)k * 4.0f;
            return 1;
        }
    }
    return 0;
}

int bmap_extend(Ctx *c)
{
    const int on = g_next;
    int axis;

    g_next = 0;
    for (axis = 0; on && axis <= 2; axis += 2) {
        int span[2], tiles;
        float line = 0.0f;

        if (!room_span(c, axis, span)) {
            break;
        }
        tiles = (ROOM_MIN - (span[1] - span[0] + 1) + 1) & ~1;      /* (a tile and its mirror image) */
        if (tiles <= 0) {
            continue;
        }
        if (!find_line(c, axis, span, &line)) {
            tiles = 0;
        }
        if (getenv("BMAP_PLACE_LOG") != NULL) {
            fprintf(stderr, "bmap: small room: %c %d to %d: %d tiles more at %.2f\n", axis == 0 ? 'x' : 'z', span[0], span[1],
                    tiles, (double)(line / TILE));
        }
        if (tiles == 0) {
            continue;                   /* (no plain tile: the room stays as it is that way) */
        }
        if (extend_mesh(c, axis, line, tiles) != 0 || extend_ground(c, axis, line, tiles) != 0) {
            return -1;
        }
        extend_walk(c, axis, line, tiles);
    }
    return 0;
}
