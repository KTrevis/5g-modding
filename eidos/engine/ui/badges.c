/* Flat-shaded, depth-tested regional meshes packed by maps/badges.py. */
#include <math.h>
#include <stdio.h>
#include <string.h>
#include "ui.h"
#include "port.h"
#include "badges.h"
#include "region_assets.h"
#include "item_show.h"
#include "../../sdk/lua/reward.h"

extern const char *bw_region_badge_key(void) __attribute__((weak));
extern const BwReward *bw_active_badge(u32 *) __attribute__((weak));

typedef struct { s16 xyz[9]; u8 rgb[3], metal; } Face;
_Static_assert(sizeof(Face) == 22, "BDG1 triangle");
enum { SIDE = 128, ICON = 24, MAX_FACES = 16384 };
static Face faces[MAX_FACES];
static u32 first[BW_REGION_BADGES+1];
static UiImage icons[BW_REGION_BADGES][2];
static u8 pixels[BW_REGION_BADGES][2][ICON*ICON*4];

static void render(int slot, int n, float angle, float tilt, u8 *out)
{
    static float depth[SIDE*SIDE];
    float co = cosf(angle), si = sinf(angle), ct = cosf(tilt), st = sinf(tilt);
    float mid = n*.5f, scale = n*.47f;
    memset(out, 0, n*n*4);
    for (int i = 0; i < n*n; ++i) depth[i] = -10;
    for (u32 j = first[slot]; j < first[slot+1]; ++j) {
        const Face *f = &faces[j];
        float x[3], y[3], z[3];
        int left=n, right=0, top=n, bottom=0;
        for (int k = 0; k < 3; ++k) {
            float a=f->xyz[3*k]/12000.f, b=f->xyz[3*k+1]/12000.f, c=f->xyz[3*k+2]/12000.f;
            float d = c*co-a*si;
            x[k] = mid+scale*(a*co+c*si);
            y[k] = mid-scale*(b*ct-d*st);
            z[k] = b*st+d*ct;
            if (x[k]<left) left=(int)x[k];
            if (x[k]>right) right=(int)x[k];
            if (y[k]<top) top=(int)y[k];
            if (y[k]>bottom) bottom=(int)y[k];
        }
        float ax=x[1]-x[0], ay=y[1]-y[0], bx=x[2]-x[0], by=y[2]-y[0];
        float det=ax*by-ay*bx;
        if (fabsf(det)<.00001f) continue;
        for (int v=top<0?0:top; v<=bottom && v<n; ++v) {
            for (int u=left<0?0:left; u<=right && u<n; ++u) {
                float dx=u+.5f-x[0], dy=v+.5f-y[0];
                float s=(dx*by-dy*bx)/det, t=(dy*ax-dx*ay)/det;
                if (s<0 || t<0 || s+t>1) continue;
                float h=z[0]+s*(z[1]-z[0])+t*(z[2]-z[0]);
                int i=v*n+u;
                if (h<=depth[i]) continue;
                depth[i]=h;
                float light=cosf((u-mid-(v-mid)*.8f)/scale*1.6f+angle*5-1.6f);
                float shine=light>0 ? powf(light,80.f)*(f->metal?.5f:.32f) : 0;
                for (int k=0;k<3;++k) out[4*i+k]=(u8)(f->rgb[k]+(255-f->rgb[k])*shine);
                out[4*i+3]=255;
            }
        }
    }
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

static void load_portraits(const char *key)
{
    u8 data[BW_LEADER_BYTES];
    memset(regional_faces.images, 0, sizeof regional_faces.images);
    if (bw_region_load_faces(key, data)) decode_faces(&regional_faces, data);
}

void ui_native_portraits(const u8 *model, u32 length)
{
    const u8 *data = bw_region_model_faces(model, length);
    memset(native_faces.images, 0, sizeof native_faces.images);
    if (data) decode_faces(&native_faces, data);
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
    char path[1024], file[48], magic[4];
    u32 count[BW_REGION_BADGES];
    snprintf(file, sizeof file, "%s.badges", key);
    if (bw_data_path(path, sizeof path, file)) return 0;
    FILE *f = fopen(path, "rb");
    if (!f) return 0;
    int ok = fread(magic,1,4,f)==4 && !memcmp(magic,"BDG1",4) && fread(count,4,BW_REGION_BADGES,f)==BW_REGION_BADGES;
    for (int i=0; ok && i<BW_REGION_BADGES; ++i) {
        ok = count[i] && count[i]<=MAX_FACES-first[i];
        if (ok) first[i+1]=first[i]+count[i];
    }
    ok = ok && fread(faces,sizeof(Face),first[BW_REGION_BADGES],f)==first[BW_REGION_BADGES] && fgetc(f)==EOF;
    fclose(f);
    if (!ok) return 0;
    for (int i=0;i<BW_REGION_BADGES;++i) {
        render(i,ICON,0,0,pixels[i][1]);
        for (int j=0;j<ICON*ICON;++j) {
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
        if (valid) load_portraits(key);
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
