#include "overlay.h"
#include "bridge.h"
#include "png.h"
#include "mod_loader.h"
#include "lua/runtime.h"
#include <lauxlib.h>
#include <yoga/Yoga.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

enum { FRAME, PANEL, TEXT, TEXTURE };
typedef struct {
    YGNodeRef node;
    int kind, icon, depth;
    char text[256];
    const UiImage *image;
} Widget;

typedef struct {
    YGNodeRef root;
    int count;
} Tree;

static Widget *widget(lua_State *L, int index)
{
    return luaL_checkudata(L, index, "UI.Widget");
}

static int style(lua_State *L)
{
    YGNodeRef n = widget(L, 1)->node;
    luaL_checktype(L, 2, LUA_TTABLE);
    lua_pushnil(L);
    while (lua_next(L, 2)) {
        luaL_checktype(L, -2, LUA_TSTRING);
        const char *key = lua_tostring(L, -2);
        if (!strcmp(key, "flexDirection")) {
            static const char *const values[] = {"column", "row", NULL};
            YGNodeStyleSetFlexDirection(n, luaL_checkoption(L, -1, NULL, values)
                ? YGFlexDirectionRow : YGFlexDirectionColumn);
        } else if (!strcmp(key, "alignItems")) {
            static const char *const values[] = {"flex-start", "center", "flex-end", "stretch", NULL};
            static const YGAlign align[] = {YGAlignFlexStart, YGAlignCenter, YGAlignFlexEnd, YGAlignStretch};
            YGNodeStyleSetAlignItems(n, align[luaL_checkoption(L, -1, NULL, values)]);
        } else if (!strcmp(key, "flexWrap")) {
            static const char *const values[] = {"nowrap", "wrap", NULL};
            YGNodeStyleSetFlexWrap(n, luaL_checkoption(L, -1, NULL, values) ? YGWrapWrap : YGWrapNoWrap);
        } else {
            double v = luaL_checknumber(L, -1);
            if (!(v >= 0 && v <= 8192)) return luaL_error(L, "invalid %s", key);
            if (!strcmp(key, "width")) YGNodeStyleSetWidth(n, v);
            else if (!strcmp(key, "height")) YGNodeStyleSetHeight(n, v);
            else if (!strcmp(key, "padding")) YGNodeStyleSetPadding(n, YGEdgeAll, v);
            else if (!strcmp(key, "gap")) YGNodeStyleSetGap(n, YGGutterAll, v);
            else if (!strcmp(key, "flexGrow")) YGNodeStyleSetFlexGrow(n, v);
            else return luaL_error(L, "unknown style %s", key);
        }
        lua_pop(L, 1);
    }
    return 0;
}

static int set_text(lua_State *L)
{
    Widget *w = widget(L, 1);
    size_t len;
    const char *s = luaL_checklstring(L, 2, &len);
    if (w->kind != TEXT || len >= sizeof(w->text)) return luaL_error(L, "invalid text");
    memcpy(w->text, s, len + 1);
    return 0;
}

static int load_image(lua_State *L)
{
    size_t len, size;
    luaL_checktype(L, 1, LUA_TSTRING);
    const char *path = lua_tolstring(L, 1, &len);
    luaL_argcheck(L, len > 4 && len == strlen(path) && !strcmp(path + len - 4, ".png"),
                  1, "expected a relative .png path");
    enum { CAPACITY = 512 * 1024 + 1 };
    u8 *data = lua_newuserdatauv(L, CAPACITY, 0);
    if (!bw_lua_read_asset(lua_tostring(L, lua_upvalueindex(1)), path, (char *)data, CAPACITY, &size))
        return luaL_error(L, "cannot read mod PNG (max 512 KiB): %s", path);

    /* Reserve the Lua-owned pixels before the decoder allocates temporary
     * buffers. The decoder only accepts IHDR as the first chunk. */
    if (size < 24 || memcmp(data + 12, "IHDR", 4) || data[16] || data[17] || data[20] || data[21])
        return luaL_error(L, "invalid or oversized PNG: %s", path);
    int w = data[18] * 256 + data[19], h = data[22] * 256 + data[23];
    if (!w || !h || w > LUA_IMAGE_SIDE || h > LUA_IMAGE_SIDE)
        return luaL_error(L, "PNG exceeds %d pixels per side: %s", LUA_IMAGE_SIDE, path);
    UiImage *image = lua_newuserdatauv(L, sizeof(*image) + 4 * w * h, 0);
    u8 *pixels = (u8 *)(image + 1);
    BwPng png;
    char error[160];
    if (bw_png_read(data, size, &png, error, sizeof error))
        return luaL_error(L, "%s: %s", path, error);
    if (png.indexed) {
        for (int i = 0; i < w * h; i++)
            memcpy(pixels + 4 * i, png.palette[png.index[i]], 4);
    } else {
        memcpy(pixels, png.rgba, 4 * w * h);
    }
    bw_png_free(&png);
    *image = (UiImage){w, h, pixels};
    luaL_setmetatable(L, "UI.Image");
    return 1;
}

