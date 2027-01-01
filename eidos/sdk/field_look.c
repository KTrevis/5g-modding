/*
 * sdk/field_look.c -- the look of the field, game side (engine/g3d/look.h).
 *
 * A mod sets three things, each on its own (Mod.Game.SetLook): the numbers of
 * the look, which this file fades to; lights standing in the map; and rules
 * that name a texture by its texels and say it glows, casts light or is water.
 * The rules need no positions: a lamp is found where the frame draws its
 * texture, so every map, room and prop that uses it is lit.
 *
 * At each frame the field draws, the hook puts into the snapshot the camera,
 * the numbers, a normal and a kind for each polygon, and the lights nearest
 * the player.  A light found in a frame stays known for a while when its
 * polygon is not sent (the game leaves out what is far off the screen), so
 * walking away does not put it out before it leaves the view.
 *
 * EIDOS_LOOK=0 leaves the look out.  EIDOS_LOOK_DUMP=DIR writes each texture
 * the field draws once, as DIR/<key>.pam: the key is what a rule names.
 */
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "bmap.h"
#include "field_camera.h"
#include "field_look.h"
#include "hw3d.h"
#include "input.h"
#include "settings.h"

#define WEAK __attribute__((weak))

extern int eidos_ui_enabled(void) WEAK;
extern int eidos_settings_get(int id) WEAK;
extern void *ov021_FIELDMAP_GetMmdlSys(void *fieldMap) WEAK;
extern unsigned short ov021_FIELDMAP_GetZoneId(void *fieldMap) WEAK;
extern u32 ZONEDATA_IsSameMatrixGroup(u32 a, u32 b) WEAK;
extern void *ov010_FLDMMDL_SysSearchPlayer(void *sys) WEAK;
extern void ov010_FLDMMDL_GetPos(const void *mmdl, s32 out[3]) WEAK;

/* One texture's rule, as the mod packs it (little endian, 48 bytes). */
typedef struct {
    u32 key;                    /* texture_key */
    u32 kind;                   /* LOOK_WATER or 0 */
    float from[3], range;
    float emit[3], keep;
    float radius, halo;         /* radius 0: glows without lighting what is round it */
} TexRule;

#define MAX_STATIC 128u
#define MAX_RULES 1024u
#define MAX_FOUND 160u
#define CELL 24.0f              /* polygons of one texture this near are one lamp */
#define CELL_WIDE 40.0f         /* and of one that reaches five tiles or more: a wide glass front */
#define FOUND_KEEP 600u         /* 1/60 s a lamp stays known unseen */
#define SPRITE_MAX 96.0f
#define SIGN_PULL 2.0f          /* between the people's pull towards the camera and a mark's */

typedef struct {
    LookLight at;
    u32 key, seen;
    float weight, sum[3], normal[3];
    float level;                /* fades in and out, 0..1 */
    float dir[3];               /* the way its first polygon faces: a front and a side are two lamps */
} Found;

static struct {
    int on;                     /* the look a fade ends in: 0 none */
    u32 owner[3];
    u32 has[3];
    LookParams from, to;
    u32 start, frames;
    LookLight fixed[MAX_STATIC];
    u32 n_fixed;
    TexRule rules[MAX_RULES];
    u32 n_rules, rules_gen;
    Found found[MAX_FOUND];
    u32 n_found;
    int zone;
    LookPoly *polys;
    float (*spheres)[4];        /* what each polygon fits in */
    u32 cap_polys;
    unsigned steps;
    float eye[3], target[3];
    float light[3];             /* the zone's light colour, for its battles */
    u32 cam_at;
} L;

/* What a texture's texels say, kept by the snapshot's own name for them. */
typedef struct {
    u64 content;
    u32 key;
    s32 rule;
    u32 gen;
} Known;
static Known g_known[2048];

static float clamp01(float v) { return v < 0.0f ? 0.0f : v > 1.0f ? 1.0f : v; }

static void look_hook(G3dSnapshot *s);

