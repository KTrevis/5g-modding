/*
 * engine/platform/plat_gl_look.c -- the look of the field on OpenGL.
 *
 * plat_gl3d.c draws the DS's polygons; with a look (engine/g3d/look.h) in the
 * snapshot it draws them with this file's program instead, into half-float
 * colour, and hands the frame to eidos_look_finish:
 *
 *   1. eidos_look_shadows   the polygons seen from the sun, cut out by their
 *                           textures, into a depth map
 *      eidos_look_depth     their depth alone, so that what is hidden is not
 *                           lit
 *   2. the polygons         each pixel's place in the map comes back from its
 *                           clip coordinates; the game's lit colour takes the
 *                           sun, the sky, the lamps, the glow of its texture
 *                           and the mist.  Lit where they are drawn, so
 *                           see-through ones and the anti-aliased edges are
 *                           right without more passes
 *   3. the air              at a quarter of the size: the dark of the corners, the halo of
 *                           the lamps and the sun's shafts, from the depth
 *   4. the camera           depth of field at a quarter, bloom over six
 *                           halvings, then exposure, colours and vignette
 *
 * Light is computed linear.  Targets hold it as x^(1/2.2), so blending and
 * the DS's fog pass mix colours as they do without a look.
 */
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "plat_g3d.h"
#include "plat_gl_look.h"
#include "plat_thread.h"

#if !defined(__vita__)

#ifndef GL_RGBA16F
#define GL_RGBA16F 0x881A
#endif
#ifndef GL_HALF_FLOAT
#define GL_HALF_FLOAT 0x140B
#endif
#ifndef GL_DEPTH_COMPONENT24
#define GL_DEPTH_COMPONENT24 0x81A6
#endif
#ifndef GL_COMPARE_REF_TO_TEXTURE
#define GL_COMPARE_REF_TO_TEXTURE 0x884E
#endif

#define K_VECS 24
#define SHADOW_SIZE 1536
#define SHADOW_REACH 368.0f     /* half the side of what the shadow map covers, map units */
#define BLOOM_STEPS 6

/* What every program here shares: the numbers (pack), a point's place, the patches of light and the shadows. */
#define GLSL_COMMON \
    "uniform vec4 u_k[24];\n" \
    "#define EYE u_k[0].xyz\n" \
    "#define TIME u_k[3].w\n" \
    "#define LOOK_SUN_DIR u_k[4].xyz\n" \
    "#define SUNCOL u_k[5].xyz\n" \
    "#define FOCUS u_k[11].z\n" \
    "#define GROUND u_k[13].x\n" \
    "vec3 lin(vec3 c) { return pow(max(c, vec3(0.0)), vec3(2.2)); }\n" \
    "vec3 enc(vec3 c) { return pow(max(c, vec3(0.0)), vec3(1.0 / 2.2)); }\n" \
    "float luma(vec3 c) { return dot(c, vec3(0.2126, 0.7152, 0.0722)); }\n" \
    "vec3 ray(vec2 clip_over_w) {\n" \
    "    return u_k[1].xyz * ((clip_over_w.x - u_k[2].w) / u_k[0].w) + u_k[2].xyz * (clip_over_w.y / u_k[1].w)\n" \
    "         + u_k[3].xyz;\n" \
    "}\n" \
    "float hash(vec2 p) {\n" \
    "    vec3 q = fract(vec3(p.xyx) * 0.1031);\n" \
    "    q += dot(q, q.yzx + 33.33);\n" \
    "    return fract((q.x + q.y) * q.z);\n" \
    "}\n" \
    "uniform sampler2D u_noise;\n"     /* a random value a texel */ \
    "float noise(vec2 p) {\n" \
    "    vec2 i = floor(p), f = fract(p);\n" \
    "    return textureLod(u_noise, (i + f * f * (3.0 - 2.0 * f) + 0.5) / 256.0, 0.0).r;\n" \
    "}\n" \
    "float fbm(vec2 p) {\n" \
    "    return noise(p) * 0.55 + noise(p * 2.13 + 17.3) * 0.3 + noise(p * 4.31 + 5.1) * 0.15;\n" \
    "}\n"

#define GLSL_SUN \
    "uniform sampler2DShadow u_shadow;\n" \
    /* under a ceiling: 0 where the way to the sun goes through it, 1 where it leaves by a side of the room */ \
    "float indoors(vec3 p) {\n" \
    "    if (u_k[23].x <= 0.0) { return 1.0; }\n" \
    "    vec2 h = p.xz + LOOK_SUN_DIR.xz * (max(u_k[23].x - p.y, 0.0) / max(LOOK_SUN_DIR.y, 0.05));\n" \
    "    vec2 e = min(h - u_k[17].xy, u_k[17].zw - h);\n" \
    "    return 1.0 - u_k[4].w * smoothstep(0.0, 1.0 + u_k[12].w, min(e.x, e.y));\n" \
    "}\n" \
    /* the light let through by what hangs over the map: a ceiling, clouds, or leaves that stir */ \
    "float cookie(vec3 p) {\n" \
    "    float open = indoors(p);\n" \
    "    if (u_k[7].w <= 0.0) { return open; }\n" \
    "    vec2 q = (p.xz - LOOK_SUN_DIR.xz / max(LOOK_SUN_DIR.y, 0.2) * (p.y - GROUND)) / u_k[8].x;\n" \
    "    float t = TIME * u_k[8].y;\n" \
    "    float kind = u_k[8].z, wide = 1.0, leaf = 1.0, pane = 1.0;\n" \
    "    if (kind < 1.0) { wide = smoothstep(0.36, 0.62, fbm(q + vec2(t, t * 0.6))); }\n" \
    "    if (kind > 0.0 && kind < 2.0) {\n" \
    "        vec2 sway = vec2(sin(t * 1.7 + q.y * 1.3), cos(t * 1.3 + q.x * 1.1)) * 0.10;\n" \
    "        leaf = smoothstep(0.45, 0.56, noise(q + sway) * 0.42 + noise(q * 2.3 - sway * 1.6 + 9.0) * 0.33\n" \
    "                   + noise(q * 5.3 + sway * 3.0 + 4.0) * 0.25);\n" \
    "    }\n" \
    /* a window of two by two panes, laid down on the floor every cell */ \
    "    if (kind > 1.0) {\n" \
    "        vec2 w = abs(fract(q) - 0.5) / vec2(0.30, 0.24), e = vec2(0.05);\n" \
    "        w = smoothstep(vec2(0.04), vec2(0.04) + e, w) * (1.0 - smoothstep(1.0 - e, vec2(1.0) + e, w));\n" \
    "        pane = w.x * w.y;\n" \
    "    }\n" \
    "    return open - open * u_k[7].w * (1.0 - mix(mix(wide, leaf, min(kind, 1.0)), pane, max(kind - 1.0, 0.0)));\n" \
    "}\n" \
    "vec3 sunspace(vec3 p) {\n" \
    "    vec4 q = vec4(p, 1.0);\n" \
    "    return vec3(dot(u_k[14], q), dot(u_k[15], q), dot(u_k[16], q));\n" \
    "}\n" \
    "float inside(vec2 s) {\n"          /* 1 in the shadow map, fading to 0 at its edge */ \
    "    vec2 e = smoothstep(vec2(0.0), vec2(0.06), min(s, 1.0 - s));\n" \
    "    return e.x * e.y;\n" \
    "}\n"

/* What the field's polygons (k_look_glsl), a battle's map (k_map_glsl) and its picture (k_fs_light) share, so that a
 * place looks the same in the three. */
#define GLSL_SHADE \
    "uniform vec4 u_li[48];\n" \
    "float sun_at(vec3 p) {\n"         /* 1 in the sun .. 0 in a shadow */ \
    "    if (u_k[13].y < 0.5) { return 1.0; }\n" \
    "    vec3 s = sunspace(p);\n" \
    "    float r = u_k[12].w * 0.5 * u_k[13].z, a = 0.0;\n" \
    /* the corners first: where they agree there is no edge between them */ \
    "    a = texture(u_shadow, vec3(s.xy + vec2(-r, -r), s.z)) + texture(u_shadow, vec3(s.xy + vec2(r, -r), s.z))\n" \
    "      + texture(u_shadow, vec3(s.xy + vec2(-r, r), s.z)) + texture(u_shadow, vec3(s.xy + vec2(r, r), s.z));\n" \
    "    if (a <= 0.0 || a >= 4.0) { return mix(1.0, a / 4.0, inside(s.xy)); }\n" \
    "    a += texture(u_shadow, vec3(s.xy + vec2(-r, 0.0), s.z)) + texture(u_shadow, vec3(s.xy + vec2(r, 0.0), s.z))\n" \
    "       + texture(u_shadow, vec3(s.xy + vec2(0.0, -r), s.z)) + texture(u_shadow, vec3(s.xy + vec2(0.0, r), s.z))\n" \
    "       + texture(u_shadow, s);\n" \
    "    return mix(1.0, a / 9.0, inside(s.xy));\n" \
    "}\n" \
    "float sun_seen(vec3 p, vec3 off) {\n" \
    "    return mix(1.0, sun_at(p + off + LOOK_SUN_DIR * 1.5), u_k[4].w) * cookie(p);\n" \
    "}\n" \
    "float lamp_at(float d2, float r) {\n" \
    "    float a = 1.0 - d2 / (r * r);\n" \
    "    return a * a / (1.0 + 3.0 * d2 / (r * r));\n" \
    "}\n" \
    /* the ripples of the water: which way it faces */ \
    "vec3 ripple(vec3 p) {\n" \
    "    vec2 q = floor(p.xz) / 7.0;\n" \
    "    return normalize(vec3(noise(q + TIME * 0.5) - 0.5, 1.6, noise(q.yx - TIME * 0.4 + 7.0) - 0.5));\n" \
    "}\n" \
    /* a lamp in them: back the view thrown back by the water, l the way to the lamp */ \
    "float glint(vec3 back, vec3 l, float d, float a) {\n" \
    "    return a * pow(max(dot(back, l / max(d, 1.0)), 0.0), 40.0) * 3.0;\n" \
    "}\n" \
    /* the light on the water: the sun's sparks, the lamps' glints and the sky at a low angle */ \
    "float sparks(vec3 p) {\n" \
    "    return smoothstep(0.86, 0.98, noise(floor(p.xz * 0.5) * 0.9 + vec2(TIME * 0.9, -TIME * 0.6)))\n" \
    "         * smoothstep(0.35, 0.8, noise(p.xz / 34.0 + TIME * 0.11)) * 2.2;\n" \
    "}\n" \
    "vec3 water_light(vec3 view, vec3 wn, vec3 spark, vec3 glints) {\n" \
    /* (seen from no lower than the field's camera: a battle's would turn all the water the sky's colour) */ \
    "    float fres = pow(1.0 - max(dot(-normalize(vec3(view.x, min(view.y, -0.6), view.z)), wn), 0.0), 3.0);\n" \
    "    return u_k[9].w * (spark + glints * u_k[8].w + u_k[6].xyz * fres * 0.5);\n" \
    "}\n" \
    /* the light of a glowing texture: a LookGlow's two vectors */ \
    "vec3 glow_light(vec3 tex, vec4 from, vec4 emit) {\n" \
    "    float m = from.w <= 0.0 ? 1.0 : 1.0 - smoothstep(from.w * 0.8, from.w, distance(tex, from.rgb));\n" \
    "    return emit.rgb * mix(vec3(0.35 + 0.9 * luma(tex)), lin(tex) * 1.6, emit.w) * m * u_k[9].x;\n" \
    "}\n" \
    /* the texels on the outline of a person, on the side the sun comes from (e) */ \
    "vec3 rim_light(vec3 alb, vec3 sun, vec3 lamps, float e) {\n" \
    "    return (alb * 0.7 + 0.12) * (sun * 0.8 + lamps) * e * u_k[9].z;\n" \
    "}\n"

