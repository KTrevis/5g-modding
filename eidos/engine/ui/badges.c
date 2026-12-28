/* Flat-shaded, depth-tested regional meshes packed by maps/badges.py. */
#include <math.h>
#include <stdio.h>
#include <string.h>
#include "ui.h"
#include "port.h"
#include "badges.h"
#include "badge_mesh.h"
#include "region_assets.h"
#include "item_show.h"
#include "../../sdk/lua/reward.h"

extern const char *bw_region_badge_key(void) __attribute__((weak));
extern const BwReward *bw_active_badge(u32 *) __attribute__((weak));

enum { SIDE = 128, ICON = 24 };
static BwBadgeFace faces[BW_BADGE_FACES];
static u32 first[BW_REGION_BADGES+1];
static UiImage icons[BW_REGION_BADGES][2];
static u8 pixels[BW_REGION_BADGES][2][ICON*ICON*4];

static void render(int slot, int n, float angle, float tilt, u8 *out)
{
    static float depth[SIDE*SIDE];
    bw_badge_raster(faces+first[slot], first[slot+1]-first[slot], n, n*.47f, 0, 0, angle, tilt, out, depth);
}

/* Portraits share the game's indexed 64x64 face textures. The inner
 * 48 pixels are visible on the model. Fit that square above each badge. */
enum { PORTRAIT = 30 };
typedef struct {
    UiImage images[BW_REGION_BADGES][2];
    u8 heads[BW_REGION_BADGES][2][PORTRAIT*PORTRAIT*4];
} PortraitSet;
static PortraitSet native_faces, regional_faces;

static void decode_faces(PortraitSet *set, const u8 *data)
{
    if (!data) {
        memset(set->images, 0, sizeof set->images);
        return;
    }
    for (int i = 0; i < BW_REGION_BADGES; ++i) {
        const u8 *palette = data + BW_LEADER_IMAGES + i*BW_LEADER_PALETTE;
        for (int y = 0; y < PORTRAIT; ++y) {
            for (int x = 0; x < PORTRAIT; ++x) {
                int u = 8 + (2*x+1)*24/PORTRAIT, v = 8 + (2*y+1)*24/PORTRAIT;
                int index = (data[i*BW_LEADER_TEXTURE + v*32 + u/2] >> (4*(u&1))) & 15;
                int rgb = palette[2*index] | (palette[2*index+1] << 8);
                u8 *color = set->heads[i][1] + (y*PORTRAIT + x)*4;
                u8 *gray = set->heads[i][0] + (y*PORTRAIT + x)*4;
                for (int k = 0; k < 3; ++k) color[k] = ((rgb >> (k*5)) & 31)*255/31;
                gray[0] = gray[1] = gray[2] = (color[0] + 2*color[1] + color[2])/4;
                color[3] = index ? 255 : 0;
                gray[3] = index ? 185 : 0;
            }
        }
        for (int k = 0; k < 2; ++k)
            set->images[i][k] = (UiImage){PORTRAIT, PORTRAIT, set->heads[i][k]};
    }
}

void ui_native_portraits(const u8 *model, u32 length)
{
    decode_faces(&native_faces, bw_region_model_faces(model, length));
}

const UiImage *ui_case_portrait(const char *key, int slot, int earned)
{
    if ((unsigned)slot >= BW_REGION_BADGES) return NULL;
    const PortraitSet *set = key ? &regional_faces : &native_faces;
    const UiImage *im = &set->images[slot][!!earned];
    return im->rgba ? im : NULL;
}

static int load(const char *key)
{
    if (!bw_badge_load(key, faces, first)) return 0;
    u8 data[BW_LEADER_BYTES];
    u8 holes[BW_REGION_BADGES][ICON*ICON*4];
    int custom = bw_region_load_asset(key, "holes", &holes[0][0], sizeof holes);
    decode_faces(&regional_faces, bw_region_load_faces(key, data) ? data : NULL);
    for (int i=0;i<BW_REGION_BADGES;++i) {
        render(i,ICON,0,0,pixels[i][1]);
        if (custom) memcpy(pixels[i][0],holes[i],sizeof holes[i]);
        else for (int j=0;j<ICON*ICON;++j) {
            u8 *p=pixels[i][0]+j*4;
            p[0]=16; p[1]=64; p[2]=50; p[3]=pixels[i][1][j*4+3];
        }
        for (int k=0;k<2;++k) icons[i][k]=(UiImage){ICON,ICON,pixels[i][k]};
    }
    return 1;
}

const UiImage *ui_region_badge(int slot, int earned)
{
    return ui_case_badge(bw_region_badge_key ? bw_region_badge_key() : NULL, slot, earned);
}

const UiImage *ui_case_badge(const char *key, int slot, int earned)
{
    static char loaded[24];
    static u32 generation;
    static int valid;
    if (!key || (unsigned)slot>=BW_REGION_BADGES) return NULL;
    if (generation!=bw_data_generation() || strcmp(loaded,key)) {
        generation=bw_data_generation();
        snprintf(loaded,sizeof loaded,"%s",key);
        valid=load(key);
    }
    return valid ? &icons[slot][!!earned] : NULL;
}

int ui_badge_spin(EidosUiCtx *c, const UiImage *icon, float frame, int cx, int cy, int size)
{
    static u8 rgba[SIDE*SIDE*4];
    for (int i=0;i<BW_REGION_BADGES;++i) {
        if (icon!=&icons[i][1]) continue;
        if (size>SIDE) size=SIDE;
        if (size<1) return 1;
        float phase=(frame-8.f)*.06283185f;
        render(i,size,1.12f*sinf(phase),.15f*sinf(2*phase),rgba);
        UiImage im={size,size,rgba};
        ui_image(c,cx-size/2,cy-size/2,&im,1);
        return 1;
    }
    return 0;
}

/* Reuse the showcase on the upper screen of the two-screen layout. */
const u8 *ui_badge_screen(void)
{
    static u8 rgba[256*192*4];
    u32 frame;
    const BwReward *r=bw_active_badge ? bw_active_badge(&frame) : NULL;
    if (!r) return NULL;
    EidosUiCanvas canvas={256,192,1,rgba,0};
    EidosUiCtx c={.canvas=&canvas,.clip={0,0,256,192},.bar_top=-1};
    ui_fill(&c,0,0,256,192,0x03140Fu,255);
    int w=item_card_width(r->title,r->subtitle);
    item_show_draw(&c,frame>146?146:frame,frame,128,96,(256-w)/2,146,w,
                   ui_region_badge(r->id,1),r->title,r->subtitle);
    return rgba;
}