int eidos_look_set(u32 slot, int part, const void *bytes, u32 n, u32 frames)
{
    u32 i;

    if (part < 0 || part > LOOK_PART_TEXTURES || (n != 0 && bytes == NULL)) {
        return 0;
    }
    if (n % 4u != 0) {
        return 0;
    }
    g3d_hw_set_look_hook(look_hook);
    if (!(part == LOOK_PART_TEXTURES)) {
        for (i = 0; i < n / 4u; i++) {
            float v;

            memcpy(&v, (const char *)bytes + i * 4u, 4);
            if (!isfinite(v)) {
                return 0;
            }
        }
    }
    if (part == LOOK_PART_PARAMS) {
        const u32 now = bw_input_frame_number();

        if (n != 0 && n != sizeof(LookParams)) {
            return 0;
        }
        if (n != 0) {
            LookParams at = L.to;

            if (L.on && L.frames != 0 && now - L.start < L.frames) {
                /* from where the last fade is */
                const float t = (float)(now - L.start) / (float)L.frames;
                float *a = (float *)&at;

                for (i = 0; i < LOOK_FLOATS; i++) {
                    a[i] = ((const float *)&L.from)[i] + (((const float *)&L.to)[i] - ((const float *)&L.from)[i]) * t;
                }
            }
            memcpy(&L.to, bytes, sizeof L.to);
            L.from = L.on ? at : L.to;
            L.start = now;
            L.frames = L.on ? frames : 0u;
        }
        L.on = n != 0;
    } else if (part == LOOK_PART_LIGHTS) {
        if (n % sizeof(LookLight) != 0 || n > sizeof L.fixed) {
            return 0;
        }
        if (n != 0) {
            memcpy(L.fixed, bytes, n);
        }
        L.n_fixed = n / (u32)sizeof(LookLight);
    } else {
        if (n % sizeof(TexRule) != 0 || n > sizeof L.rules) {
            return 0;
        }
        if (n != 0) {
            memcpy(L.rules, bytes, n);
        }
        L.n_rules = n / (u32)sizeof(TexRule);
        L.rules_gen++;
        L.n_found = 0;
    }
    L.owner[part] = slot;
    L.has[part] = n != 0;
    return 1;
}

void eidos_look_release(u32 slot)
{
    int i;

    for (i = 0; i <= LOOK_PART_TEXTURES; i++) {
        if (L.has[i] && L.owner[i] == slot) {
            (void)eidos_look_set(slot, i, NULL, 0, 0);
        }
    }
}

/* A texture's name: FNV-1a over its size and texels, the same on every machine. */
static u32 texture_key(const u8 *rgba, u32 w, u32 hgt)
{
    u32 h = 2166136261u, i, n = w * hgt * 4u;

    h = (h ^ w) * 16777619u;
    h = (h ^ hgt) * 16777619u;
    for (i = 0; i < n; i++) {
        h = (h ^ rgba[i]) * 16777619u;
    }
    return h;
}

static void dump(const u8 *rgba, u32 w, u32 h, u32 key, const float at[3])
{
    const char *dir = getenv("EIDOS_LOOK_DUMP");
    char name[512];
    FILE *f;

    if (dir == NULL || dir[0] == '\0') {
        return;
    }
    snprintf(name, sizeof name, "%s/%08X.pam", dir, (unsigned)key);
    f = fopen(name, "wb");
    if (f == NULL) {
        return;
    }
    fprintf(f, "P7\n# zone %d at %.0f %.0f %.0f\nWIDTH %u\nHEIGHT %u\nDEPTH 4\nMAXVAL 255\nTUPLTYPE RGB_ALPHA\nENDHDR\n",
            L.zone, (double)at[0], (double)at[1], (double)at[2], (unsigned)w, (unsigned)h);
    fwrite(rgba, 4, (size_t)w * h, f);
    fclose(f);
}

static s32 rule_named(u32 key)
{
    u32 i;

    for (i = 0; i < L.n_rules; i++) {
        if (L.rules[i].key == key) {
            return (s32)i;
        }
    }
    return -1;
}

/* The rule of a texture, or -1. */
static s32 rule_of(const G3dSnapTex *t, const float at[3])
{
    Known *k = &g_known[(u32)(t->content ^ (t->content >> 32)) * 2654435761u >> 21];

    if (t->content == 0 || t->rgba == NULL) {
        return -1;
    }
    if (k->content != t->content) {
        k->content = t->content;
        k->key = texture_key(t->rgba, t->w, t->h);
        k->gen = L.rules_gen - 1u;
        dump(t->rgba, t->w, t->h, k->key, at);
    }
    if (k->gen != L.rules_gen) {
        k->gen = L.rules_gen;
        k->rule = rule_named(k->key);
    }
    return k->rule;
}

static void norm(float v[3])
{
    const float l = sqrtf(v[0] * v[0] + v[1] * v[1] + v[2] * v[2]);
    int i;

    for (i = 0; i < 3; i++) {
        v[i] = l > 1e-6f ? v[i] / l : (i == 1 ? 1.0f : 0.0f);
    }
}

static void cross(const float a[3], const float b[3], float o[3])
{
    o[0] = a[1] * b[2] - a[2] * b[1];
    o[1] = a[2] * b[0] - a[0] * b[2];
    o[2] = a[0] * b[1] - a[1] * b[0];
}

/* A vertex's place in the map, from its clip coordinates. */
static void place(const G3dLook *k, const G3dVertex *v, float out[3])
{
    const float w = (float)v->w / 4096.0f;
    const float x = ((float)v->x / 4096.0f - k->sx * w) / k->px, y = (float)v->y / 4096.0f / k->py;
    int i;

    for (i = 0; i < 3; i++) {
        out[i] = k->eye[i] + k->right[i] * x + k->up[i] * y + k->fwd[i] * w;
    }
}