static const char k_look_glsl[] =
    "in vec4 v_clip;\n"
    "flat in vec4 v_look;\n"
    "flat in float v_lights;\n"
    "layout(location = 2) out vec4 o_sign;\n"
    "bool is_sign() { return (int(v_look.w + 0.5) & 4) != 0; }\n"
    GLSL_COMMON GLSL_SUN GLSL_SHADE
    "uniform vec4 u_gl[128];\n"
    "bool solid(vec2 st) {\n"
    "    int x = wrapc(int(floor(st.x / 16.0)), u_texsize.x, u_wrap.x, u_wrap.z);\n"
    "    int y = wrapc(int(floor(st.y / 16.0)), u_texsize.y, u_wrap.y, u_wrap.w);\n"
    "    return texelFetch(u_texture, ivec2(x, y), 0).a > 0.5;\n"
    "}\n"
    "vec3 look(vec3 col, vec3 tex, vec3 shade, bool textured) {\n"
    "    if (is_sign()) { return col; }\n"
    "    vec4 clip = v_clip / 4096.0;\n"
    "    vec3 toP = ray(clip.xy / clip.w) * clip.w, p = EYE + toP, view = normalize(toP);\n"
    "    int code = int(v_look.w + 0.5), gi = (code >> 4) - 1;\n"
    "    bool sprite = (code & 1) != 0, water = (code & 2) != 0;\n"
    "    vec3 n = v_look.xyz;\n"
    "    vec3 own = textured ? tex * mix(vec3(luma(shade)), shade, u_k[6].w) : col;\n"
    "    vec3 base = lin(own);\n"
    /* what a lamp lights: the texture without the hour's colour in it */
    "    vec3 alb = textured ? lin(tex * mix(vec3(1.0), clamp(shade / max(u_k[12].xyz, vec3(0.2)), 0.0, 1.0), 0.6)) : base;\n"
    "    vec3 amb = mix(u_k[7].xyz, u_k[6].xyz, sprite ? 0.8 : n.y * 0.5 + 0.5);\n"
    "    float facing = sprite ? 1.0 : mix(1.0, clamp(dot(n, LOOK_SUN_DIR) / max(LOOK_SUN_DIR.y, 0.25), 0.0, 1.3), u_k[5].w);\n"
    "    float seen = sun_seen(p, (sprite ? vec3(0.0, 1.0, 0.0) : n) * 1.2);\n"
    /* (people stay easy to see in the shade) */
    "    vec3 sun = SUNCOL * (sprite ? mix(seen, 1.0, 0.3) : seen);\n"
    "    vec3 lamps = vec3(0.0), glints = vec3(0.0);\n"
    "    vec3 wn = water ? ripple(p) : vec3(0.0, 1.0, 0.0), back = reflect(view, wn);\n"
    "    vec2 edge = vec2(0.0);\n"
    "    vec3 dx = dFdx(p), dy = dFdy(p);\n"
    "    vec2 sx = dFdx(v_st), sy = dFdy(v_st);\n"
    /* (exact as it is: with the 24th light in it, adding 0.5 would round to another set) */
    "    int near = int(v_lights);\n"
    "    for (int i = 0; near != 0; i++, near >>= 1) {\n"
    "        if ((near & 1) == 0) { continue; }\n"
    "        vec3 l = u_li[i * 2].xyz - p;\n"
    "        float r = u_li[i * 2].w, d2 = dot(l, l);\n"
    "        if (d2 >= r * r) { continue; }\n"
    "        float d = sqrt(d2), a = lamp_at(d2, r);\n"
    "        float f = sprite ? 0.55 : clamp(dot(n, l / max(d, 1.0)) * 0.75 + 0.35, 0.0, 1.0);\n"
    "        lamps += u_li[i * 2 + 1].xyz * a * f;\n"
    "        if (water) { glints += u_li[i * 2 + 1].xyz * glint(back, l, d, a); }\n"
    "    }\n"
    "    lamps *= u_k[8].w;\n"
    "    vec3 light = base * (amb + sun * facing) + alb * lamps;\n"
    "    if (sprite && textured && u_k[9].z > 0.0) {\n"
    "        vec2 to = vec2(dot(LOOK_SUN_DIR, u_k[1].xyz), dot(LOOK_SUN_DIR, u_k[2].xyz));\n"
    "        vec2 px = vec2(length(sx), length(sy));\n"
    "        vec2 st1 = v_st + sx / max(px.x, 0.001) * 16.0 * sign(to.x), st2 = v_st + sy / max(px.y, 0.001) * 16.0;\n"
    "        float e = (solid(st1) ? 0.0 : 0.6) + (solid(st2) ? 0.0 : 1.0);\n"
    "        light += rim_light(alb, sun, lamps, e);\n"
    "    }\n"
    "    if (water) { light += water_light(view, wn, sun * sparks(p), glints); }\n"
    "    if (gi >= 0) { light += glow_light(tex, u_gl[gi * 2], u_gl[gi * 2 + 1]); }\n"
    "    float far = max(clip.w - FOCUS, 0.0) / 16.0;\n"
    "    float fog = 1.0 - exp(-u_k[10].w * far);\n"
    "    if (u_k[11].x > 0.0) {\n"
    "        vec2 q = p.xz / 88.0;\n"
    "        float bank = smoothstep(0.30, 0.75, fbm(q + vec2(TIME * 0.035, TIME * 0.012)))\n"
    "                   * (0.55 + 0.45 * noise(q * 3.0 - vec2(TIME * 0.06, 0.0)));\n"
    "        float h = max(p.y - GROUND, 0.0) / u_k[11].y;\n"
    "        fog = 1.0 - (1.0 - fog) * (1.0 - u_k[11].x * bank * exp(-h * h * 2.0));\n"
    "    }\n"
    /* (no mist on pure black: the void round a room) */
    "    fog *= smoothstep(0.0, 0.03, max(own.r, max(own.g, own.b)));\n"
    "    light = mix(light, u_k[10].xyz + lamps * 0.25, clamp(fog, 0.0, 1.0));\n"
    "    return enc(light);\n"
    "}\n";

/* The part of a battle's map (plat_gl3d.c k_fsb, with LOOK): the light its water and its glowing textures add, at
 * their own place, which the finished picture's depth does not have (the water writes none). */
static const char k_map_glsl[] =
    "layout(location = 2) out vec4 o_more;\n"
    GLSL_COMMON GLSL_SUN GLSL_SHADE
    "uniform vec4 u_map[3];\n"         /* a battle point's place in the field */
    "uniform int u_kind;\n"            /* G3dLook.tex_kind: 1 water, 2 glows */
    "uniform vec4 u_glow[2];\n"
    "vec3 more(vec3 tex) {\n"
    "    vec3 light = u_kind >= 2 ? glow_light(tex, u_glow[0], u_glow[1]) : vec3(0.0);\n"
    "    if ((u_kind & 1) == 0) { return light; }\n"
    "    vec4 q = vec4(v_pos, 1.0);\n"
    "    vec3 p = vec3(dot(u_map[0], q), dot(u_map[1], q), dot(u_map[2], q)), view = normalize(p - EYE);\n"
    "    vec3 wn = ripple(p), back = reflect(view, wn), glints = vec3(0.0);\n"
    "    int lamps = u_k[8].w > 0.0 ? int(u_k[11].w) : 0;\n"
    "    for (int i = 0; i < lamps; i++) {\n"
    "        vec3 l = u_li[i * 2].xyz - p;\n"
    "        float r = u_li[i * 2].w, d2 = dot(l, l);\n"
    "        if (d2 < r * r) { glints += u_li[i * 2 + 1].xyz * glint(back, l, sqrt(d2), lamp_at(d2, r)); }\n"
    "    }\n"
    /* (most of the water has no spark: its shadow is not asked) */
    "    float spark = sparks(p);\n"
    "    vec3 lit = spark > 0.0 ? SUNCOL * sun_seen(p, vec3(0.0, 1.2, 0.0)) * spark : vec3(0.0);\n"
    "    return light + water_light(view, wn, lit, glints);\n"
    "}\n";

static const char k_vs_look[] =
    "#version 330 core\n"
    "layout(location = 0) in vec4 a_pos;\n"
    "layout(location = 1) in vec2 a_st;\n"
    "layout(location = 2) in vec3 a_rgb;\n"
    "layout(location = 4) in vec4 a_look;\n"
    "layout(location = 5) in float a_lights;\n"
    "out vec2 v_st;\n"
    "out vec3 v_rgb;\n"
    "flat out vec4 v_rng;\n"
    "out vec4 v_clip;\n"
    "flat out vec4 v_look;\n"
    "flat out float v_lights;\n"
    "void main() {\n"
    "    v_st = a_st;\n"
    "    v_rgb = a_rgb;\n"
    "    v_rng = vec4(0.0);\n"
    "    v_clip = a_pos;\n"
    "    v_look = a_look;\n"
    "    v_lights = a_lights;\n"
    "    gl_Position = a_pos;\n"
    "}\n";

