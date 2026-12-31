#include "overlay.h"
#include "png.h"
#include "console.h"
#include "mod_loader.h"
#include "lua/runtime.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#ifndef _WIN32
#include <unistd.h>
#endif

#define CHECK(test) do { if (!(test)) { fprintf(stderr, "line %d: %s\n", __LINE__, #test); exit(1); } } while (0)

static const char *entry;
static int extra_mods;
static u64 generation = 1;
int bw_mod_loader_lua(u32 slot, BwModLua *out)
{
    if (entry && slot > 0 && slot <= (u32)extra_mods) {
        static const char *names[] = {"Clock", "Three", "Four", "Five"};
        *out = (BwModLua){generation, entry, ".", names[slot-1], "extra", NULL, NULL};
        return 1;
    }
    if (slot || !entry) return 0;
    *out = (BwModLua){generation, entry, ".", "Test", "test", NULL, NULL};
    return 1;
}

const char *bw_catalog_language(const char *root) { (void)root; return "en"; }
const char *bw_mod_strings_get(const char *root, const char *key)
{
    CHECK(!strcmp(root, ".") && !strcmp(key, "title"));
    return "Layout test";
}

static int console_width, console_height, red_tabs;
static int errors, panels, images, icon, left, top, label_width;
static char label[256], visible[4096];
static UiImage placeholder;
static int custom_images;

void ui_clip(EidosUiCtx *c, int x, int y, int w, int h)
{
    c->clip = (EidosUiRect){x, y, w, h};
}