/* A picture shown to the player over the map: a cut-in (the VS band, a badge, a key item) and its sparks, the
 * picture an encounter effect breaks up, all drawn with a camera of their own; and the "!", "?", "..." and note
 * over a head, which the game pulls 4 units nearer (aletheia ov021 fldeff_gyoe.c; its people, less than 1).  The
 * place in the map that comes back from their clip coordinates means nothing, or is not theirs to be lit by. */
static int is_sign(const G3dSnapshot *s, u32 at, const EidosFieldCam *c)
{
    const G3dPoly *p = &s->polys[at];
    const float y = c->fcos / c->fsin, x = y / c->aspect, depth = c->zfar - c->znear;
    const float a = (c->zfar + c->znear) / depth, b = 2.0f * c->zfar * c->znear / depth;
    u32 i;

    if (p->sign || (s->poly_tex[at] >= 0 && s->tex[s->poly_tex[at]].cap)) {
        return 1;                       /* (a cut-in's camera can have the field's own angle; a captured picture has its look) */
    }
    if (p->lens[0] == 0 && p->lens[1] == 0) {
        return 0;                       /* (the port's own: the clouds) */
    }
    if (fabsf((float)p->lens[0] / 4096.0f - x) > 0.01f * x || fabsf((float)p->lens[1] / 4096.0f - y) > 0.01f * y) {
        return 1;
    }
    for (i = 0; i < p->count; i++) {
        const G3dVertex *v = &s->verts[s->idx[p->first + i]];

        /* (how far its z is from the one the field's camera gives at its distance, map units) */
        if (fabsf(((float)v->z / 4096.0f + b) / a - (float)v->w / 4096.0f) > SIGN_PULL) {
            return 1;
        }
    }
    return 0;
}

/* One more polygon of a lamp. */
static void found_add(u32 key, const TexRule *r, const float mid[3], const float n[3], float area, u32 now)
{
    const float cell = r->radius < 80.0f ? CELL : CELL_WIDE;
    Found *f = NULL;
    u32 i;

    for (i = 0; i < L.n_found; i++) {
        Found *o = &L.found[i];

        if (o->key == key && fabsf(o->at.pos[0] - mid[0]) < cell && fabsf(o->at.pos[1] - mid[1]) < cell &&
            fabsf(o->at.pos[2] - mid[2]) < cell &&
            o->dir[0] * n[0] + o->dir[1] * n[1] + o->dir[2] * n[2] > 0.5f) {
            f = o;
            break;
        }
    }
    if (f == NULL) {
        if (L.n_found == MAX_FOUND) {
            return;
        }
        f = &L.found[L.n_found++];
        memset(f, 0, sizeof *f);
        f->key = key;
        memcpy(f->at.pos, mid, sizeof f->at.pos);
        memcpy(f->dir, n, sizeof f->dir);
        f->seen = now - 1u;
    }
    if (f->seen != now) {
        /* the first polygon of this frame: the sums start again */
        f->seen = now;
        f->weight = 0.0f;
        memset(f->sum, 0, sizeof f->sum);
        memset(f->normal, 0, sizeof f->normal);
    }
    f->weight += area;
    for (i = 0; i < 3; i++) {
        f->sum[i] += mid[i] * area;
        f->normal[i] += n[i] * area;
        f->at.color[i] = r->emit[i];
    }
    f->at.radius = r->radius;
    f->at.halo = r->halo;
}

typedef struct { float d; LookLight l; } Near;

static int nearer(const void *a, const void *b)
{
    const float d = ((const Near *)a)->d - ((const Near *)b)->d;

    return d < 0.0f ? -1 : d > 0.0f ? 1 : 0;
}

static void lights(G3dLook *k, u32 now, u32 passed)
{
    static Near all[MAX_STATIC + MAX_FOUND];
    u32 n = 0, i, j;

    for (i = 0; i < L.n_found;) {
        Found *f = &L.found[i];

        if (f->seen == now && f->weight > 0.0f) {
            float nr[3];

            for (j = 0; j < 3; j++) {
                nr[j] = f->normal[j];
            }
            norm(nr);
            for (j = 0; j < 3; j++) {
                /* (a little in front of the pane, so the wall it is in is lit too) */
                f->at.pos[j] = f->sum[j] / f->weight + nr[j] * 5.0f;
            }
        } else if (now - f->seen > FOUND_KEEP) {
            *f = L.found[--L.n_found];
            continue;
        }
        f->level = clamp01(f->level + (float)passed / 20.0f);
        all[n].l = f->at;
        for (j = 0; j < 3; j++) {
            all[n].l.color[j] *= f->level;
        }
        n++;
        i++;
    }
    for (i = 0; i < L.n_fixed; i++) {
        all[n++].l = L.fixed[i];
    }
    for (i = 0; i < n; i++) {
        const float dx = all[i].l.pos[0] - k->target[0], dy = all[i].l.pos[1] - k->target[1],
                    dz = all[i].l.pos[2] - k->target[2];

        all[i].d = sqrtf(dx * dx + dy * dy + dz * dz) - all[i].l.radius;
    }
    qsort(all, n, sizeof all[0], nearer);
    k->n_lights = n < LOOK_LIGHTS ? n : LOOK_LIGHTS;
    for (i = 0; i < k->n_lights; i++) {
        k->lights[i] = all[i].l;
        if (n > LOOK_LIGHTS) {
            /* the last ones fade as they are about to give their place */
            const float left = (all[LOOK_LIGHTS].d - all[i].d) / 48.0f;

            for (j = 0; j < 3; j++) {
                k->lights[i].color[j] *= clamp01(left);
            }
        }
    }
}

