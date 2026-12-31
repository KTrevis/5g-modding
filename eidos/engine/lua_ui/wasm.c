#include "overlay.h"
#include "bridge.h"
#include "mod_loader.h"
#include "mod_strings.h"
#include "wasm_host.h"

BW_WASM_IMPORT(lua_init) void host_lua_init(LuaPaint *scratch);
BW_WASM_IMPORT(lua_mod) void host_lua_mod(u32 slot, u64 generation, const char *path,
                                         const char *root, const char *name, const char *ns,
                                         const char *json, const char *preferences);
BW_WASM_IMPORT(lua_sync) void host_lua_sync(u32 frame);
BW_WASM_IMPORT(lua_stop) void host_lua_stop(u32 slot);
BW_WASM_IMPORT(lua_scene) int host_lua_scene(void);
BW_WASM_IMPORT(lua_draw) void host_lua_draw(int w, int h, int l, int t, int r, int b);

static LuaPaint cmd;
static EidosUiCtx *canvas;

void lua_ui_register(void) { host_lua_init(&cmd); }

void bw_lua_sync(u32 frame)
{
    BwModLua mod;
    for (u32 slot = 0; slot < BW_MOD_LOADER_MAX; slot++) {
        if (bw_mod_loader_lua(slot, &mod))
            host_lua_mod(slot, mod.generation, mod.path, mod.root, mod.name, mod.ns, mod.json, mod.preferences);
    }
    host_lua_sync(frame);
}

void bw_lua_stop(u32 slot) { host_lua_stop(slot); }
int bw_lua_scene_active(void) { return host_lua_scene(); }

void lua_ui_draw_mods(EidosUiCtx *ctx)
{
    canvas = ctx;
    host_lua_draw(ctx->canvas->w, ctx->canvas->h, ctx->safe_l, ctx->safe_t, ctx->safe_r, ctx->safe_b);
    canvas = NULL;
}

__attribute__((export_name("lua_command")))
const char *lua_command(int kind)
{
    static u8 rgba[LUA_IMAGE_SIDE * LUA_IMAGE_SIDE * 4];
    if (kind == LUA_RGBA_BUFFER) return (const char *)rgba;
    if (kind == LUA_STRING) return bw_mod_strings_get(cmd.root, cmd.text);
    if (kind == LUA_CATALOG_LANGUAGE) return bw_catalog_language(cmd.root);
    if (kind == LUA_MEASURE) {
        cmd.w = ui_text_w(cmd.text, cmd.font);
        return NULL;
    }
    if (!canvas) return NULL;
    EidosUiCtx c = *canvas;
    c.ox = c.oy = 0;
    c.clip = (EidosUiRect){cmd.clip[0], cmd.clip[1], cmd.clip[2], cmd.clip[3]};
    if (kind == LUA_PANEL)
        ui_panel(&c, cmd.x, cmd.y, cmd.w, cmd.h, 0, 4, cmd.color, cmd.shadow, cmd.scale);
    if (kind == LUA_LABEL)
        ui_text(&c, cmd.x, cmd.y, cmd.text, cmd.color, cmd.shadow, cmd.font, cmd.scale);
    if (kind == LUA_RGBA && cmd.w > 0 && cmd.w <= LUA_IMAGE_SIDE &&
        cmd.h > 0 && cmd.h <= LUA_IMAGE_SIDE) {
        UiImage image = {cmd.w, cmd.h, rgba};
        ui_image(&c, cmd.x, cmd.y, &image, cmd.scale);
    }
    if (kind == LUA_IMAGE) {
        const UiImage *image = ui_app_icon(cmd.icon);
        if (image) ui_image(&c, cmd.x, cmd.y, image, cmd.scale);
    }
    return NULL;
}

#include "lua/game.h"
BW_WASM_IMPORT(lua_event) int host_lua_event(u32 kind, BwEvent *event, const char *ns);
BW_WASM_IMPORT(lua_script) int host_lua_script(u32 vm, BwScriptCommand *command);

int bw_lua_event(u32 kind, BwEvent *event) { return host_lua_event(kind, event, NULL); }
int bw_lua_event_for(u32 kind, BwEvent *event, const char *ns) { return host_lua_event(kind, event, ns); }
int bw_lua_script(u32 vm, BwScriptCommand *command) { return host_lua_script(vm, command); }

static BwLuaRequest request;
static char storage[LUA_TRANSFER_LIMIT + 1];
_Static_assert(LUA_TRANSFER_LIMIT >= LUA_STORAGE_LIMIT, "shared Lua transfer buffer");

__attribute__((export_name("lua_buffer")))
void *lua_buffer(int bytes) { return bytes ? (void *)storage : (void *)&request; }

__attribute__((export_name("lua_service")))
int lua_service_call(u32 slot, int id)
{
    /* Nested events may make their own calls through the same buffer. */
    BwLuaRequest local = request;
    int ok = bw_lua_service(slot, id, &local, storage);
    request = local;
    return ok;
}

#include "console.h"
BW_WASM_IMPORT(lua_input) int host_lua_input(int action, int x, int y, const char *text);

int lua_console_input(int action, int x, int y, const char *text)
{
    return host_lua_input(action, x, y, text);
}

#include "arm7/arm7.h"
extern void eidos_boot_restart_to(int what);

/* The host replaces the disposable save only while paused, after flush. */
__attribute__((export_name("dev_checkpoint")))
int dev_checkpoint(int restore)
{
    if (bw_arm7_backup_flush() || bw_arm7_backup_dirty()) return 0;
    if (restore) {
        bw_arm7_backup_set_path(NULL);
        eidos_boot_restart_to(1);
    }
    return 1;
}