static const char k_vs_shadow[] =
    "#version 330 core\n"
    "layout(location = 0) in vec4 a_pos;\n"
    "layout(location = 1) in vec2 a_st;\n"
    "layout(location = 4) in vec4 a_look;\n"
    "out vec2 v_st;\n"
    GLSL_COMMON
    "void main() {\n"
    "    vec4 c = a_pos / 4096.0;\n"
    /* (not through ray(): a corner behind the camera has a w of 0 or less) */
    "    vec3 p = EYE + u_k[1].xyz * ((c.x - u_k[2].w * c.w) / u_k[0].w) + u_k[2].xyz * (c.y / u_k[1].w) + u_k[3].xyz * c.w;\n"
    "    vec4 q = vec4(p, 1.0);\n"
    "    vec3 s = vec3(dot(u_k[14], q), dot(u_k[15], q), clamp(dot(u_k[16], q), 0.0, 1.0));\n"
    "    v_st = a_st;\n"
    /* (a sign and a pane of glass throw no shadow) */
    "    gl_Position = (int(a_look.w + 0.5) & 12) != 0 ? vec4(2.0, 2.0, 2.0, 1.0) : vec4(s * 2.0 - 1.0, 1.0);\n"
    "}\n";

#define GLSL_WRAPC \
    "int wrapc(int v, int size, int rep, int flip) {\n" \
    "    if (rep == 0) { return clamp(v, 0, size - 1); }\n" \
    "    if (flip != 0) { int k = v & (size * 2 - 1); return k >= size ? size * 2 - 1 - k : k; }\n" \
    "    return v & (size - 1);\n" \
    "}\n"

static const char k_fs_shadow[] =
    "#version 330 core\n"
    "in vec2 v_st;\n"
    "uniform sampler2D u_texture;\n"
    "uniform ivec4 u_wrap;\n"
    "uniform int u_tex;\n"
    GLSL_WRAPC
    "void main() {\n"
    "    if (u_tex == 1) {\n"
    "        ivec2 z = textureSize(u_texture, 0);\n"
    "        ivec2 t = ivec2(floor(v_st / 16.0));\n"
    "        if (texelFetch(u_texture, ivec2(wrapc(t.x, z.x, u_wrap.x, u_wrap.z), wrapc(t.y, z.y, u_wrap.y, u_wrap.w)), 0).a < 0.6) { discard; }\n"
    "    }\n"
    "}\n";

/* What the main program (plat_gl3d.c k_fs3) draws opaque; a texel in doubt is left to it. */
static const char k_vs_depth[] =
    "#version 330 core\n"
    "layout(location = 0) in vec4 a_pos;\n"
    "layout(location = 1) in vec2 a_st;\n"
    "out vec2 v_st;\n"
    "void main() { v_st = a_st; gl_Position = a_pos; }\n";

static const char k_fs_depth[] =
    "#version 330 core\n"
    "in vec2 v_st;\n"
    "uniform sampler2D u_texture;\n"
    "uniform ivec4 u_wrap;\n"
    "uniform int u_tex;\n"
    GLSL_WRAPC
    "void main() {\n"
    "    if (u_tex == 1) {\n"
    "        ivec2 z = textureSize(u_texture, 0);\n"
    "        ivec2 t = ivec2(floor(v_st / 16.0));\n"
    "        if (texelFetch(u_texture, ivec2(wrapc(t.x, z.x, u_wrap.x, u_wrap.z), wrapc(t.y, z.y, u_wrap.y, u_wrap.w)), 0).a < 0.99) { discard; }\n"
    "    }\n"
    "}\n";

static const char k_vs_quad[] =
    "#version 330 core\n"
    "out vec2 uv;\n"
    "void main() {\n"
    "    vec2 p = vec2((gl_VertexID << 1) & 2, gl_VertexID & 2);\n"
    "    uv = p;\n"
    "    gl_Position = vec4(p * 2.0 - 1.0, 0.0, 1.0);\n"
    "}\n";

#define GLSL_DEPTH \
    "uniform sampler2D u_dep;\n" \
    "float depth(vec2 at) {\n"          /* the distance along the view; 0: nothing drawn */ \
    "    float d = texture(u_dep, at).r;\n" \
    "    if (d >= 0.99999) { return 0.0; }\n" \
    "    if (u_k[22].w > 0.0 && d > 0.9995) { return 0.0625 / (1.0 - d); }\n" \
    "    float n = u_k[20].w, f = u_k[21].w;\n" \
    "    return 2.0 * f * n / ((f + n) - (2.0 * d - 1.0) * (f - n));\n" \
    "}\n"

/* The air: rgb the light in it, a the light left in the corners. */
static const char k_fs_air[] =
    "#version 330 core\n"
    "in vec2 uv;\n"
    "out vec4 o;\n"
    GLSL_COMMON GLSL_SUN GLSL_DEPTH
    "uniform vec4 u_li[48];\n"
    "uniform vec2 u_px;\n"
    "uniform sampler2D u_src;\n"
    "vec3 at(vec2 v) { float w = depth(v); return EYE + ray(v * 2.0 - 1.0) * w; }\n"
    "void main() {\n"
    "    float w = depth(uv), end = w > 0.0 ? w : FOCUS + 200.0;\n"
    "    vec3 r = ray(uv * 2.0 - 1.0);\n"
    "    float stretch = length(r);\n"
    "    vec3 dir = r / stretch, air = vec3(0.0);\n"
    "    float len = end * stretch;\n"
    "    for (int i = 0; i < int(u_k[11].w); i++) {\n"
    "        float k = u_li[i * 2 + 1].w;\n"
    "        if (k <= 0.0) { continue; }\n"
    "        vec3 l = u_li[i * 2].xyz - EYE;\n"
    "        float t0 = dot(l, dir), h2 = dot(l, l) - t0 * t0, rad = u_li[i * 2].w * 0.55;\n"
    "        if (h2 >= rad * rad) { continue; }\n"
    "        float h = sqrt(max(h2, 0.0) + 9.0), a = 1.0 - h2 / (rad * rad);\n"
    "        air += u_li[i * 2 + 1].xyz * k * a * a * (atan((len - t0) / h) + atan(t0 / h)) / h;\n"
    "    }\n"
    "    air *= u_k[9].y * u_k[8].w * 2.2;\n"
    "    float jitter = fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715))));\n"
    "    if (u_k[18].w > 0.0 && u_k[13].y > 0.5) {\n"
    "        float from = max(len - 260.0, 0.0), sum = 0.0;\n"
    "        for (int i = 0; i < 10; i++) {\n"
    "            vec3 p = EYE + dir * mix(from, len, (float(i) + jitter) / 10.0);\n"
    "            vec3 s = sunspace(p);\n"
    "            float up = clamp(1.0 - (p.y - GROUND) / 130.0, 0.0, 1.0);\n"
    "            sum += mix(1.0, texture(u_shadow, s), inside(s.xy)) * cookie(p) * up;\n"
    "        }\n"
    "        sum /= 10.0;\n"
    "        vec3 lit = texture(u_src, uv).rgb;\n"
    "        sum *= smoothstep(0.0, 0.08, max(lit.r, max(lit.g, lit.b)));\n"
    "        air += SUNCOL * u_k[18].w * sum * sum;\n"
    "    }\n"
    /* a beam from each window of the side the sun is on: an upright sheet along the sun's way through the middle of
     * the glass, which the view crosses once.  The shadow map cuts it to the panes' height.  They fade out as the sun
     * comes round to the other side. */
    "    if (u_k[23].x > 0.0 && u_k[23].y > 0.0 && u_k[13].y > 0.5 && abs(LOOK_SUN_DIR.x) > 0.1) {\n"
    "        float wall = LOOK_SUN_DIR.x > 0.0 ? u_k[17].z : u_k[17].x, slope = LOOK_SUN_DIR.z / LOOK_SUN_DIR.x;\n"
    "        float a = EYE.z - (EYE.x - wall) * slope, b = dir.z - dir.x * slope, sum = 0.0;\n"
    "        b = abs(b) < 0.001 ? 0.001 : b;\n"
    "        for (int i = 0; i < 16; i++) {\n"
    "            float at = u_k[23].z + float(i) * u_k[23].w, t = (at - a) / b;\n"
    "            vec3 p = EYE + dir * t;\n"
    "            if (at > u_k[17].w || t <= 0.0 || t >= len || p.x < u_k[17].x || p.x > u_k[17].z || p.y > u_k[23].x) { continue; }\n"
    "            vec3 s = sunspace(p);\n"
    "            float q = 2.5 * u_k[13].z, on = 0.0;\n"
    "            for (int j = -1; j <= 1; j++) { on += texture(u_shadow, vec3(s.x, s.y + float(j) * q, s.z)) / 3.0; }\n"
    "            float far = abs(p.x - wall) / max(abs(LOOK_SUN_DIR.x), 0.2);\n"
    "            sum += on * indoors(p) * exp(-far / 110.0) * smoothstep(0.0, 10.0, len - t)\n"
    "                 * (0.75 + 0.25 * noise(vec2(float(i) * 7.3, TIME * 0.25)));\n"
    "        }\n"
    "        vec3 lit = texture(u_src, uv).rgb;\n"
    "        sum *= smoothstep(0.1, 0.35, abs(LOOK_SUN_DIR.x));\n"
    "        air += SUNCOL * u_k[23].y * sum * smoothstep(0.0, 0.08, max(lit.r, max(lit.g, lit.b)));\n"
    "    }\n"
    "    float dark = 0.0;\n"
    "    if (w > 0.0 && u_k[19].z > 0.0) {\n"
    "        vec3 p = EYE + r * w, a = at(uv + vec2(u_px.x, 0.0)) - p, b = p - at(uv - vec2(u_px.x, 0.0));\n"
    "        vec3 c = at(uv + vec2(0.0, u_px.y)) - p, d = p - at(uv - vec2(0.0, u_px.y));\n"
    "        vec3 n = normalize(cross(dot(a, a) < dot(b, b) ? a : b, dot(c, c) < dot(d, d) ? c : d));\n"
    "        float reach = 13.0 / w * u_k[0].w * 0.5;\n"
    "        for (int i = 0; i < 12; i++) {\n"
    "            float q = (float(i) + 0.5) / 12.0, th = float(i) * 2.39996 + jitter * 6.2832;\n"
    "            vec2 v = uv + vec2(cos(th), sin(th) * u_k[1].w / u_k[0].w) * reach * sqrt(q);\n"
    "            vec3 e = at(v) - p;\n"
    "            float l2 = dot(e, e);\n"
    "            dark += max(dot(e, n) - 0.8, 0.0) / (l2 + 6.0) * step(l2, 900.0) * 9.0;\n"
    "        }\n"
    "        dark = clamp(dark / 12.0 * u_k[19].z, 0.0, 0.8);\n"
    "    }\n"
    "    o = vec4(air, 1.0 - dark);\n"
    "}\n";