static int glows(const TexRule *r)
{
    return r->emit[0] + r->emit[1] + r->emit[2] > 0.0f;
}

/* One more glow of the frame: its place in the list, -1 when it is full. */
static int glow_add(G3dLook *k, const TexRule *r)
{
    LookGlow *g = &k->glows[k->n_glows];

    if (k->n_glows == LOOK_GLOWS) {
        return -1;
    }
    memcpy(g->from, r->from, sizeof g->from);
    g->range = r->range;
    memcpy(g->emit, r->emit, sizeof g->emit);
    g->keep = r->keep;
    return (int)k->n_glows++;
}

/* The same camera-facing normal for the field and the lighting preview. */
static float surface_normal(float n[3], float v[4][3], u32 count, const float eye[3], const float mid[3])
{
    float a[3], b[3], area, facing = 0.0f;
    int j;

    for (j = 0; j < 3; j++) {
        /* A quad's diagonals also work when two corners coincide. */
        a[j] = v[2][j] - v[0][j];
        b[j] = v[count - 1][j] - v[1][j];
    }
    cross(a, b, n);
    area = 0.5f * sqrtf(n[0] * n[0] + n[1] * n[1] + n[2] * n[2]);
    norm(n);
    for (j = 0; j < 3; j++) {
        facing += n[j] * (eye[j] - mid[j]);
    }
    if (facing < 0.0f) {
        for (j = 0; j < 3; j++) {
            n[j] = -n[j];
        }
    }
    return area;
}

static void polygons(G3dSnapshot *s, const EidosFieldCam *cam, u32 now)
{
    G3dLook *k = &s->look;
    s16 slot_of[MAX_RULES];
    u32 i, j;

    if (s->n_polys > L.cap_polys) {
        LookPoly *p = (LookPoly *)realloc(L.polys, (size_t)s->n_polys * 2u * sizeof *p);

        float (*b)[4] = (float (*)[4])realloc(L.spheres, (size_t)s->n_polys * 2u * sizeof *b);

        L.polys = p != NULL ? p : L.polys;
        L.spheres = b != NULL ? b : L.spheres;
        if (p == NULL || b == NULL) {
            k->on = 0;
            return;
        }
        L.cap_polys = s->n_polys * 2u;
    }
    memset(slot_of, 0xFF, sizeof slot_of);
    for (i = 0; i < s->n_polys; i++) {
        const G3dPoly *p = &s->polys[i];
        LookPoly *o = &L.polys[i];
        const u32 c = p->count;
        float v[4][3], mid[3] = { 0.0f, 0.0f, 0.0f }, l, wlo, whi;
        s32 rule;
        int code = 0;

        memset(o, 0, sizeof *o);
        o->n[1] = 1.0f;
        L.spheres[i][3] = -1.0f;
        if (c < 3u || c > 4u) {
            continue;
        }
        if (is_sign(s, i, cam)) {
            o->code = LOOK_SIGN;
            continue;
        }
        wlo = whi = (float)s->verts[s->idx[p->first]].w;
        for (j = 0; j < c; j++) {
            const G3dVertex *q = &s->verts[s->idx[p->first + j]];
            const float w = (float)q->w;
            u32 m;

            place(k, q, v[j]);
            wlo = w < wlo ? w : wlo;
            whi = w > whi ? w : whi;
            for (m = 0; m < 3; m++) {
                mid[m] += v[j][m] / (float)c;
            }
        }
        memcpy(L.spheres[i], mid, sizeof mid);
        for (j = 0; j < c; j++) {
            const float dx = v[j][0] - mid[0], dy = v[j][1] - mid[1], dz = v[j][2] - mid[2];
            const float d = dx * dx + dy * dy + dz * dz;

            L.spheres[i][3] = d > L.spheres[i][3] ? d : L.spheres[i][3];
        }
        L.spheres[i][3] = sqrtf(L.spheres[i][3]);
        l = surface_normal(o->n, v, c, k->eye, mid);
        /* a picture that always faces the camera has all its corners at one depth */
        if (c == 4u && whi - wlo < 0.5f * 4096.0f && fabsf(v[2][0] - v[0][0]) < SPRITE_MAX &&
            fabsf(v[2][1] - v[0][1]) > 4.0f) {
            code |= LOOK_SPRITE;
        }
        if (s->poly_tex[i] >= 0 && (rule = rule_of(&s->tex[s->poly_tex[i]], mid)) >= 0) {
            const TexRule *r = &L.rules[rule];

            if (r->kind == LOOK_WATER) {
                code |= LOOK_WATER;
            }
            if (glows(r)) {
                if (slot_of[rule] < 0) {
                    slot_of[rule] = (s16)glow_add(k, r);
                }
                if (slot_of[rule] >= 0) {
                    code |= (slot_of[rule] + 1) * LOOK_GLOW;
                }
                if (r->radius > 0.0f && l > 0.0f) {
                    found_add(r->key, r, mid, o->n, l, now);
                }
            }
        }
        o->code = (float)code;
    }
    k->polys = L.polys;
}