static void bind_image(lua_State *L, Widget *w, int frame, int index)
{
    w->image = luaL_checkudata(L, index, "UI.Image");
    w->icon = -1;
    lua_pushvalue(L, index);
    lua_setiuservalue(L, frame, 1);
}

static int set_texture(lua_State *L)
{
    static const char *const names[] = {"game://ui/icons/bag", "game://ui/icons/back", NULL};
    static const int ids[] = {UI_APP_ICON_BAG, UI_APP_ICON_BACK};
    Widget *w = widget(L, 1);
    if (w->kind != TEXTURE) return luaL_error(L, "expected Texture");
    if (lua_isuserdata(L, 2)) {
        bind_image(L, w, 1, 2);
        return 0;
    }
    w->icon = ids[luaL_checkoption(L, 2, NULL, names)];
    w->image = NULL;
    lua_pushnil(L);
    lua_setiuservalue(L, 1, 1);
    return 0;
}

static Widget *push_widget(lua_State *L, Tree *tree, int kind, Widget *parent)
{
    if (++tree->count > 512 || (parent && parent->depth >= 32))
        luaL_error(L, "UI tree too large");
    Widget *w = lua_newuserdatauv(L, sizeof(*w), 1);
    *w = (Widget){YGNodeNew(), kind, -1, parent ? parent->depth + 1 : 0, {0}, NULL};
    YGNodeSetContext(w->node, w);
    if (parent) YGNodeInsertChild(parent->node, w->node, YGNodeGetChildCount(parent->node));
    luaL_setmetatable(L, "UI.Widget");
    // Yoga retains the context even after a local variable goes out of scope.
    lua_pushvalue(L, -1);
    luaL_ref(L, LUA_REGISTRYINDEX);
    return w;
}

static int create(lua_State *L)
{
    static const char *const kinds[] = {"Frame", "Panel", "Text", "Texture", NULL};
    int kind = luaL_checkoption(L, 1, NULL, kinds);
    luaL_checktype(L, 2, LUA_TNIL);
    push_widget(L, lua_touserdata(L, lua_upvalueindex(1)), kind, widget(L, 3));
    return 1;
}

static void position(lua_State *L, YGNodeRef node)
{
    lua_Integer x = luaL_checkinteger(L, 2), y = luaL_checkinteger(L, 3);
    luaL_argcheck(L, x >= -8192 && x <= 8192, 2, "invalid x");
    luaL_argcheck(L, y >= -8192 && y <= 8192, 3, "invalid y");
    YGNodeStyleSetPositionType(node, YGPositionTypeAbsolute);
    YGNodeStyleSetPosition(node, YGEdgeLeft, x);
    YGNodeStyleSetPosition(node, YGEdgeTop, y);
}

static int set_position(lua_State *L)
{
    position(L, widget(L, 1)->node);
    return 0;
}

static int set_visible(lua_State *L)
{
    luaL_checktype(L, 2, LUA_TBOOLEAN);
    YGNodeStyleSetDisplay(widget(L, 1)->node, lua_toboolean(L, 2) ? YGDisplayFlex : YGDisplayNone);
    return 0;
}