/* The air smoothed over the jitter's square, without crossing an edge of depth. */
static const char k_fs_smooth[] =
    "#version 330 core\n"
    "in vec2 uv;\n"
    "out vec4 o;\n"
    GLSL_COMMON GLSL_DEPTH
    "uniform sampler2D u_src;\n"
    "uniform vec2 u_px;\n"
    "void main() {\n"
    "    float w = depth(uv), n = 0.0;\n"
    "    vec4 s = vec4(0.0);\n"
    "    for (int y = -2; y <= 2; y++) {\n"
    "        for (int x = -2 + (y & 1); x <= 2; x += 2) {\n"
    "            vec2 v = uv + vec2(x, y) * u_px;\n"
    "            float k = exp(-abs(depth(v) - w) * 0.12) + 0.001;\n"
    "            s += texture(u_src, v) * k;\n"
    "            n += k;\n"
    "        }\n"
    "    }\n"
    "    o = s / n;\n"
    "}\n";

/* The picture with its air, light linear, and how far out of focus each pixel is. */
/* Keep battle sprites sharp in both passes. The field uses the same ID bit
 * for ordinary geometry. */
#define GLSL_FOCUS \
    "uniform usampler2D u_pid;\n" \
    "bool battleSprite(vec2 pos) {\n" \
    "    if (u_k[13].w == 0.0) return false;\n" \
    "    ivec2 size = textureSize(u_pid, 0);\n" \
    "    return texelFetch(u_pid, min(ivec2(pos * vec2(size)), size - 1), 0).r >= 128u;\n" \
    "}\n" \
    "float blurOf(float w) {\n"         /* -1 before the player .. 1 behind */ \
    "    float d = ((w > 0.0 ? w : FOCUS + 400.0) - FOCUS) / 16.0;\n" \
    "    return smoothstep(u_k[19].y, u_k[19].y + 12.0, d) - smoothstep(u_k[19].x, u_k[19].x + 7.0, -d);\n" \
    "}\n"

static const char k_fs_half[] =
    "#version 330 core\n"
    "in vec2 uv;\n"
    "out vec4 o;\n"
    GLSL_COMMON GLSL_DEPTH GLSL_FOCUS
    "uniform sampler2D u_src;\n"
    "uniform sampler2D u_air;\n"
    "uniform sampler2D u_sign;\n"
    "void main() {\n"
    "    vec4 air = texture(u_air, uv);\n"
    "    vec3 c = lin(texture(u_src, uv).rgb) * air.a + air.rgb;\n"
    /* (a sign is in focus, so it does not spread over what is round it, and is too dark to bloom) */
    "    float sign_ = texture(u_sign, uv).r;\n"
    "    c = mix(c, min(c, vec3(max(u_k[18].y - 0.15, 0.0))), sign_);\n"
    "    o = vec4(c, battleSprite(uv) ? 0.0 : blurOf(depth(uv)) * (1.0 - sign_));\n"
    "}\n";

static const char k_fs_blur[] =
    "#version 330 core\n"
    "in vec2 uv;\n"
    "out vec4 o;\n"
    "uniform sampler2D u_src;\n"
    "uniform vec2 u_px;\n"
    "uniform float u_r;\n"              /* the widest blur, in this target's pixels */
    "void main() {\n"
    "    vec4 c = texture(u_src, uv);\n"
    "    vec3 s = c.rgb;\n"
    "    float n = 1.0, near = max(-c.a, 0.0);\n"
    "    for (int i = 0; i < 28; i++) {\n"
    "        float q = sqrt((float(i) + 0.5) / 28.0), th = float(i) * 2.39996;\n"
    "        vec4 t = texture(u_src, uv + vec2(cos(th), sin(th)) * q * u_r * u_px);\n"
    /* a pixel spreads as far as it is blurred itself; one behind a sharper one does not spread over it */
    "        float reach = t.a > 0.0 ? min(t.a, max(abs(c.a), 0.0)) : -t.a;\n"
    "        float k = smoothstep(q - 0.12, q + 0.05, reach);\n"
    "        k *= 1.0 + 1.5 * max(max(t.r, max(t.g, t.b)) - 0.9, 0.0);\n"
    "        s += t.rgb * k;\n"
    "        n += k;\n"
    "        near += max(-t.a, 0.0) * step(q, -t.a) / 28.0 * 1.5;\n"
    "    }\n"
    "    o = vec4(s / n, clamp(max(near, c.a), 0.0, 1.0));\n"
    "}\n";

static const char k_fs_down[] =
    "#version 330 core\n"
    "in vec2 uv;\n"
    "out vec4 o;\n"
    "uniform sampler2D u_src;\n"
    "uniform vec2 u_px;\n"              /* the source's pixel */
    "uniform float u_cut;\n"            /* 0 or more: keep the light over it (the first step) */
    "vec3 t(float x, float y) {\n"
    "    vec3 c = texture(u_src, uv + vec2(x, y) * u_px).rgb;\n"
    "    if (u_cut >= 0.0) {\n"
    "        float m = 0.5 * max(c.r, max(c.g, c.b)) + 0.5 * dot(c, vec3(0.2126, 0.7152, 0.0722));\n"
    "        float k = clamp(m - u_cut + 0.15, 0.0, 0.3);\n"
    "        c *= max(k * k / 0.6, m - u_cut) / max(m, 0.001);\n"
    "        c = min(c, vec3(6.0));\n"
    "    }\n"
    "    return c;\n"
    "}\n"
    "void main() {\n"
    "    vec3 c = t(0.0, 0.0) * 0.125;\n"
    "    c += (t(-1.0, -1.0) + t(1.0, -1.0) + t(-1.0, 1.0) + t(1.0, 1.0)) * 0.125;\n"
    "    c += (t(-2.0, 0.0) + t(2.0, 0.0) + t(0.0, -2.0) + t(0.0, 2.0)) * 0.0625;\n"
    "    c += (t(-2.0, -2.0) + t(2.0, -2.0) + t(-2.0, 2.0) + t(2.0, 2.0)) * 0.03125;\n"
    "    o = vec4(c, 1.0);\n"
    "}\n";

static const char k_fs_up[] =
    "#version 330 core\n"
    "in vec2 uv;\n"
    "out vec4 o;\n"
    "uniform sampler2D u_src;\n"
    "uniform vec2 u_px;\n"
    "vec3 t(float x, float y) { return texture(u_src, uv + vec2(x, y) * u_px).rgb; }\n"
    "void main() {\n"
    "    vec3 c = t(0.0, 0.0) * 4.0 + (t(-1.0, 0.0) + t(1.0, 0.0) + t(0.0, -1.0) + t(0.0, 1.0)) * 2.0;\n"
    "    c += t(-1.0, -1.0) + t(1.0, -1.0) + t(-1.0, 1.0) + t(1.0, 1.0);\n"
    "    o = vec4(c / 16.0, 1.0);\n"
    "}\n";

static const char k_fs_final[] =
    "#version 330 core\n"
    "in vec2 uv;\n"
    "out vec4 o;\n"
    GLSL_COMMON GLSL_DEPTH GLSL_FOCUS
    "uniform sampler2D u_src;\n"
    "uniform sampler2D u_air;\n"
    "uniform sampler2D u_blur;\n"
    "uniform sampler2D u_bloom;\n"
    "uniform sampler2D u_sign;\n"
    "uniform int u_plain;\n"
    "void main() {\n"
    "    vec4 src = texture(u_src, uv);\n"
    "    vec3 c = lin(src.rgb);\n"
    "    if (u_plain == 0) {\n"
    "        vec4 air = texture(u_air, uv);\n"
    "        c = c * air.a + air.rgb;\n"
    "        if (u_k[18].z > 0.0 && !battleSprite(uv)) {\n"
    "            vec4 b = texture(u_blur, uv);\n"
    "            c = mix(c, b.rgb, smoothstep(0.03, 0.28, max(b.a, abs(blurOf(depth(uv))))));\n"
    "        }\n"
    "        c += texture(u_bloom, uv).rgb * u_k[18].x;\n"
    "    }\n"
    "    c *= u_k[19].w;\n"
    /* the lightest tones bend towards white instead of being cut off */
    "    vec3 over = max(c - 0.62, 0.0);\n"
    "    c = min(c, vec3(0.62)) + 0.38 * (1.0 - exp(-over / 0.38));\n"
    "    c = enc(c);\n"
    "    c = mix(vec3(luma(c)), c, u_k[20].y);\n"
    "    c = (c - 0.45) * u_k[20].x + 0.45;\n"
    /* (black stays black: the void round a room) */
    "    c = c * u_k[21].xyz + u_k[22].xyz * (1.0 - clamp(c, 0.0, 1.0)) * smoothstep(0.0, 0.10, luma(c));\n"
    "    vec2 v = (uv - 0.5) * vec2(1.05, 1.0);\n"
    "    c *= 1.0 - u_k[20].z * smoothstep(0.12, 0.62, dot(v, v) * 1.25);\n"
    "    c += (hash(gl_FragCoord.xy) - 0.5) / 255.0;\n"
    /* (where the game drew nothing the screen's own backdrop shows) */
    "    c = clamp(c, 0.0, 1.0) * clamp(src.a, 0.0, 1.0);\n"
    /* a sign stays as the game drew it */
    "    o = vec4(mix(c, src.rgb, clamp(texture(u_sign, uv).r / max(src.a, 0.001), 0.0, 1.0)), src.a);\n"
    "}\n";

typedef struct { GLuint tex, fbo; int w, h; } Rt;