/* Which lights each polygon asks the GPU about. */
static void reach(const G3dSnapshot *s)
{
    const G3dLook *k = &s->look;
    u32 i, j;

    for (i = 0; i < s->n_polys; i++) {
        const float *b = L.spheres[i];
        u32 mask = 0;

        for (j = 0; b[3] >= 0.0f && j < k->n_lights; j++) {
            const LookLight *l = &k->lights[j];
            /* (4 more units: the picture between two of the game's moves the view a little) */
            const float dx = l->pos[0] - b[0], dy = l->pos[1] - b[1], dz = l->pos[2] - b[2], r = l->radius + b[3] + 4.0f;

            mask |= dx * dx + dy * dy + dz * dz < r * r ? 1u << j : 0u;
        }
        L.polys[i].lights = (float)mask;
    }
}

static int wanted(void)
{
    static int env = -1;

    if (env < 0) {
        const char *e = getenv("EIDOS_LOOK");

        env = e == NULL || e[0] != '0';
    }
    return env && (eidos_settings_get == NULL || eidos_settings_get(EIDOS_OPT_LOOK) != 0);
}

int eidos_look_shown(void)
{
    /* (a moment without a frame of the field, a menu's or a dialogue's, says nothing) */
    return L.on && wanted() && g3d_hw_look_waiting < 30u;
}

/* The look's numbers now, on the way from the last one. */
static void params(LookParams *p, u32 now)
{
    const float t = L.frames == 0 || now - L.start >= L.frames ? 1.0f : (float)(now - L.start) / (float)L.frames;
    u32 i;

    for (i = 0; i < LOOK_FLOATS; i++) {
        const float a = ((const float *)&L.from)[i], b = ((const float *)&L.to)[i];

        ((float *)p)[i] = a + (b - a) * t;
    }
}

/* The rules of a battle map's textures, found by the same names as the field's: the map is built from the same
 * pictures. */
static struct {
    s32 *rule;                  /* one a texture */
    u8 *kind;                   /* G3dLook.tex_kind */
    u32 n, cap, scene_gen, rules_gen;
    const BmapScene *scene;
} B;

static void battle_rules(const BmapScene *sc, const float at[3])
{
    u32 i;

    B.n = 0;
    if (sc->nt > B.cap) {
        s32 *r = (s32 *)realloc(B.rule, sc->nt * sizeof *r);
        u8 *k = (u8 *)realloc(B.kind, sc->nt);

        B.rule = r != NULL ? r : B.rule;
        B.kind = k != NULL ? k : B.kind;
        if (r == NULL || k == NULL) {
            return;
        }
        B.cap = sc->nt;
    }
    for (i = 0; i < sc->nt; i++) {
        const BmapTexture *t = &sc->t[i];

        B.rule[i] = -1;
        if (t->rgba != NULL && L.n_rules != 0) {
            const u32 key = texture_key(t->rgba, (u32)t->w, (u32)t->h);

            B.rule[i] = rule_named(key);
            dump(t->rgba, (u32)t->w, (u32)t->h, key, at);
        }
    }
    B.n = sc->nt;
}

/* The lamps of a battle's map: it shows more of the place than the field did. */
static void battle_lamps(const G3dLook *k, const BmapScene *sc, u32 now)
{
    u32 i, j, c, m, known = L.n_found;

    for (i = 0; i < sc->nd; i++) {
        const BmapDraw *d = &sc->d[i];
        const TexRule *r = d->tex >= 0 && (u32)d->tex < B.n && B.rule[d->tex] >= 0 ? &L.rules[B.rule[d->tex]] : NULL;

        if (r == NULL || !glows(r) || r->radius <= 0.0f || d->mount) {
            continue;
        }
        for (j = 0; j + 3u <= d->count; j += 3u) {
            float v[3][3], a[3], b[3], n[3], mid[3], l, facing = 0.0f;

            for (c = 0; c < 3; c++) {
                const BmapVertex *q = &sc->v[d->first + j + c];

                for (m = 0; m < 3; m++) {
                    const float *row = k->to_map[m];

                    v[c][m] = row[0] * q->x + row[1] * q->y + row[2] * q->z + row[3];
                }
            }
            for (m = 0; m < 3; m++) {
                a[m] = v[1][m] - v[0][m];
                b[m] = v[2][m] - v[0][m];
                mid[m] = (v[0][m] + v[1][m] + v[2][m]) / 3.0f;
            }
            cross(a, b, n);
            l = 0.5f * sqrtf(n[0] * n[0] + n[1] * n[1] + n[2] * n[2]);
            if (l <= 0.0f) {
                continue;
            }
            norm(n);
            for (m = 0; m < 3; m++) {
                facing += n[m] * (k->eye[m] - mid[m]);
            }
            for (m = 0; m < 3 && facing < 0.0f; m++) {
                n[m] = -n[m];
            }
            found_add(r->key, r, mid, n, l, now);
        }
    }
    for (i = known; i < L.n_found; i++) {
        L.found[i].level = 1.0f;        /* (they were there before the picture) */
    }
}