void ui_panel(EidosUiCtx *c, int x, int y, int w, int h, int cut, int corner,
              u32 fill, u32 edge, int a)
{
    (void)c; (void)cut; (void)corner; (void)fill; (void)edge; (void)a;
    if (a == 230) return;
    if (h == 21) {
        CHECK(y == c->safe_t+5);
        if (fill == 0x922d32) ++red_tabs;
        return;
    }
    if (a == 212) {
        console_width = w;
        console_height = h;
        return;
    }
    if (a == 235) {
        CHECK(x+w == c->canvas->w && y == 5 && h == 22);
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
    if (image != &placeholder) {
        const u8 expected[] = {255, 0, 0, 128, 0, 255, 0, 0};
        CHECK(image->w == 2 && image->h == 1 && k == 1);
        CHECK(x == 15 && y == 22 && !memcmp(image->rgba, expected, sizeof expected));
        ++custom_images;
        return;
    }
    CHECK(x == 11 && y == 13 && image == &placeholder && k == 1);
    ++images;
}

int ui_text_w(const char *text, int font)
{
    CHECK(font == UI_FONT_MEDIUM);
    int width = 0;
    for (; *text; ++text) {
        if (((unsigned char)*text & 0xc0) != 0x80)
            width += *text == 'i' ? 2 : 5;
    }
    return width;
}

int ui_text(EidosUiCtx *c, int x, int y, const char *s, u32 color, s32 shadow, int font, int k)
{
    (void)color; (void)shadow; (void)font; (void)k;
    if (strlen(visible) + strlen(s) + 2 < sizeof visible) {
        strcat(visible, s);
        strcat(visible, "\n");
    }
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
    CHECK(!strcmp(label, "! 1   F1"));
    CHECK(lua_console_input(CONSOLE_DOWN, 9500, 800, NULL));
    lua_ui_draw_mods(&ctx);
    CHECK(red_tabs == 1 && strstr(visible, "! Test\n"));
    CHECK(console_width == 317 && console_height == 175);
    CHECK(lua_console_input(CONSOLE_DOWN, 9800, 9800, NULL));
    CHECK(lua_console_input(CONSOLE_DRAG, 8000, 8000, NULL));
    CHECK(lua_console_input(CONSOLE_UP, 0, 0, NULL));
    lua_ui_draw_mods(&ctx);
    CHECK(console_width == 253 && console_height == 139);
    CHECK(!lua_console_input(CONSOLE_CLOSE, 0, 0, NULL));
    CHECK(panels == 4 && images == 4);
    write_script(path, "Mod.UI.CreateFrame('Panel',nil,Mod.UI.Parent):SetStyle({typo=5})");
    bw_lua_sync(24);
    lua_ui_draw_mods(&ctx);
    write_script(path, "while true do end");
    bw_lua_sync(36);
    lua_ui_draw_mods(&ctx);
    write_script(path, "local s='a'; for i=1,28 do s=s..s end");
    bw_lua_sync(48);
    lua_ui_draw_mods(&ctx);
    CHECK(panels == 7 && images == 7 && errors == 4);
    write_script(path, "local t=Mod.UI.CreateFrame('Text',nil,Mod.UI.Parent); t:SetStyle({height=16}); t:SetText('ok')");
    bw_lua_sync(60);
    lua_ui_draw_mods(&ctx);
    CHECK(!bw_lua_error(0) && errors == 4);
    CHECK(!strcmp(label, "ok") && label_width == 317 && panels == 7);
    canvas.w = 400;
    bw_lua_sync(61);
    lua_ui_draw_mods(&ctx);
    CHECK(label_width == 397);
    CHECK(lua_console_input(CONSOLE_TOGGLE, 0, 0, NULL));
    CHECK(lua_console_input(CONSOLE_TEXT, 0, 0, "Mod.Sess"));
    CHECK(lua_console_input(CONSOLE_TAB, 0, 0, NULL));
    CHECK(lua_console_input(CONSOLE_ENTER, 0, 0, NULL));
    CHECK(!strcmp(bw_lua_log(0)->text, "= {}"));
    CHECK(lua_console_input(CONSOLE_PREV, 0, 0, NULL));
    CHECK(lua_console_input(CONSOLE_ENTER, 0, 0, NULL));
    CHECK(!strcmp(bw_lua_log(1)->text, "> Mod.Session"));
    CHECK(bw_lua_eval(0, "print('visible')"));
    lua_ui_draw_mods(&ctx);
    CHECK(lua_console_input(CONSOLE_DOWN, 500, 1800, NULL));
    CHECK(lua_console_input(CONSOLE_DOWN, 5000, 1800, NULL));
    visible[0] = 0;
    lua_ui_draw_mods(&ctx);
    CHECK(!strstr(visible, "Log:") && !strstr(visible, "Level:") && !strstr(visible, "F2:"));
    CHECK(strstr(visible, "console:1: visible") && strstr(visible, "Mod.Session"));
    CHECK(bw_lua_eval(0, "string.rep('i', 80)"));
    visible[0] = 0;
    lua_ui_draw_mods(&ctx);
    char narrow[81];
    memset(narrow, 'i', 80);
    narrow[80] = 0;
    CHECK(strstr(visible, narrow));
    CHECK(bw_lua_eval(0, "'one two three four five six seven eight nine'"));
    visible[0] = 0;
    lua_ui_draw_mods(&ctx);
    CHECK(strstr(visible, "[Test] = one two three four five six seven eight\n"));
    CHECK(strstr(visible, "nine\n"));
    CHECK(bw_lua_eval(0, "string.rep('é', 48)..'\\nnext'"));
    visible[0] = 0;
    lua_ui_draw_mods(&ctx);
    CHECK(strstr(visible, "next\né\n") && strstr(visible, "[Test] =\n"));
    CHECK(lua_console_input(CONSOLE_PAGE, 100, 0, NULL));
    visible[0] = 0;
    lua_ui_draw_mods(&ctx);
    CHECK(strstr(visible, "Reload failed"));
    extra_mods = 1;
    bw_lua_sync(61);
    visible[0] = 0;
    lua_ui_draw_mods(&ctx);
    CHECK(!strstr(visible, "Tous") && strstr(visible, "Test\nClock\n") && red_tabs == 2);
    CHECK(lua_console_input(CONSOLE_DOWN, 600, 1000, NULL));
    CHECK(lua_console_input(CONSOLE_TEXT, 0, 0, "Mod.name"));
    CHECK(lua_console_input(CONSOLE_DOWN, 2400, 1000, NULL));
    CHECK(lua_console_input(CONSOLE_PREV, 0, 0, NULL));
    CHECK(lua_console_input(CONSOLE_TEXT, 0, 0, "Mod.name"));
    CHECK(lua_console_input(CONSOLE_ENTER, 0, 0, NULL));
    CHECK(!strcmp(bw_lua_log(0)->text, "= Clock"));
    visible[0] = 0;
    lua_ui_draw_mods(&ctx);
    CHECK(strstr(visible, "[Clock] = Clock") && !strstr(visible, "[Test]"));
    CHECK(lua_console_input(CONSOLE_DOWN, 600, 1000, NULL));
    CHECK(lua_console_input(CONSOLE_ENTER, 0, 0, NULL));
    CHECK(!strcmp(bw_lua_log(0)->text, "= Test"));
    visible[0] = 0;
    lua_ui_draw_mods(&ctx);
    CHECK(strstr(visible, "[Test] = Test") && !strstr(visible, "[Clock]"));
    CHECK(lua_console_input(CONSOLE_MOD, 1, 0, NULL));
    CHECK(!lua_console_input(CONSOLE_CLOSE, 0, 0, NULL));
    CHECK(lua_console_input(CONSOLE_TOGGLE, 0, 0, NULL));
    visible[0] = 0;
    lua_ui_draw_mods(&ctx);
    CHECK(!strstr(visible, "[Test]") && strstr(visible, "[Clock] = Clock"));
    extra_mods = 4;
    bw_lua_sync(61);
    lua_ui_draw_mods(&ctx);
    CHECK(lua_console_input(CONSOLE_DOWN, 6000, 1000, NULL));
    CHECK(lua_console_input(CONSOLE_TEXT, 0, 0, "Mod.name"));
    CHECK(lua_console_input(CONSOLE_ENTER, 0, 0, NULL));
    CHECK(!strcmp(bw_lua_log(0)->text, "= Four"));
    extra_mods = 0;
    bw_lua_sync(61);
    lua_ui_draw_mods(&ctx);
    CHECK(!lua_console_input(CONSOLE_TOGGLE, 0, 0, NULL));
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
    CHECK(lua_console_input(CONSOLE_TOGGLE, 0, 0, NULL));
    CHECK(!lua_console_input(CONSOLE_TOGGLE, 0, 0, NULL));
    bw_lua_stop(0);
    const u8 palette[][4] = {{255, 0, 0, 128}, {0, 255, 0, 0}};
    const u8 pixels[] = {0, 1};
    CHECK(!bw_png_write_indexed("sample.png", 2, 1, pixels, palette, 2));
    write_script(path, "local assets, ui = Mod.Assets, Mod.UI\n"
                       "local image = assets.loadImage('sample.png')\n"
                       "picture = ui.drawImage(image, 0, 0)\n"
                       "picture:SetPosition(12, 17)\n");
    entry = path;
    bw_lua_sync(64);
    CHECK(!bw_lua_error(0));
    lua_ui_draw_mods(&ctx);
    CHECK(custom_images == 1);
    CHECK(bw_lua_eval(0, "picture:SetVisible(false)"));
    lua_ui_draw_mods(&ctx);
    CHECK(custom_images == 1);
    CHECK(bw_lua_eval(0, "picture:SetVisible(true)"));
    CHECK(!bw_lua_eval(0, "Mod.Assets.loadImage('../sample.png')"));
    CHECK(!bw_lua_eval(0, "Mod.Assets.loadImage('/sample.png')"));
    CHECK(!bw_lua_eval(0, "Mod.Assets.loadImage('sample.png\\0.png')"));
    CHECK(!bw_lua_eval(0, "Mod.Assets.loadImage('missing.png')"));
    CHECK(!bw_lua_eval(0, "Mod.Assets.loadImage('a/../sample.png')"));
#ifndef _WIN32
    CHECK(!symlink("sample.png", "linked.png"));
    CHECK(!bw_lua_eval(0, "Mod.Assets.loadImage('linked.png')"));
    CHECK(!remove("linked.png"));
#endif
    const u8 wide[257] = {0};
    CHECK(!bw_png_write_indexed("sample.png", 257, 1, wide, palette, 2));
    CHECK(!bw_lua_eval(0, "Mod.Assets.loadImage('sample.png')"));
    write_script("sample.png", "corrupt");
    CHECK(!bw_lua_eval(0, "Mod.Assets.loadImage('sample.png')"));
    CHECK(remove("sample.png") == 0);
    lua_ui_draw_mods(&ctx);
    CHECK(custom_images == 2);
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