/* A battle's picture lit from its depth, as k_look_glsl lights a polygon. */
static const char k_fs_light[] =
    "#version 330 core\n"
    "in vec2 uv;\n"
    "out vec4 o;\n"
    GLSL_COMMON GLSL_SUN GLSL_SHADE GLSL_DEPTH
    "uniform sampler2D u_src;\n"
    "uniform usampler2D u_pid;\n"
    "uniform sampler2D u_more;\n"      /* GlFb.sign of a battle */
    "uniform vec2 u_px;\n"             /* a pixel of the depth */
    "vec3 at(vec2 v) { return EYE + ray(v * 2.0 - 1.0) * depth(v); }\n"
    /* the sprite at distance w goes on there */
    "bool own_at(vec2 v, float w) {\n"
    "    return texelFetch(u_pid, clamp(ivec2(v / u_px), ivec2(0), textureSize(u_pid, 0) - 1), 0).r >= 128u\n"
    "        && depth(v) < w * 1.05;\n"
    "}\n"
    "void main() {\n"
    "    vec4 src = texture(u_src, uv);\n"
    /* (the depth is twice as large: this pixel's middle is the corner of four of its own) */
    "    vec2 v = (floor(uv / u_px - 0.25) + 0.5) * u_px;\n"
    "    float w = depth(v);\n"
    "    if (w <= 0.0) { o = src; return; }\n"
    "    vec3 p = at(v), view = normalize(p - EYE);\n"
    "    bool sprite = texelFetch(u_pid, ivec2(v / u_px), 0).r >= 128u;\n"
    "    vec4 more = texture(u_more, sprite ? v : uv);\n"
    /* a Pokemon or a trainer: the pixels its texels measure (a move's effect has none) */
    "    float texel = sprite && more.r > 0.0 ? 1.0 / more.r : 0.0;\n"
    "    vec3 a = at(v + vec2(u_px.x, 0.0)) - p, b = p - at(v - vec2(u_px.x, 0.0));\n"
    "    vec3 c = at(v + vec2(0.0, u_px.y)) - p, d = p - at(v - vec2(0.0, u_px.y));\n"
    "    vec3 n = cross(dot(a, a) < dot(b, b) ? a : b, dot(c, c) < dot(d, d) ? c : d);\n"
    "    n = dot(n, n) > 0.0 ? normalize(n) : vec3(0.0, 1.0, 0.0);\n"
    "    if (dot(n, view) > 0.0) { n = -n; }\n"
    /* the hour's colour, which the map's vertices carry, goes as far as the look says; the sprites have none, as the
       field's people */
    "    vec3 hour = max(u_k[12].xyz, vec3(0.2));\n"
    "    vec3 own = sprite ? src.rgb : src.rgb * mix(vec3(luma(hour)), hour, u_k[6].w) / hour;\n"
    "    vec3 base = lin(own), alb = sprite ? base : lin(src.rgb / mix(vec3(1.0), hour, 0.4));\n"
    "    vec3 amb = mix(u_k[7].xyz, u_k[6].xyz, sprite ? 0.8 : n.y * 0.5 + 0.5);\n"
    "    float facing = sprite ? 1.0 : mix(1.0, clamp(dot(n, LOOK_SUN_DIR) / max(LOOK_SUN_DIR.y, 0.25), 0.0, 1.3), u_k[5].w);\n"
    "    float seen = sun_seen(p, sprite ? vec3(0.0, 1.2, 0.0) - view * 6.0 : n * 1.2);\n"
    "    vec3 sun = SUNCOL * (sprite ? mix(seen, 1.0, 0.3) : seen), lamps = vec3(0.0);\n"
    "    for (int i = 0; i < int(u_k[11].w); i++) {\n"
    "        vec3 l = u_li[i * 2].xyz - p;\n"
    "        float r = u_li[i * 2].w, d2 = dot(l, l);\n"
    "        if (d2 >= r * r) { continue; }\n"
    "        lamps += u_li[i * 2 + 1].xyz * lamp_at(d2, r)\n"
    "               * (sprite ? 0.55 : clamp(dot(n, l / max(sqrt(d2), 1.0)) * 0.75 + 0.35, 0.0, 1.0));\n"
    "    }\n"
    "    lamps *= u_k[8].w;\n"
    "    vec3 light = base * (amb + sun * facing) + alb * lamps;\n"
    "    if (!sprite) { light += more.rgb; }\n"
    "    if (texel > 0.0 && u_k[9].z > 0.0) {\n"
    "        vec2 to = vec2(dot(LOOK_SUN_DIR, u_k[1].xyz), dot(LOOK_SUN_DIR, u_k[2].xyz));\n"
    "        light += rim_light(alb, sun, lamps, (own_at(v + vec2(sign(to.x) * texel, 0.0) * u_px, w) ? 0.0 : 0.6)\n"
    "                                          + (own_at(v + vec2(0.0, texel) * u_px, w) ? 0.0 : 1.0));\n"
    "    }\n"
    /* (so much larger than the field's people, a white Pokemon would shine like a lamp) */
    "    if (sprite) { light *= min(1.0, (u_k[18].y + 0.2) / max(max(light.r, max(light.g, light.b)), 0.001)); }\n"
    "    float fog = 1.0 - exp(-u_k[10].w * max(w - FOCUS, 0.0) / 16.0);\n"
    "    if (u_k[11].x > 0.0) {\n"
    "        vec2 q = p.xz / 88.0;\n"
    "        float bank = smoothstep(0.30, 0.75, fbm(q + vec2(TIME * 0.035, TIME * 0.012)))\n"
    "                   * (0.55 + 0.45 * noise(q * 3.0 - vec2(TIME * 0.06, 0.0)));\n"
    "        float h = max(p.y - GROUND, 0.0) / u_k[11].y;\n"
    "        fog = 1.0 - (1.0 - fog) * (1.0 - u_k[11].x * bank * exp(-h * h * 2.0));\n"
    "    }\n"
    "    fog *= smoothstep(0.0, 0.03, max(own.r, max(own.g, own.b)));\n"
    "    light = mix(light, u_k[10].xyz + lamps * 0.25, clamp(fog, 0.0, 1.0));\n"
    "    o = vec4(enc(light), src.a);\n"
    "}\n";

/* Scene depth at the size of the air: the occlusion's samples lie far apart, slow to read from the full one. */
static const char k_fs_deep[] =
    "#version 330 core\n"
    "in vec2 uv;\n"
    "out vec4 o;\n"
    "uniform sampler2D u_dep;\n"
    "void main() { o = vec4(texture(u_dep, uv).r, 0.0, 0.0, 1.0); }\n";

enum { P_SHADOW, P_AIR, P_SMOOTH, P_HALF, P_BLUR, P_DOWN, P_UP, P_FINAL, P_LIGHT, P_DEEP, P_DEPTH, P_COUNT };

/* ------------------------------------------------------------------
 * The time a frame takes on the GPU, and the size drawn for it. */

#define QUERIES 4
#define LAPSE_NS 30000000u
#define LEVELS 5
#define JUDGED 45u              /* frames behind each decision */

/* The boot loop owns the rate. Standalone renderers have no boot loop. */
extern double eidos_refresh_rate(void) __attribute__((weak));

#if defined(__wasm__)
#define LOOK_ENTRY(N) (&N)                  /* an import (plat_gl_int.h) */
#else
#define LOOK_ENTRY(N) SDL_GL_GetProcAddress(#N)
#endif

static struct {
    PFNGLGENQUERIESPROC gen;
    PFNGLDELETEQUERIESPROC del;
    PFNGLBEGINQUERYPROC begin;
    PFNGLENDQUERYPROC end;
    PFNGLGETQUERYOBJECTUIVPROC get;
    GLuint q[QUERIES];
    unsigned char sent[QUERIES], of[QUERIES], level[QUERIES];
    int at, open, asked;
} T;

/* The size of the field (0) and of a battle on its map (1): what a battle costs says nothing of the field. */
static struct LookSize {
    int slow;                   /* decisions in a row that found it slow */
    int level, top;             /* sizes of 0.75, 1, 1.25, 1.5 and 2; top: the largest not found slow */
    int w, h, hz, fixed;
    unsigned n;
    unsigned long long sum, last, wall;     /* wall, laps: the time between frames */
    unsigned laps;
} Z[2] = { { .level = 1, .top = LEVELS - 1 }, { .level = 1, .top = LEVELS - 1 } };

void eidos_look_size(int battle, int w, int h, int *sw, int *sh)
{
    static const int quarters[LEVELS] = { 3, 4, 5, 6, 8 };
    const char *asked = getenv("EIDOS_LOOK_SIZE");
    struct LookSize *z = &Z[battle != 0];
    const double rate = eidos_refresh_rate != NULL ? eidos_refresh_rate() : 0.0;
    const int hz = rate < 60.0 ? 60 : rate > 240.0 ? 240 : (int)(rate + 0.5);
    const int fixed = asked != NULL && asked[0] >= '0' && asked[0] < '0' + LEVELS;
    int level;

    if (w != z->w || h != z->h || hz != z->hz) {
        /* Discard decisions made for a different display, size or frame budget. */
        /* Small windows keep the original 2x smoothing, including on ES
         * where there may be no GPU timer to raise the starting level. */
        int start = 1;
        if (!battle && (long)w * h <= 1100000L) start = LEVELS - 1;
        if (battle && Z[0].level < 1) start = 0;
        for (int i = 0; i < QUERIES; i++) {
            if (T.of[i] == (battle != 0)) T.level[i] = LEVELS;
        }
        *z = (struct LookSize){ .level = start, .top = LEVELS - 1, .w = w, .h = h, .hz = hz };
        if ((long)w * h > 5000000L) z->top = 1;
    }
    z->fixed = fixed;
    if (fixed) z->level = asked[0] - '0';
    level = z->level;
    *sw = w * quarters[level] / 4;
    *sh = h * quarters[level] / 4;
}