/* A battle on the real map has the light of the place it is fought in.  Its map is another mesh, scaled and turned
 * under the battle's camera: that camera is given in the field's own coordinates, so the sun's patches, the lamps the
 * field found and the mist lie where they do there.  The renderer lights the finished picture from its depth. */
static int battle_camera(G3dSnapshot *s, s32 kx, s32 ky)
{
    G3dLook *k = &s->look;
    const G3dBackdrop *b = &s->backdrop;
    const BmapScene *sc = (const BmapScene *)b->scene;
    float up[3], at[3];
    u32 i, j;

    if (sc == NULL || sc->place_k <= 0.0f || b->fovy_sin <= 0.0f || b->aspect <= 0.0f) {
        return 0;
    }
    {
        /* place.c place_vertices, the other way */
        const float ca = cosf(sc->place_a), sa = sinf(sc->place_a), q = 1.0f / sc->place_k;
        const float m[3][3] = { { ca * q, 0.0f, sa * q }, { 0.0f, q, 0.0f }, { -sa * q, 0.0f, ca * q } };
        const float own[3] = { 0.0f, 0.38f, 7.0f }, spot[3] = { sc->place_x, sc->place_g[0], sc->place_z };

        for (i = 0; i < 3; i++) {
            k->to_map[i][3] = spot[i];
            up[i] = 0.0f;
            for (j = 0; j < 3; j++) {
                k->to_map[i][j] = m[i][j];
                k->to_map[i][3] -= m[i][j] * own[j];
                up[i] += m[i][j] * b->up[j];
            }
        }
        /* the middle between the two sides, on the ground */
        for (i = 0; i < 3; i++) {
            k->target[i] = k->to_map[i][3] + k->to_map[i][1] * own[1];
            k->eye[i] = at[i] = k->to_map[i][3];
            for (j = 0; j < 3; j++) {
                k->eye[i] += k->to_map[i][j] * b->eye[j];
                at[i] += k->to_map[i][j] * b->target[j];
            }
            k->fwd[i] = at[i] - k->eye[i];
        }
        k->znear = b->znear * q;
        k->zfar = b->zfar * q;
    }
    norm(k->fwd);
    cross(k->fwd, up, k->right);
    norm(k->right);
    cross(k->right, k->fwd, k->up);
    k->py = b->fovy_cos / b->fovy_sin * (float)ky / 4096.0f;
    k->px = b->fovy_cos / b->fovy_sin / b->aspect * (float)kx / 4096.0f;
    return 1;
}

static void battle(G3dSnapshot *s, u32 now)
{
    G3dLook *k = &s->look;
    const G3dBackdrop *b = &s->backdrop;
    const BmapScene *sc = (const BmapScene *)b->scene;
    s32 kx, ky;
    u32 i;

    g3d_hw_view_scale(&kx, &ky);
    if (!battle_camera(s, kx, ky)) {
        return;
    }
    k->time = (float)(now % 360000u) / 60.0f;
    memcpy(k->light, L.light, sizeof k->light);
    params(&k->p, now);
    norm(k->p.sunDir);
    for (i = 0; i < L.n_found; i++) {
        L.found[i].seen = now - 1u;     /* (known for as long as the battle lasts) */
    }
    if (B.scene != sc || B.scene_gen != b->scene_gen || B.rules_gen != L.rules_gen) {
        B.scene = sc;
        B.scene_gen = b->scene_gen;
        B.rules_gen = L.rules_gen;
        battle_rules(sc, k->target);
        battle_lamps(k, sc, now);
    }
    for (i = 0; i < B.n; i++) {
        const TexRule *r = B.rule[i] >= 0 ? &L.rules[B.rule[i]] : NULL;

        B.kind[i] = r == NULL ? 0u : (u8)((r->kind == LOOK_WATER ? 1 : 0) + (glows(r) ? (glow_add(k, r) + 1) * 2 : 0));
    }
    k->tex_kind = B.kind;
    k->n_tex_kind = B.n;
    lights(k, now, 0);
    if (k->p.playerRadius[0] > 0.0f) {
        /* the light the player carries */
        LookLight *l = &k->lights[k->n_lights < LOOK_LIGHTS ? k->n_lights++ : LOOK_LIGHTS - 1u];

        l->pos[0] = k->target[0];
        l->pos[1] = k->target[1] + 22.0f;
        l->pos[2] = k->target[2];
        l->radius = k->p.playerRadius[0];
        memcpy(l->color, k->p.playerColor, sizeof l->color);
        l->halo = 0.0f;
    }
    k->battle = 1;
}