static int draw_image(lua_State *L)
{
    Tree *tree = lua_touserdata(L, lua_upvalueindex(1));
    UiImage *image = luaL_checkudata(L, 1, "UI.Image");
    lua_settop(L, 3);
    Widget *w = push_widget(L, tree, TEXTURE, YGNodeGetContext(tree->root));
    bind_image(L, w, 4, 1);
    position(L, w->node);
    YGNodeStyleSetWidth(w->node, image->w);
    YGNodeStyleSetHeight(w->node, image->h);
    return 1;
}

static void *attach(lua_State *L, const char *root)
{
    Tree *tree = calloc(1, sizeof(*tree));
    if (!tree) luaL_error(L, "out of memory");
    luaL_newmetatable(L, "UI.Image");
    lua_pop(L, 1);
    lua_newtable(L);
    lua_pushstring(L, root);
    lua_pushcclosure(L, load_image, 1);
    lua_setfield(L, -2, "loadImage");
    lua_setfield(L, -2, "Assets");
    static const luaL_Reg methods[] = {
        {"SetPosition", set_position}, {"SetVisible", set_visible},
        {"SetStyle", style}, {"SetText", set_text}, {"SetTexture", set_texture}, {NULL, NULL}
    };
    luaL_newmetatable(L, "UI.Widget");
    luaL_newlib(L, methods);
    lua_setfield(L, -2, "__index");
    lua_pop(L, 1);
    lua_newtable(L);
    tree->root = push_widget(L, tree, FRAME, NULL)->node;
    lua_setfield(L, -2, "Parent");
    lua_pushlightuserdata(L, tree);
    lua_pushcclosure(L, create, 1);
    lua_setfield(L, -2, "CreateFrame");
    lua_pushlightuserdata(L, tree);
    lua_pushcclosure(L, draw_image, 1);
    lua_setfield(L, -2, "drawImage");
    lua_setfield(L, -2, "UI");
    return tree;
}

static void detach(void *context)
{
    Tree *tree = context;
    YGNodeFreeRecursive(tree->root);
    free(tree);
}

void lua_ui_register(void)
{
    bw_lua_extension(attach, detach);
}

static void paint(EidosUiCtx ctx, YGNodeRef node, int x, int y)
{
    Widget *w = YGNodeGetContext(node);
    x += (int)YGNodeLayoutGetLeft(node);
    y += (int)YGNodeLayoutGetTop(node);
    int width = (int)YGNodeLayoutGetWidth(node), height = (int)YGNodeLayoutGetHeight(node);
    if (width <= 0 || height <= 0) return;
    ui_clip(&ctx, x, y, width, height);
    if (w->kind == PANEL)
        ui_panel(&ctx, x, y, width, height, 0, 4, UI_BODY, UI_EDGE, 240);
    if (w->kind == TEXT)
        ui_text(&ctx, x, y, w->text, UI_WHITE, UI_INK, UI_FONT_MEDIUM, 1);
    if (w->image) ui_image(&ctx, x, y, w->image, 1);
    if (w->kind == TEXTURE && w->icon >= 0) {
        const UiImage *image = ui_app_icon(w->icon);
        if (image) ui_image(&ctx, x, y, image, 1);
    }
    for (size_t i = 0; i < YGNodeGetChildCount(node); ++i)
        paint(ctx, YGNodeGetChild(node, i), x, y);
}

void lua_ui_draw_mods(EidosUiCtx *ctx)
{
    EidosUiCtx c = *ctx;
    c.ox = c.oy = 0;
    c.clip = (EidosUiRect){0, 0, c.canvas->w, c.canvas->h};
    int width = c.canvas->w - c.safe_l - c.safe_r;
    int height = c.canvas->h - c.safe_t - c.safe_b;
    for (u32 slot = 0; slot < BW_MOD_LOADER_MAX; ++slot) {
        Tree *tree = bw_lua_context(slot);
        if (!tree) continue;
        YGNodeRef root = tree->root;
        if (!root || width <= 0 || height <= 0) continue;
        YGNodeCalculateLayout(root, width, height, YGDirectionLTR);
        paint(c, root, c.safe_l, c.safe_t);
    }
    lua_console_draw(c);
}