void eidos_look_time(EidosGl *g, int battle, int begin)
{
    struct LookSize *z = &Z[battle != 0];
    const int level = z->level;

    /* GL_TIME_ELAPSED is not a core ES 3.0 query. */
    if (g->es) {
        return;
    }
    if (!T.asked) {
        T.asked = 1;
        T.gen = (PFNGLGENQUERIESPROC)LOOK_ENTRY(glGenQueries);
        T.del = (PFNGLDELETEQUERIESPROC)LOOK_ENTRY(glDeleteQueries);
        T.begin = (PFNGLBEGINQUERYPROC)LOOK_ENTRY(glBeginQuery);
        T.end = (PFNGLENDQUERYPROC)LOOK_ENTRY(glEndQuery);
        T.get = (PFNGLGETQUERYOBJECTUIVPROC)LOOK_ENTRY(glGetQueryObjectuiv);
        if (T.gen != NULL && T.del != NULL && T.begin != NULL && T.end != NULL && T.get != NULL) {
            T.gen(QUERIES, T.q);
        }
    }
    if (T.q[0] == 0) {
        return;
    }
    if (!begin) {
        if (T.open) {
            T.end(GL_TIME_ELAPSED);
            T.open = 0;
        }
        return;
    }
    {
        const unsigned long long now = bw_clock_ns();

        if (now - z->last < LAPSE_NS) {
            z->wall += now - z->last;
            z->laps++;
        }
        z->last = now;
    }
    T.at = (T.at + 1) % QUERIES;
    if (T.sent[T.at]) {
        GLuint done = 0, ns = 0;

        T.get(T.q[T.at], GL_QUERY_RESULT_AVAILABLE, &done);
        if (!done) {
            return;                     /* (never waits for it) */
        }
        T.get(T.q[T.at], GL_QUERY_RESULT, &ns);
        T.sent[T.at] = 0;
        struct LookSize *measured = &Z[T.of[T.at]];
        if (measured == z && T.level[T.at] == z->level) {
            z->sum += ns;
            z->n++;
        }
        if (z->n == JUDGED) {
            const unsigned long long mean = z->sum / JUDGED, lap = z->laps > JUDGED / 2u ? z->wall / z->laps : 0u;
            const unsigned long long budget = 1000000000ull / (unsigned)z->hz;
            /* The GPU timer covers only 3D. A 125% scene has 56% more
             * pixels, so try it when native drawing leaves headroom.
             * Allow a 10% margin on the whole frame before stepping down. */
            const int late = lap > budget * 11 / 10;
            const unsigned long long quick_ns = z->hz <= 60 ? 4500000u
                : z->level == 1 ? budget * 55 / 100 : budget * 27 / 100;
            /* Reduce supersampling first. Keep native detail on fast displays
             * unless the GPU is also struggling to deliver 60 pictures/s. */
            const int slow = z->level > 1 && z->hz > 60
                ? mean > budget * 3 / 4 || (mean > budget * 4 / 10 && late)
                : mean > 12500000u || (mean > 7000000u && lap > 17500000u);
            const int quick = mean < quick_ns && !late;

            if (getenv("EIDOS_LOOK_LOG") != NULL) {
                fprintf(stderr, "eidos: look: %s%.2f ms on the GPU, a frame each %.2f ms, size %d of 0..4, %dx%d at %d Hz\n",
                        battle ? "battle, " : "", (double)mean / 1e6, (double)lap / 1e6, z->level, z->w, z->h, z->hz);
            }
            z->slow = !z->fixed && z->level > 0 && slow ? z->slow + 1 : 0;
            if (z->slow == 2 && z->level > 0) {     /* (once may be a passing load) */
                z->top = --z->level;
                z->slow = 0;
            } else if (!z->fixed && quick && z->level < z->top) {
                z->level++;
            }
            z->n = 0;
            z->sum = 0;
            z->wall = 0;
            z->laps = 0;
        }
    }
    T.begin(GL_TIME_ELAPSED, T.q[T.at]);
    T.sent[T.at] = 1;
    T.of[T.at] = battle != 0;
    T.level[T.at] = (unsigned char)level;
    T.open = 1;
}

static struct {
    int state;                  /* 0 not asked, 1 ready, -1 cannot */
    GLuint prog[P_COUNT];
    GLint u_k[P_COUNT], u_li[P_COUNT], u_px[P_COUNT];
    GLint sh_wrap, sh_tex, dp_wrap, dp_tex, blur_r, down_cut, final_plain;
    GLuint shadow_tex, shadow_fbo, noise;
    unsigned shadow_serial;
    int shadow_ok;
    GLuint vao;
    Rt deep;                    /* scene depth at the size of the air (32 bits) */
    Rt lit, none;               /* a battle: its picture with the light; no sign anywhere */
    float battle_sun[3][4];     /* ... the sun its shadow map was made for, and the scene */
    unsigned battle_gen;
    Rt air, smooth, half, blur, bloom[BLOOM_STEPS];
    float k[K_VECS][4];
    unsigned k_serial;
} S;

/* ------------------------------------------------------------------ */

static void sampler(EidosGl *g, GLuint prog, const char *name, int unit)
{
    const GLint at = g->glGetUniformLocation(prog, name);

    if (at >= 0) {
        g->glUniform1i(at, unit);
    }
}

static void look_params(GLint filter)
{
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, filter);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, filter);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
}

static int rt_of(EidosGl *g, Rt *r, int w, int h, int deep)
{
    w = w < 1 ? 1 : w;
    h = h < 1 ? 1 : h;
    if (r->tex != 0 && r->w == w && r->h == h) {
        return 1;
    }
    if (r->tex == 0) {
        glGenTextures(1, &r->tex);
        g->glGenFramebuffers(1, &r->fbo);
    }
    /* Allocate on the source unit, rebound before each pass. Otherwise
     * the first allocation or a resize can replace the battle ID or glow
     * texture on units 8 and 7. */
    g->glActiveTexture(GL_TEXTURE0);
    glBindTexture(GL_TEXTURE_2D, r->tex);
    if (deep) {
        glTexImage2D(GL_TEXTURE_2D, 0, GL_R32F, w, h, 0, GL_RED, GL_FLOAT, NULL);
    } else {
        glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA16F, w, h, 0, GL_RGBA, GL_HALF_FLOAT, NULL);
    }
    look_params(deep ? GL_NEAREST : GL_LINEAR);
    g->glBindFramebuffer(GL_FRAMEBUFFER, r->fbo);
    g->glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, r->tex, 0);
    if (g->glCheckFramebufferStatus(GL_FRAMEBUFFER) != GL_FRAMEBUFFER_COMPLETE) {
        r->w = 0;
        return 0;
    }
    r->w = w;
    r->h = h;
    return 1;
}

static int rt(EidosGl *g, Rt *r, int w, int h)
{
    return rt_of(g, r, w, h, 0);
}

int eidos_look_ready(EidosGl *g)
{
    static const char *const fs[P_COUNT] = { k_fs_shadow, k_fs_air, k_fs_smooth, k_fs_half, k_fs_blur, k_fs_down,
                                             k_fs_up, k_fs_final, k_fs_light, k_fs_deep, k_fs_depth };
    static const char *const names[] = { "u_src", "u_dep", "u_air", "u_blur", "u_bloom", "u_shadow", "u_texture", "u_noise", "u_sign", "u_pid", "u_more" };
    static const int units[] = { 0, 1, 2, 3, 4, 5, 0, 6, 7, 8, 7 };
    unsigned i, j;

    if (S.state != 0) {
        return S.state > 0;
    }
    S.state = -1;
    if (g->es) {
        const char *enabled = getenv("EIDOS_LOOK_ES");

        if (enabled == NULL || enabled[0] != '1') {
            return 0;
        }
    }
    for (i = 0; i < P_COUNT; i++) {
        S.prog[i] = eidos_gl_compile_program(g, i == P_SHADOW ? k_vs_shadow : i == P_DEPTH ? k_vs_depth : k_vs_quad, fs[i]);
        if (S.prog[i] == 0) {
            return 0;
        }
        g->glUseProgram(S.prog[i]);
        for (j = 0; j < sizeof names / sizeof names[0]; j++) {
            sampler(g, S.prog[i], names[j], units[j]);
        }
        S.u_k[i] = g->glGetUniformLocation(S.prog[i], "u_k");
        S.u_li[i] = g->glGetUniformLocation(S.prog[i], "u_li");
        S.u_px[i] = g->glGetUniformLocation(S.prog[i], "u_px");
    }
    S.sh_wrap = g->glGetUniformLocation(S.prog[P_SHADOW], "u_wrap");
    S.sh_tex = g->glGetUniformLocation(S.prog[P_SHADOW], "u_tex");
    S.dp_wrap = g->glGetUniformLocation(S.prog[P_DEPTH], "u_wrap");
    S.dp_tex = g->glGetUniformLocation(S.prog[P_DEPTH], "u_tex");
    S.blur_r = g->glGetUniformLocation(S.prog[P_BLUR], "u_r");
    S.down_cut = g->glGetUniformLocation(S.prog[P_DOWN], "u_cut");
    S.final_plain = g->glGetUniformLocation(S.prog[P_FINAL], "u_plain");
    g->glUseProgram(0);
    g->glGenVertexArrays(1, &S.vao);
    {
        static unsigned char random[256 * 256];
        unsigned r = 2463534242u;

        for (i = 0; i < sizeof random; i++) {
            r ^= r << 13;
            r ^= r >> 17;
            r ^= r << 5;
            random[i] = (unsigned char)(r >> 11);
        }
        glGenTextures(1, &S.noise);
        glBindTexture(GL_TEXTURE_2D, S.noise);
        glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
        glTexImage2D(GL_TEXTURE_2D, 0, GL_R8, 256, 256, 0, GL_RED, GL_UNSIGNED_BYTE, random);
        glPixelStorei(GL_UNPACK_ALIGNMENT, 4);
        look_params(GL_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_REPEAT);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_REPEAT);
    }
    glGenTextures(1, &S.shadow_tex);
    glBindTexture(GL_TEXTURE_2D, S.shadow_tex);
    glTexImage2D(GL_TEXTURE_2D, 0, GL_DEPTH_COMPONENT24, SHADOW_SIZE, SHADOW_SIZE, 0, GL_DEPTH_COMPONENT,
                 GL_UNSIGNED_INT, NULL);
    look_params(GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_COMPARE_MODE, GL_COMPARE_REF_TO_TEXTURE);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_COMPARE_FUNC, GL_LEQUAL);
    g->glGenFramebuffers(1, &S.shadow_fbo);
    g->glBindFramebuffer(GL_FRAMEBUFFER, S.shadow_fbo);
    g->glFramebufferTexture2D(GL_FRAMEBUFFER, GL_DEPTH_ATTACHMENT, GL_TEXTURE_2D, S.shadow_tex, 0);
    {
        static const GLenum none[1] = { GL_NONE };

        g->glDrawBuffers(1, none);
        glReadBuffer(GL_NONE);
    }
    S.shadow_ok = g->glCheckFramebufferStatus(GL_FRAMEBUFFER) == GL_FRAMEBUFFER_COMPLETE;
    if (!S.shadow_ok || !rt(g, &S.air, 16, 16)) {
        g->glBindFramebuffer(GL_FRAMEBUFFER, 0);
        fprintf(stderr, "eidos: look: this GPU has no float targets; the field keeps its own light\n");
        return 0;
    }
    g->glBindFramebuffer(GL_FRAMEBUFFER, 0);
    S.shadow_serial = 0;
    S.state = glGetError() == GL_NO_ERROR ? 1 : -1;
    return S.state > 0;
}