/* The title can run before any campaign has supplied a look. Use fixed
 * samples with the preview's moving sun. The picture thread owns
 * the snapshot and its surfaces and never changes the live map's lights. */
void eidos_look_picture(G3dSnapshot *s, LookPoly *surfaces, float hour)
{
    static const LookParams daylight = {
        .sunDir = { -0.516f, 0.719f, -0.465f }, .sunColor = { 0.95f, 0.78f, 0.53f },
        .shadow = { 0.88f }, .shadowSoft = { 2.2f }, .relief = { 0.55f },
        .skyColor = { 0.35f, 0.43f, 0.62f }, .groundColor = { 0.29f, 0.25f, 0.15f }, .tint = { 0.7f },
        .cookie = { 0.42f }, .cookieSize = { 300.0f }, .cookieSpeed = { 0.05f },
        .fogColor = { 0.48f, 0.65f, 0.9f }, .fogDensity = { 0.012f },
        .shafts = { 0.05f }, .rim = { 0.5f }, .bloom = { 0.5f }, .bloomThreshold = { 0.8f },
        .focusBlur = { 13.0f }, .focusNear = { 3.5f }, .focusFar = { 5.0f }, .occlusion = { 0.9f },
        .exposure = { 1.08f }, .contrast = { 1.1f }, .saturation = { 1.12f },
        .gain = { 1.03f, 1.0f, 0.96f }, .lift = { 0.0f, 0.006f, 0.02f }, .vignette = { 0.3f }, .water = { 1.0f }
    };
    G3dLook *k = &s->look;
    u32 i, j;

    k->p = daylight;
    k->time = hour;
    k->light[0] = k->light[1] = k->light[2] = 1.0f;
    if (s->backdrop.valid) {
        if (!battle_camera(s, 4096, 4096)) {
            return;
        }
        k->battle = 1;
        if (hour >= 20.0f) {
            /* The Glow sample uses the outdoor night colours and bloom. */
            k->p.sunColor[0] = 0.43f;
            k->p.sunColor[1] = 0.53f;
            k->p.sunColor[2] = 0.8f;
            k->p.skyColor[0] = 0.24f;
            k->p.skyColor[1] = 0.30f;
            k->p.groundColor[0] = 0.07f;
            k->p.groundColor[1] = 0.09f;
            k->p.groundColor[2] = 0.20f;
            k->p.tint[0] = 0.2f;
            k->p.bloom[0] = 0.9f;
            k->p.bloomThreshold[0] = 0.7f;
            k->p.shafts[0] = 0.03f;
        }
        if (s->sun.valid) {
            for (i = 0; i < 3; i++) {
                k->p.sunDir[i] = 0.0f;
                for (j = 0; j < 3; j++) {
                    k->p.sunDir[i] += k->to_map[i][j] * s->sun.dir[j];
                }
            }
        }
    } else {
        /* The beach preview has nearly white sand. Keep the texture visible
         * throughout the sweep without changing the campaign's exposure. */
        k->p.exposure[0] = 0.77f;
        k->p.bloom[0] = 0.18f;
        k->p.bloomThreshold[0] = 1.1f;
        k->p.shafts[0] = 0.012f;
        if (s->sun.valid) {
            memcpy(k->p.sunDir, s->sun.dir, sizeof k->p.sunDir);
        }
        if (!k->on && surfaces != NULL) {
            for (i = 0; i < s->n_polys; i++) {
                const G3dPoly *p = &s->polys[i];
                float v[4][3];

                if (p->count < 3 || p->count > 4) {
                    continue;
                }
                for (j = 0; j < p->count; j++) {
                    place(k, &s->verts[s->idx[p->first + j]], v[j]);
                }
                (void)surface_normal(surfaces[i].n, v, p->count, k->eye, v[0]);
                if ((p->tag & G3D_TAG_KIND) == G3D_TAG_BOARD) {
                    surfaces[i].code = LOOK_SPRITE;
                }
            }
            k->polys = surfaces;
            k->on = 1;
        }
    }
    norm(k->p.sunDir);
    s->sun.valid = 0;   /* HD-2D draws its own shadows. */
}

