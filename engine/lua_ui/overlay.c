#include "overlay.h"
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
} Widget;

typedef struct {
    lua_State *lua;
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

static int set_texture(lua_State *L)
{
    static const char *const names[] = {"game://ui/icons/bag", "game://ui/icons/back", NULL};
    static const int ids[] = {UI_APP_ICON_BAG, UI_APP_ICON_BACK};
    Widget *w = widget(L, 1);
    if (w->kind != TEXTURE) return luaL_error(L, "expected Texture");
    w->icon = ids[luaL_checkoption(L, 2, NULL, names)];
    return 0;
}

static Widget *push_widget(Tree *tree, int kind, Widget *parent)
{
    lua_State *L = tree->lua;
    if (++tree->count > 512 || (parent && parent->depth >= 32))
        luaL_error(L, "UI tree too large");
    Widget *w = lua_newuserdatauv(L, sizeof(*w), 0);
    *w = (Widget){YGNodeNew(), kind, -1, parent ? parent->depth + 1 : 0, {0}};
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
    push_widget(lua_touserdata(L, lua_upvalueindex(1)), kind, widget(L, 3));
    return 1;
}

static void *attach(lua_State *L)
{
    Tree *tree = calloc(1, sizeof(*tree));
    if (!tree) luaL_error(L, "out of memory");
    tree->lua = L;
    static const luaL_Reg methods[] = {
        {"SetStyle", style}, {"SetText", set_text}, {"SetTexture", set_texture}, {NULL, NULL}
    };
    luaL_newmetatable(L, "UI.Widget");
    luaL_newlib(L, methods);
    lua_setfield(L, -2, "__index");
    lua_pop(L, 1);
    lua_newtable(L);
    tree->root = push_widget(tree, FRAME, NULL)->node;
    lua_setfield(L, -2, "Parent");
    lua_pushlightuserdata(L, tree);
    lua_pushcclosure(L, create, 1);
    lua_setfield(L, -2, "CreateFrame");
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
    if (w->kind == TEXTURE && w->icon >= 0) {
        const UiImage *image = ui_app_icon(w->icon);
        if (image) ui_image(&ctx, x, y, image, 1);
    }
    for (size_t i = 0; i < YGNodeGetChildCount(node); ++i)
        paint(ctx, YGNodeGetChild(node, i), x, y);
}

/* Draw after all mod trees, including when a mod failed on its first load.
 * The host bridge has no text measurement call. Budget eight pixels per byte. */
static int draw_error(EidosUiCtx ctx, const BwLuaError *error, int width, int bottom)
{
    if (width < 64 || bottom - ctx.safe_t < 46) return bottom;
    int columns = (width - 16) / 8;
    if (columns > 110) columns = 110;
    char lines[4][116];
    int count = 0;
    const char *p = error->message;
    while (*p && count < 4 && bottom - ctx.safe_t >= 46 + count * 14) {
        size_t n = strcspn(p, "\r\n");
        if (n > (size_t)columns) {
            n = columns;
            while (n && p[n] != ' ') --n;
            if (!n) {
                n = columns;
                while (n && ((unsigned char)p[n] & 0xc0) == 0x80) --n;
                if (!n) n = columns;
            }
        }
        snprintf(lines[count++], sizeof lines[0], "%.*s", (int)n, p);
        p += n;
        p += strspn(p, " \r\n");
    }
    if (*p && count) strcat(lines[count-1], "...");
    int height = 32 + 14 * count;
    int y = bottom - height, x = ctx.safe_l;
    ui_clip(&ctx, x, y, width, height);
    ui_panel(&ctx, x, y, width, height, 0, 4, UI_BODY, UI_EDGE, 240);
    ui_text(&ctx, x+8, y+6, error->title, 0xffad81, UI_INK, UI_FONT_MEDIUM, 1);
    for (int j = 0; j < count; ++j)
        ui_text(&ctx, x+8, y+22+j*14, lines[j], UI_WHITE, UI_INK, UI_FONT_MEDIUM, 1);
    return y - 4;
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
    int bottom = c.safe_t + height;
    for (u32 slot = 0; slot < BW_MOD_LOADER_MAX; ++slot) {
        const BwLuaError *error = bw_lua_error(slot);
        if (error) bottom = draw_error(c, error, width, bottom);
    }
}