void eidos_look_destroy(EidosGl *g)
{
    unsigned i;
    Rt *all[7 + BLOOM_STEPS] = { &S.air, &S.smooth, &S.half, &S.blur, &S.lit, &S.none, &S.deep };

    for (i = 0; i < BLOOM_STEPS; i++) {
        all[7 + i] = &S.bloom[i];
    }
    for (i = 0; i < 7 + BLOOM_STEPS; i++) {
        if (all[i]->tex != 0) {
            glDeleteTextures(1, &all[i]->tex);
            g->glDeleteFramebuffers(1, &all[i]->fbo);
        }
    }
    for (i = 0; i < P_COUNT; i++) {
        if (S.prog[i] != 0) {
            g->glDeleteProgram(S.prog[i]);
        }
    }
    if (S.shadow_tex != 0) {
        glDeleteTextures(1, &S.shadow_tex);
        g->glDeleteFramebuffers(1, &S.shadow_fbo);
        glDeleteTextures(1, &S.noise);
    }
    if (S.vao != 0) {
        g->glDeleteVertexArrays(1, &S.vao);
    }
    memset(&S, 0, sizeof S);
    if (T.q[0] != 0) {
        T.del(QUERIES, T.q);
    }
    memset(&T, 0, sizeof T);
    memset(Z, 0, sizeof Z);
    Z[0].level = Z[1].level = 1;
    Z[0].top = Z[1].top = LEVELS - 1;
}

const char *eidos_look_vertex(void)
{
    return k_vs_look;
}

/* `fs` with `part` put before its main(), and `say` after its version line. */
static const char *with_part(char *text, size_t cap, const char *fs, const char *say, const char *part)
{
    const char *body = strchr(fs, '\n') + 1, *head = strstr(fs, "void main() {");
    int n;

    if (head == NULL) {
        return NULL;
    }
    n = snprintf(text, cap, "%.*s%s%.*s%s%s", (int)(body - fs), fs, say, (int)(head - body), body, part, head);
    return n > 0 && n < (int)cap ? text : NULL;
}

const char *eidos_look_fragment(const char *fs3)
{
    static char text[40000];

    return with_part(text, sizeof text, fs3, "#define OWN_DEPTH_ONLY 1\n#define LOOK 1\n", k_look_glsl);
}

const char *eidos_look_map_fragment(const char *fsb)
{
    static char text[40000];

    return with_part(text, sizeof text, fsb, "#define LOOK 1\n", k_map_glsl);
}

/* ------------------------------------------------------------------ */

static float dot3(const float *a, const float *b)
{
    return a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
}

static int backdrop(const G3dSnapTex *tex)
{
    return (tex->content & ~255ull) == G3D_MARGIN_TEXTURE;
}

/* The numbers of the frame as the programs read them (GLSL_COMMON's names). */
static void pack(const G3dSnapshot *s)
{
    const G3dLook *l = &s->look;
    const LookParams *p = &l->p;
    float (*k)[4] = S.k, off[3], u[3], v[3], len, cu, cv;
    const float texel = 2.0f * SHADOW_REACH / (float)SHADOW_SIZE;
    int i;

    memset(k, 0, sizeof S.k);
#define V(row, a, b) (k[row][0] = (a)[0], k[row][1] = (a)[1], k[row][2] = (a)[2], k[row][3] = (b))
#define F(row, a, b, c, d) (k[row][0] = (a), k[row][1] = (b), k[row][2] = (c), k[row][3] = (d))
    V(0, l->eye, l->px);
    V(1, l->right, l->py);
    V(2, l->up, l->sx);
    V(3, l->fwd, l->time);
    V(4, p->sunDir, p->shadow[0]);
    V(5, p->sunColor, p->relief[0]);
    V(6, p->skyColor, p->tint[0]);
    V(7, p->groundColor, p->cookie[0]);
    F(8, p->cookieSize[0] > 1.0f ? p->cookieSize[0] : 1.0f, p->cookieSpeed[0], p->cookieLeaves[0], p->lamps[0]);
    F(9, p->glow[0], p->halo[0], p->rim[0], p->water[0]);
    V(10, p->fogColor, p->fogDensity[0]);
    for (i = 0; i < 3; i++) {
        off[i] = l->target[i] - l->eye[i];
    }
    F(11, p->mist[0], p->mistHeight[0] > 1.0f ? p->mistHeight[0] : 1.0f, dot3(off, l->fwd), (float)l->n_lights);
    V(12, l->light, p->shadowSoft[0]);
    F(13, l->target[1], p->shadow[0] > 0.0f && l->p.sunDir[1] > 0.05f ? 1.0f : 0.0f, 0.5f / SHADOW_REACH, (float)l->battle);
    F(18, p->bloom[0], p->bloomThreshold[0], p->focusBlur[0], p->shafts[0]);
    F(19, p->focusNear[0], p->focusFar[0], p->occlusion[0], p->exposure[0]);
    F(20, p->contrast[0], p->saturation[0], p->vignette[0], l->znear);
    V(21, p->gain, l->zfar);
    V(22, p->lift, 0.0f);
    F(17, p->room[0], p->room[1], p->room[2], p->room[3]);
    F(23, p->ceiling[0], p->beams[0], p->beamAt[0], p->beamStep[0] > 4.0f ? p->beamStep[0] : 4.0f);
    if (s->n_tex && backdrop(&s->tex[s->n_tex - 1]))
        k[22][3] = 1.0f;
    /* the sun's own view: across, up, and towards it; moved by whole texels, so the edges do not crawl */
    u[0] = p->sunDir[2];
    u[1] = 0.0f;
    u[2] = -p->sunDir[0];
    len = sqrtf(dot3(u, u));
    for (i = 0; i < 3; i++) {
        u[i] = len > 1e-4f ? u[i] / len : (i == 0 ? 1.0f : 0.0f);
    }
    v[0] = p->sunDir[1] * u[2] - p->sunDir[2] * u[1];
    v[1] = p->sunDir[2] * u[0] - p->sunDir[0] * u[2];
    v[2] = p->sunDir[0] * u[1] - p->sunDir[1] * u[0];
    /* (a battle's stays where it is while the camera moves) */
    cu = floorf((dot3(l->target, u) + (l->battle ? 0.0f : 40.0f * dot3(l->fwd, u))) / texel) * texel;
    cv = floorf((dot3(l->target, v) + (l->battle ? 0.0f : 40.0f * dot3(l->fwd, v))) / texel) * texel;
    for (i = 0; i < 3; i++) {
        k[14][i] = u[i] * 0.5f / SHADOW_REACH;
        k[15][i] = v[i] * 0.5f / SHADOW_REACH;
        k[16][i] = -p->sunDir[i] / 1600.0f;
    }
    k[14][3] = 0.5f - cu * 0.5f / SHADOW_REACH;
    k[15][3] = 0.5f - cv * 0.5f / SHADOW_REACH;
    k[16][3] = 0.5f + dot3(l->target, p->sunDir) / 1600.0f;
#undef V
#undef F
}

static void numbers(EidosGl *g, GLint at_k, GLint at_li, const G3dSnapshot *s)
{
    if (at_k >= 0) {
        g->glUniform4fv(at_k, K_VECS, &S.k[0][0]);
    }
    if (at_li >= 0 && s->look.n_lights > 0) {
        /* (a LookLight is the two vectors the programs read) */
        g->glUniform4fv(at_li, (GLsizei)(s->look.n_lights * 2u), (const GLfloat *)s->look.lights);
    }
}

void eidos_look_uniforms(EidosGl *g, GLuint prog, const G3dSnapshot *s)
{
    numbers(g, g->glGetUniformLocation(prog, "u_k"), g->glGetUniformLocation(prog, "u_li"), s);
    if (s->look.n_glows > 0) {
        g->glUniform4fv(g->glGetUniformLocation(prog, "u_gl"), (GLsizei)(s->look.n_glows * 2u),
                        (const GLfloat *)s->look.glows);
    }
    sampler(g, prog, "u_shadow", 5);
    sampler(g, prog, "u_noise", 6);
    g->glActiveTexture((GLenum)(GL_TEXTURE0 + 6));
    glBindTexture(GL_TEXTURE_2D, S.noise);
    g->glActiveTexture(GL_TEXTURE5);
    glBindTexture(GL_TEXTURE_2D, S.shadow_tex);
    g->glActiveTexture(GL_TEXTURE0);
}

/* The sun and the camera both draw depth alone. Contiguous opaque
 * polygons with the same culling can share a draw, even when their
 * textures, colours and IDs differ. Keep the gaps and all cut-outs. */
static void draw_depth(EidosGl *g, const G3dSnapshot *s, int shadow)
{
    const GLint u_tex = shadow ? S.sh_tex : S.dp_tex, u_wrap = shadow ? S.sh_wrap : S.dp_wrap;
    int slot = -1, wrap = -1, tex = -1, cull = -1;
    unsigned first = 0, count = 0;
    GpuRuns runs;
    int kind;

    g->glActiveTexture(GL_TEXTURE0);
    gpu_runs_begin(&runs, s, 0, NULL, 0);
    while ((kind = gpu_runs_next(&runs)) != GPU_RUNS_END) {
        const GpuRun *d = &runs.run;
        if (kind != GPU_RUNS_DRAW || d->a5 < 31) continue;
        const G3dSnapTex *pic = d->textured ? &s->tex[d->slot] : NULL;
        if (shadow ? pic && backdrop(pic) : d->deq || (!d->front && !d->back) || (pic && pic->cap)) {
            continue;
        }
        const int test = pic && !pic->opaque;
        const int face = shadow || (d->front && d->back) ? 0 : d->front ? GL_BACK : GL_FRONT;
        if (first + count == runs.first && cull == face && test == tex
            && (!test || (slot == d->slot && wrap == d->wrap))) {
            count += runs.verts;
            continue;
        }
        if (count) glDrawArrays(GL_TRIANGLES, (GLint)first, (GLsizei)count);
        first = runs.first;
        count = runs.verts;
        if (tex != test) {
            g->glUniform1i(u_tex, test);
            tex = test;
        }
        if (test && slot != d->slot) {
            glBindTexture(GL_TEXTURE_2D, g->gtex[d->slot]);
            slot = d->slot;
        }
        if (test && wrap != d->wrap) {
            wrap = d->wrap;
            g->glUniform4i(u_wrap, wrap & 1, (wrap >> 1) & 1, (wrap >> 2) & 1, (wrap >> 3) & 1);
        }
        if (cull != face) {
            if (!face) {
                glDisable(GL_CULL_FACE);
            } else {
                if (cull <= 0) glEnable(GL_CULL_FACE);
                glCullFace((GLenum)face);
            }
            cull = face;
        }
    }
    if (count) glDrawArrays(GL_TRIANGLES, (GLint)first, (GLsizei)count);
}