/* hw3d.h g3d_hw_set_look_hook */
static void look_hook(G3dSnapshot *s)
{
    G3dLook *k = &s->look;
    EidosFieldCam c;
    void *field;
    unsigned steps;
    const u32 now = bw_input_frame_number();
    u32 i, passed;
    int cut, jumped;

    memset(k, 0, sizeof *k);
    if (!L.on || !wanted()) {
        return;
    }
    if (s->backdrop.valid) {
        battle(s, now);
        return;
    }
    field = eidos_map_edges_field(&steps);
    if (field == NULL || steps == L.steps || eidos_ui_enabled == NULL || !eidos_ui_enabled()) {
        return;                         /* (not a frame of the field: a menu's) */
    }
    L.steps = steps;
    if (!eidos_field_camera(field, &c)) {
        return;
    }
    if (ov021_FIELDMAP_GetZoneId != NULL) {
        const int zone = ov021_FIELDMAP_GetZoneId(field);

        /* Floors can reuse coordinates. Keep offscreen lamps across seamless zone borders only. */
        if (zone != L.zone && (ZONEDATA_IsSameMatrixGroup == NULL || !ZONEDATA_IsSameMatrixGroup(L.zone, zone))) {
            L.n_found = 0;
        }
        L.zone = zone;
    }
    {
        /* another place (a door, a warp): the lamps of the last one go */
        const float dx = c.target[0] - L.target[0], dz = c.target[2] - L.target[2];

        jumped = dx * dx + dz * dz > 256.0f * 256.0f;
        if (jumped) {
            L.n_found = 0;
        }
    }
    k->on = 1;
    if (g3d_hw_look_waiting < 30u) {
        g3d_hw_look_waiting++;
    }
    memcpy(k->eye, c.eye, sizeof k->eye);
    memcpy(k->target, c.target, sizeof k->target);
    for (i = 0; i < 3; i++) {
        /* (hw3d.c field_motion: the view before counts only when it was the last one drawn) */
        const int follows = now - L.cam_at <= 4u && fabsf(c.eye[i] - L.eye[i]) < 32.0f;

        k->eye_mid[i] = follows ? 0.5f * (c.eye[i] + L.eye[i]) : c.eye[i];
        k->target_mid[i] = follows ? 0.5f * (c.target[i] + L.target[i]) : c.target[i];
        k->fwd[i] = c.target[i] - c.eye[i];
    }
    passed = now - L.cam_at > 60u ? 60u : now - L.cam_at;
    cut = passed > 12u;                 /* (the field was gone: a door, a menu, a battle) */
    if (L.frames != 0 && (cut || jumped) && L.start - L.cam_at <= now - L.cam_at) {
        L.frames = 0;                   /* a fade that began out of sight: this place opens in its own light */
    }
    memcpy(L.eye, c.eye, sizeof L.eye);
    memcpy(L.target, c.target, sizeof L.target);
    L.cam_at = now;
    norm(k->fwd);
    cross(k->fwd, c.up, k->right);
    norm(k->right);
    cross(k->right, k->fwd, k->up);
    k->px = c.fcos / c.fsin / c.aspect * c.kx;
    k->py = c.fcos / c.fsin * c.ky;
    k->sx = c.sx;
    k->znear = c.znear;
    k->zfar = c.zfar;
    k->time = (float)(now % 360000u) / 60.0f;
    {
        const u16 light = g3d_hw_light_color(0);

        for (i = 0; i < 3; i++) {
            k->light[i] = (float)((light >> (5u * i)) & 31u) / 31.0f;
        }
        memcpy(L.light, k->light, sizeof L.light);
    }
    params(&k->p, now);
    norm(k->p.sunDir);
    polygons(s, &c, now);
    if (!k->on) {
        return;
    }
    for (i = 0; cut && i < L.n_found;) {
        /* only the lamps this place shows: the last room's stood where the void is now */
        if (L.found[i].seen != now) {
            L.found[i] = L.found[--L.n_found];
        } else {
            i++;
        }
    }
    lights(k, now, passed);
    if (k->p.playerRadius[0] > 0.0f && ov021_FIELDMAP_GetMmdlSys != NULL && ov010_FLDMMDL_SysSearchPlayer != NULL &&
        ov010_FLDMMDL_GetPos != NULL) {
        void *sys = ov021_FIELDMAP_GetMmdlSys(field);
        void *me = sys != NULL ? ov010_FLDMMDL_SysSearchPlayer(sys) : NULL;
        s32 at[3];

        if (me != NULL) {
            LookLight *l = &k->lights[k->n_lights < LOOK_LIGHTS ? k->n_lights++ : LOOK_LIGHTS - 1u];

            ov010_FLDMMDL_GetPos(me, at);
            l->pos[0] = (float)at[0] / 4096.0f;
            l->pos[1] = (float)at[1] / 4096.0f + 22.0f;
            l->pos[2] = (float)at[2] / 4096.0f + 6.0f;
            l->radius = k->p.playerRadius[0];
            memcpy(l->color, k->p.playerColor, sizeof l->color);
            l->halo = 0.0f;
        }
    }
    reach(s);
}
