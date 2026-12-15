#include "overlay.h"
#include "mod_loader.h"
#include "lua/runtime.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define CHECK(test) do { if (!(test)) { fprintf(stderr, "line %d: %s\n", __LINE__, #test); exit(1); } } while (0)

static const char *entry;
static u64 generation = 1;
int bw_mod_loader_lua(u32 slot, BwModLua *out)
{
    if (slot || !entry) return 0;
    *out = (BwModLua){generation, entry, ".", "Test", "test", NULL, NULL};
    return 1;
}

const char *bw_mod_strings_get(const char *root, const char *key)
{
    CHECK(!strcmp(root, ".") && !strcmp(key, "title"));
    return "Layout test";
}

static int errors, panels, images, icon, left, top, label_width;
static char label[256];
static UiImage placeholder;

void ui_clip(EidosUiCtx *c, int x, int y, int w, int h)
{
    c->clip = (EidosUiRect){x, y, w, h};
}

void ui_panel(EidosUiCtx *c, int x, int y, int w, int h, int cut, int corner,
              u32 fill, u32 edge, int a)
{
    (void)c; (void)cut; (void)corner; (void)fill; (void)edge; (void)a;
    if (y > 5) {
        CHECK(x == 3 && w == c->canvas->w - 3 && y+h == c->canvas->h);
        ++errors;
        return;
    }
    CHECK(x == 3 && y == 5 && w == 168 && h == 48);
    ++panels;
}

const UiImage *ui_app_icon(int id)
{
    icon = id;
    return &placeholder;
}

void ui_image(EidosUiCtx *c, int x, int y, const UiImage *image, int k)
{
    (void)c;
    CHECK(x == 11 && y == 13 && image == &placeholder && k == 1);
    ++images;
}

int ui_text(EidosUiCtx *c, int x, int y, const char *s, u32 color, s32 shadow, int font, int k)
{
    (void)color; (void)shadow; (void)font; (void)k;
    left = x;
    top = y;
    label_width = c->clip.w;
    snprintf(label, sizeof(label), "%s", s);
    return 0;
}

static void write_script(const char *path, const char *source)
{
    FILE *f = fopen(path, "wb");
    CHECK(f && fputs(source, f) >= 0 && !fclose(f));
}

int main(int argc, char **argv)
{
    CHECK(argc == 2);
    EidosUiCanvas canvas = {.w = 320, .h = 180};
    EidosUiCtx ctx = {.canvas = &canvas, .safe_l = 3, .safe_t = 5, .ox = 99};
    lua_ui_register();
    const char *path = "reload-test.lua";
    FILE *src = fopen(argv[1], "rb");
    char fixture[4096] = {0};
    CHECK(src && fread(fixture, 1, sizeof fixture - 1, src) && feof(src));
    fclose(src);
    write_script(path, fixture);
    entry = path;
    bw_lua_sync(0);
    lua_ui_draw_mods(&ctx);
    CHECK(panels == 1 && images == 1 && icon == UI_APP_ICON_BAG);
    CHECK(!strcmp(label, "Layout test") && left == 49 && top == 21 && label_width == 114);
    CHECK(ctx.ox == 99);
    write_script(path, "local =");
    bw_lua_sync(12);
    lua_ui_draw_mods(&ctx);
    CHECK(errors == 1 && strstr(bw_lua_error(0)->message, "reload-test.lua:1:"));
    CHECK(strstr(bw_lua_error(0)->title, "Reload failed"));
    write_script(path, "Mod.UI.CreateFrame('Panel',nil,Mod.UI.Parent):SetStyle({typo=5})");
    bw_lua_sync(24);
    lua_ui_draw_mods(&ctx);
    write_script(path, "while true do end");
    bw_lua_sync(36);
    lua_ui_draw_mods(&ctx);
    write_script(path, "local s='a'; for i=1,28 do s=s..s end");
    bw_lua_sync(48);
    lua_ui_draw_mods(&ctx);
    CHECK(panels == 5 && images == 5 && errors == 4);
    write_script(path, "local t=Mod.UI.CreateFrame('Text',nil,Mod.UI.Parent); t:SetStyle({height=16}); t:SetText('ok')");
    bw_lua_sync(60);
    lua_ui_draw_mods(&ctx);
    CHECK(!bw_lua_error(0) && errors == 4);
    CHECK(!strcmp(label, "ok") && label_width == 317 && panels == 5);
    canvas.w = 400;
    bw_lua_sync(61);
    lua_ui_draw_mods(&ctx);
    CHECK(label_width == 397);
    generation++;
    write_script(path, "local =");
    label_width = 0;
    bw_lua_sync(62);
    lua_ui_draw_mods(&ctx);
    CHECK(errors == 5 && strstr(bw_lua_error(0)->title, "Load failed"));
    entry = NULL;
    bw_lua_sync(63);
    lua_ui_draw_mods(&ctx);
    CHECK(!bw_lua_error(0));
    bw_lua_stop(0);
    CHECK(remove(path) == 0);
    return 0;
}

#include "lua/game.h"
int bw_lua_service(u32 slot, int id, BwLuaRequest *r, char *bytes)
{
    (void)slot; (void)id; (void)r; (void)bytes;
    return 0;
}