void eidos_look_shadows(EidosGl *g, const G3dSnapshot *s)
{
    pack(s);
    if (S.k[13][1] < 0.5f || (S.shadow_serial == s->serial && s->serial != 0)) {
        return;
    }
    S.shadow_serial = s->serial;
    S.battle_gen = 0;
    g->glBindFramebuffer(GL_FRAMEBUFFER, S.shadow_fbo);
    glViewport(0, 0, SHADOW_SIZE, SHADOW_SIZE);
    glDisable(GL_BLEND);
    glDisable(GL_STENCIL_TEST);
    glDisable(GL_CULL_FACE);
    glEnable(GL_DEPTH_TEST);
    glDepthMask(GL_TRUE);
    glDepthFunc(GL_LESS);
    glClearDepth(1.0);
    glClear(GL_DEPTH_BUFFER_BIT);
    g->glUseProgram(S.prog[P_SHADOW]);
    numbers(g, S.u_k[P_SHADOW], -1, s);
    draw_depth(g, s, 1);
}

void eidos_look_depth(EidosGl *g, const G3dSnapshot *s)
{
    glColorMask(GL_FALSE, GL_FALSE, GL_FALSE, GL_FALSE);
    glDisable(GL_BLEND);
    glDisable(GL_STENCIL_TEST);
    glEnable(GL_DEPTH_TEST);
    glDepthMask(GL_TRUE);
    glDepthFunc(GL_LESS);
    glCullFace(GL_BACK);
    /* a little behind the polygon itself: it passes the game's own "nearer" test when it is lit, and of two at one
     * depth the first drawn still stays */
    glEnable(GL_POLYGON_OFFSET_FILL);
    glPolygonOffset(1.0f, 4.0f);
    g->glUseProgram(S.prog[P_DEPTH]);
    draw_depth(g, s, 0);
    glDisable(GL_CULL_FACE);
    glCullFace(GL_BACK);
    glDisable(GL_POLYGON_OFFSET_FILL);
    glColorMask(GL_TRUE, GL_TRUE, GL_TRUE, GL_TRUE);
}

int eidos_look_battle_shadow(EidosGl *g, const G3dSnapshot *s, float rows[3][4])
{
    unsigned i, j, c;

    pack(s);
    if (S.k[13][1] < 0.5f || (S.battle_gen == s->backdrop.scene_gen && memcmp(S.battle_sun, S.k[14], sizeof S.battle_sun) == 0)) {
        return 0;
    }
    S.battle_gen = s->backdrop.scene_gen;
    memcpy(S.battle_sun, S.k[14], sizeof S.battle_sun);
    S.shadow_serial = 0;
    for (i = 0; i < 3; i++) {
        for (j = 0; j < 4; j++) {
            rows[i][j] = j == 3 ? S.k[14 + i][3] : 0.0f;
            for (c = 0; c < 3; c++) {
                rows[i][j] += S.k[14 + i][c] * s->look.to_map[c][j];
            }
            rows[i][j] = rows[i][j] * 2.0f - (j == 3 ? 1.0f : 0.0f);
        }
    }
    g->glBindFramebuffer(GL_FRAMEBUFFER, S.shadow_fbo);
    glViewport(0, 0, SHADOW_SIZE, SHADOW_SIZE);
    glDisable(GL_BLEND);
    glDisable(GL_STENCIL_TEST);
    glDisable(GL_CULL_FACE);
    glEnable(GL_DEPTH_TEST);
    glDepthMask(GL_TRUE);
    glDepthFunc(GL_LESS);
    glClearDepth(1.0);
    glClear(GL_DEPTH_BUFFER_BIT);
    return 1;
}

static void bind(EidosGl *g, int unit, GLuint tex)
{
    g->glActiveTexture((GLenum)(GL_TEXTURE0 + unit));
    glBindTexture(GL_TEXTURE_2D, tex);
}

/* One pass over a whole target. */
static void pass(EidosGl *g, int prog, GLuint fbo, int w, int h, float px, float py, const G3dSnapshot *s)
{
    g->glBindFramebuffer(GL_FRAMEBUFFER, fbo);
    glViewport(0, 0, w, h);
    g->glUseProgram(S.prog[prog]);
    numbers(g, S.u_k[prog], S.u_li[prog], s);
    if (S.u_px[prog] >= 0) {
        g->glUniform2f(S.u_px[prog], px, py);
    }
    glDrawArrays(GL_TRIANGLES, 0, 3);
}

void eidos_look_finish(EidosGl *g, const GlFb *src, GlFb *dst, int w, int h, const G3dSnapshot *s, int plain)
{
    static const GLenum one[1] = { GL_COLOR_ATTACHMENT0 };
    const int battle = s->look.battle != 0;
    /* (a battle drawn smaller than it is shown is lit at that size: the depth has no more in it) */
    const int lw = src->w < w ? src->w : w, lh = src->h < h ? src->h : h;
    /* The soft passes gain no detail from a target larger than the scene.
     * Keep the final composite and the UI at the full display resolution. */
    const int hw = (lw + 1) / 2, hh = (lh + 1) / 2;
    const int part = 4, aw = (lw + part - 1) / part, ah = (lh + part - 1) / part;
    GLuint color = src->color, sign = src->sign;
    int i, steps = 0;

    pack(s);
    glDisable(GL_BLEND);
    glDisable(GL_DEPTH_TEST);
    glDisable(GL_STENCIL_TEST);
    glDisable(GL_CULL_FACE);
    glDisable(GL_SCISSOR_TEST);
    glColorMask(GL_TRUE, GL_TRUE, GL_TRUE, GL_TRUE);
    g->glBindVertexArray(S.vao);
    bind(g, 8, src->pid);
    if (battle) {
        if (!rt(g, &S.lit, lw, lh) || !rt(g, &S.none, 1, 1)) {
            plain = 1;
        } else {
            static const GLfloat zero[4] = { 0.0f, 0.0f, 0.0f, 0.0f };

            g->glBindFramebuffer(GL_FRAMEBUFFER, S.none.fbo);
            g->glClearBufferfv(GL_COLOR, 0, zero);
            bind(g, 6, S.noise);
            bind(g, 5, S.shadow_tex);
            bind(g, 7, src->sign);
            bind(g, 1, src->depth);
            bind(g, 0, src->color);
            pass(g, P_LIGHT, S.lit.fbo, lw, lh, 1.0f / (float)src->w, 1.0f / (float)src->h, s);
            color = S.lit.tex;
        }
        sign = S.none.tex;
    }
    bind(g, 7, sign);
    if (!plain && rt(g, &S.air, aw, ah) && rt(g, &S.smooth, aw, ah) && rt(g, &S.half, hw, hh) && rt(g, &S.blur, aw, ah)) {
        int bw = hw, bh = hh;

        bind(g, 6, S.noise);
        bind(g, 5, S.shadow_tex);
        bind(g, 1, src->depth);
        /* R32F need not be renderable on ES. Sample the scene depth directly there. */
        if (!g->es && rt_of(g, &S.deep, aw, ah, 1)) {
            bind(g, 1, src->depth);
            pass(g, P_DEEP, S.deep.fbo, aw, ah, 0.0f, 0.0f, s);
            bind(g, 1, S.deep.tex);
        }
        bind(g, 0, color);
        pass(g, P_AIR, S.air.fbo, aw, ah, 1.0f / (float)aw, 1.0f / (float)ah, s);
        bind(g, 0, S.air.tex);
        pass(g, P_SMOOTH, S.smooth.fbo, aw, ah, 1.0f / (float)aw, 1.0f / (float)ah, s);
        bind(g, 1, src->depth);
        bind(g, 2, S.smooth.tex);
        bind(g, 0, color);
        pass(g, P_HALF, S.half.fbo, hw, hh, 0.0f, 0.0f, s);
        if (s->look.p.focusBlur[0] > 0.0f) {
            bind(g, 0, S.half.tex);
            g->glUseProgram(S.prog[P_BLUR]);
            g->glUniform1f(S.blur_r, s->look.p.focusBlur[0] * 0.001f * (float)hh);
            pass(g, P_BLUR, S.blur.fbo, aw, ah, 1.0f / (float)hw, 1.0f / (float)hh, s);
        }
        for (i = 0; i < BLOOM_STEPS && bw > 8 && bh > 8; i++) {
            const Rt *from = i == 0 ? &S.half : &S.bloom[i - 1];

            bw = (bw + 1) / 2;
            bh = (bh + 1) / 2;
            if (!rt(g, &S.bloom[i], bw, bh)) {
                break;
            }
            bind(g, 0, from->tex);
            g->glUseProgram(S.prog[P_DOWN]);
            g->glUniform1f(S.down_cut, i == 0 ? s->look.p.bloomThreshold[0] : -1.0f);
            pass(g, P_DOWN, S.bloom[i].fbo, bw, bh, 1.0f / (float)from->w, 1.0f / (float)from->h, s);
            steps++;
        }
        /* each smaller picture spread over the next larger one */
        glEnable(GL_BLEND);
        g->glBlendFuncSeparate(GL_ONE, GL_ONE, GL_ONE, GL_ONE);
        for (i = steps - 1; i > 0; i--) {
            bind(g, 0, S.bloom[i].tex);
            pass(g, P_UP, S.bloom[i - 1].fbo, S.bloom[i - 1].w, S.bloom[i - 1].h, 1.0f / (float)S.bloom[i].w,
                 1.0f / (float)S.bloom[i].h, s);
        }
        glDisable(GL_BLEND);
        bind(g, 3, S.blur.tex);
        bind(g, 4, S.bloom[0].tex);
    } else {
        plain = 1;
    }
    bind(g, 1, src->depth);
    bind(g, 0, color);
    g->glUseProgram(S.prog[P_FINAL]);
    g->glUniform1i(S.final_plain, plain);
    /* (dst can be src: the pass writes the second colour, which then becomes the first) */
    g->glBindFramebuffer(GL_FRAMEBUFFER, dst->post_fbo);
    g->glDrawBuffers(1, one);
    pass(g, P_FINAL, dst->post_fbo, w, h, 0.0f, 0.0f, s);
    for (i = 8; i >= 0; i--) {
        bind(g, i, 0);
    }
    g->glBindFramebuffer(GL_FRAMEBUFFER, 0);
}

#endif /* !__vita__ */
