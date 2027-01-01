/* The host owns Lua's protected calls and Yoga's C++ heap. The module
 * owns the SDK registry, translated strings, canvas and decoded images. */
#include "host.h"
#ifdef KANTO_REPORTS
#include "reports.h"
#endif
#ifdef EIDOS_DEV_CLI
#include "dev_cli.h"
#endif
#include "bridge.h"
#include "../engine/lua_ui/overlay.h"
#include "mod_loader.h"
#include "lua/runtime.h"
#include "battle_profile.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static u32 scratch;
static struct {
    u64 generation;
    u32 json, preferences;
    char path[1200], root[1200], name[96], ns[96];
} mods[BW_MOD_LOADER_MAX];

static const char *module_string(u32 address)
{
    if (!address) return "";
    const char *s = host_ptr(address, 1);
    if (!s || !memchr(s, 0, w2c_game_memory((w2c_game *)&g_game)->size - address)) return "";
    return s;
}

static void script_marker(const char *text)
{
    char *marker = host_ptr(w2c_game_dev_marker((w2c_game *)&g_game), 80);
    if (marker) snprintf(marker, 80, "%s", text);
}

void w2c_eidos_lua_init(struct w2c_eidos *e, u32 offset)
{
    (void)e;
    scratch = offset;
    if (getenv("EIDOS_UI_SCRIPT")) bw_lua_test_marker = script_marker;
    lua_ui_register();
}

void w2c_eidos_lua_mod(struct w2c_eidos *e, u32 slot, u64 generation,
                       u32 path, u32 root, u32 name, u32 ns, u32 json, u32 preferences)
{
    (void)e;
    if (slot >= BW_MOD_LOADER_MAX) return;
    mods[slot].generation = generation;
    mods[slot].json = json;
    mods[slot].preferences = preferences;
    snprintf(mods[slot].path, sizeof mods[slot].path, "%s", module_string(path));
    snprintf(mods[slot].root, sizeof mods[slot].root, "%s", module_string(root));
    snprintf(mods[slot].name, sizeof mods[slot].name, "%s", module_string(name));
    snprintf(mods[slot].ns, sizeof mods[slot].ns, "%s", module_string(ns));
}

int bw_mod_loader_lua(u32 slot, BwModLua *out)
{
    if (slot >= BW_MOD_LOADER_MAX || !mods[slot].generation) return 0;
    *out = (BwModLua){mods[slot].generation, mods[slot].path, mods[slot].root,
                     mods[slot].name, mods[slot].ns,
                     mods[slot].json ? module_string(mods[slot].json) : NULL,
                     mods[slot].preferences ? module_string(mods[slot].preferences) : NULL};
    return 1;
}

void w2c_eidos_lua_stop(struct w2c_eidos *e, u32 slot)
{
    (void)e;
    if (slot >= BW_MOD_LOADER_MAX) return;
    mods[slot].generation = 0;
    bw_lua_stop(slot);
}

void w2c_eidos_lua_sync(struct w2c_eidos *e, u32 frame) { (void)e; bw_lua_sync(frame); }
u32 w2c_eidos_lua_scene(struct w2c_eidos *e) { (void)e; return (u32)bw_lua_scene_active(); }
void w2c_env_bw_lua_tick(struct w2c_env *e) {
    (void)e;
#ifdef KANTO_REPORTS
    reports_tick();
#endif
    bw_lua_tick();
#ifdef EIDOS_DEV_CLI
    dev_tick();
#endif
}

void w2c_eidos_lua_draw(struct w2c_eidos *e, u32 w, u32 h, u32 l, u32 t, u32 r, u32 b)
{
    (void)e;
    EidosUiCanvas cv = {.w = w, .h = h};
    EidosUiCtx ctx = {.canvas = &cv, .safe_l = l, .safe_t = t, .safe_r = r, .safe_b = b};
    lua_ui_draw_mods(&ctx);
#ifdef KANTO_REPORTS
    reports_draw(ctx);
#endif
}

static u32 send_command(int kind, LuaPaint *cmd, const EidosUiCtx *ctx)
{
    LuaPaint *dst = scratch ? host_ptr(scratch, sizeof *dst) : NULL;
    if (!dst) return 0;
    if (ctx) {
        cmd->clip[0] = ctx->clip.x;
        cmd->clip[1] = ctx->clip.y;
        cmd->clip[2] = ctx->clip.w;
        cmd->clip[3] = ctx->clip.h;
    }
    memcpy(dst, cmd, sizeof *dst);
    u32 result = w2c_game_lua_command((w2c_game *)&g_game, kind);
    if (kind == LUA_MEASURE) return dst->w;
    return result;
}

const char *bw_catalog_language(const char *root)
{
    LuaPaint cmd = {0};
    snprintf(cmd.root, sizeof cmd.root, "%s", root);
    return module_string(send_command(LUA_CATALOG_LANGUAGE, &cmd, NULL));
}

const char *bw_mod_strings_get(const char *root, const char *key)
{
    LuaPaint cmd = {0};
    if (strlen(key) >= sizeof cmd.text) return NULL;
    snprintf(cmd.root, sizeof cmd.root, "%s", root);
    snprintf(cmd.text, sizeof cmd.text, "%s", key);
    u32 addr = send_command(LUA_STRING, &cmd, NULL);
    return addr ? module_string(addr) : NULL;
}

void ui_clip(EidosUiCtx *c, int x, int y, int w, int h)
{
    int right = c->clip.x + c->clip.w, bottom = c->clip.y + c->clip.h;
    if (x + w < right) right = x + w;
    if (y + h < bottom) bottom = y + h;
    if (x > c->clip.x) c->clip.x = x;
    if (y > c->clip.y) c->clip.y = y;
    c->clip.w = right > c->clip.x ? right - c->clip.x : 0;
    c->clip.h = bottom > c->clip.y ? bottom - c->clip.y : 0;
}

void ui_panel(EidosUiCtx *c, int x, int y, int w, int h, int cut, int corner, u32 fill, u32 edge, int a)
{
    (void)cut; (void)corner;
    LuaPaint cmd = {.x=x, .y=y, .w=w, .h=h, .color=fill, .shadow=edge, .scale=a};
    send_command(LUA_PANEL, &cmd, c);
}

int ui_text_w(const char *text, int font)
{
    LuaPaint cmd = {.font=font};
    snprintf(cmd.text, sizeof cmd.text, "%s", text);
    return (int)send_command(LUA_MEASURE, &cmd, NULL);
}

int ui_text(EidosUiCtx *c, int x, int y, const char *s, u32 color, s32 shadow, int font, int k)
{
    LuaPaint cmd = {.x=x, .y=y, .color=color, .shadow=shadow, .font=font, .scale=k};
    snprintf(cmd.text, sizeof cmd.text, "%s", s);
    send_command(LUA_LABEL, &cmd, c);
    static int trace = -1;
    static char last[sizeof cmd.text];
    if (trace < 0) trace = getenv("EIDOS_LUA_TRACE") != NULL;
    if (trace && strcmp(last, cmd.text)) {
        snprintf(last, sizeof last, "%s", cmd.text);
        fprintf(stderr, "Lua UI: label at (%d,%d) = %s\n", x, y, last);
    }
    return x;
}

static UiImage icons[UI_APP_ICON_COUNT];
const UiImage *ui_app_icon(int id)
{
    return id >= 0 && id < UI_APP_ICON_COUNT ? &icons[id] : NULL;
}

void ui_image(EidosUiCtx *c, int x, int y, const UiImage *image, int k)
{
    LuaPaint cmd = {.x=x, .y=y, .scale=k};
    if (image->rgba) {
        if (image->w <= 0 || image->w > LUA_IMAGE_SIDE || image->h <= 0 || image->h > LUA_IMAGE_SIDE) return;
        cmd.w = image->w;
        cmd.h = image->h;
        size_t bytes = (size_t)cmd.w * cmd.h * 4;
        u32 addr = w2c_game_lua_command((w2c_game *)&g_game, LUA_RGBA_BUFFER);
        void *dst = addr ? host_ptr(addr, bytes) : NULL;
        if (!dst) return;
        memcpy(dst, image->rgba, bytes);
        send_command(LUA_RGBA, &cmd, c);
        return;
    }
    cmd.icon = (int)(image-icons);
    send_command(LUA_IMAGE, &cmd, c);
}

#include "lua/game.h"
#include "region_assets.h"

u32 w2c_eidos_lua_event(struct w2c_eidos *e, u32 kind, u32 addr, u32 ns)
{
    (void)e;
    BwEvent *event = addr ? host_ptr(addr, sizeof *event) : NULL;
    if (addr && (!event || !host_ptr(addr, event->size))) return 0;
#ifdef KANTO_REPORTS
    /* The settings mod requests the dialog. Only the player can grant consent. */
    if (kind == BW_EVENT_SETTING_BUTTON && event && event->size >= sizeof(BwSettingButton) &&
        !memcmp(((BwSettingButton *)event)->key, "kanto.privacy", sizeof "kanto.privacy"))
        reports_open();

    /* Read fixed numeric fields only, before Lua can change the event. */
#define RECORD_EVENT(type, field) \
    do { if (event && event->size >= sizeof(type)) reports_game_event(kind, ((type *)event)->field); } while (0)
    switch (kind) {
    case BW_EVENT_MAP_WARP: RECORD_EVENT(BwMapWarp, dest_zone); break;
    case BW_EVENT_NPC_TALK: RECORD_EVENT(BwNpcTalk, object_id); break;
    case BW_EVENT_BADGE_GET: RECORD_EVENT(BwBadgeGet, badge); break;
    case BW_EVENT_BATTLE_TURN: RECORD_EVENT(BwBattleTurn, turn); break;
    case BW_EVENT_BATTLE_MOVE: RECORD_EVENT(BwBattleMove, move); break;
    case BW_EVENT_BATTLE_END: RECORD_EVENT(BwBattleEnd, outcome); break;
    case BW_EVENT_BATTLE_START: RECORD_EVENT(BwBattleStart, wild); break;
    case BW_EVENT_FLAG_SET:
        if (event && event->size >= sizeof(BwFlagSet)) {
            const BwFlagSet *flag = (const BwFlagSet *)event;
            reports_game_event(flag->value ? 205 : 206, flag->flag);
        }
        break;
    case BW_EVENT_GAME_NEW: case BW_EVENT_SAVE_LOAD: case BW_EVENT_SAVE_DONE:
    case BW_EVENT_ROUTE_CHANGE: case BW_EVENT_MENU_OPEN: case BW_EVENT_TRAINER_SPOTTED:
    case BW_EVENT_ENCOUNTER_WILD: case BW_EVENT_ENCOUNTER_STATIC: case BW_EVENT_ENCOUNTER_TRAINER:
    case BW_EVENT_BATTLE_SWITCH: case BW_EVENT_BATTLE_FAINT:
    case BW_EVENT_BATTLE_ESCAPE: case BW_EVENT_WHITEOUT: case BW_EVENT_SCRIPT_DONE:
        reports_game_event(kind, 0);
        break;
    }
#undef RECORD_EVENT
#endif
    if (!addr) return bw_lua_event(kind, NULL);
#ifdef EIDOS_DEV_CLI
    if (kind < LUA_NPC_HIDE) dev_event(kind, event);
#endif
    /* Lua callbacks may grow the module memory. Copy its string first. */
    char target[sizeof mods[0].ns];
    if (ns) snprintf(target, sizeof target, "%s", module_string(ns));
    return bw_lua_event_for(kind, event, ns ? target : NULL);
}

u32 w2c_eidos_lua_script(struct w2c_eidos *e, u32 vm, u32 addr)
{
    (void)e;
    BwScriptCommand *command = host_ptr(addr, sizeof *command);
#ifdef KANTO_REPORTS
    if (command) reports_command(command->opcode, command->pc);
#endif
    return command ? bw_lua_script(vm, command) : 0;
}

int bw_lua_service(u32 slot, int id, BwLuaRequest *r, char *bytes)
{
    u32 addr = w2c_game_lua_buffer((w2c_game *)&g_game, 0);
    BwLuaRequest *dst = host_ptr(addr, sizeof *dst);
    if (!dst) return 0;
    *dst = *r;
    if ((id == LUA_WILD_BATTLE || id == LUA_ATTACH_BATTLE) && r->args[2]) {
        _Static_assert(sizeof(BwBattleProfile) <= LUA_STORAGE_LIMIT, "battle profile exceeds transfer buffer");
        if (!bytes || r->args[2] != sizeof(BwBattleProfile)) return 0;
        char *buf = host_ptr(w2c_game_lua_buffer((w2c_game *)&g_game, 1), sizeof(BwBattleProfile));
        if (!buf) return 0;
        memcpy(buf, bytes, sizeof(BwBattleProfile));
    } else if (((id == LUA_PLAY_SE || id == LUA_CHANGE_MUSIC) && r->args[3]) ||
        id == LUA_RECORD_BOARD || id == LUA_RADIAL_LIGHT || id == LUA_FIELD_OVERLAY || id == LUA_FIELD_PANEL || id == LUA_LOOK || id == LUA_CATALOG || id == LUA_PIXEL_SCREEN || id == LUA_MON_RENAME || id == LUA_MON_TRADE ||
        id == LUA_MAP_ROAMERS || id == LUA_MAP_REGIONS || id == LUA_DEX_REGIONS || id == LUA_SEASONLESS || id == LUA_PAUSE_VIEW || id == LUA_SHOW_REWARD || id == LUA_STORE || id == LUA_MESSAGE || id == LUA_ASK ||
        id == LUA_TEXT_INPUT || id == LUA_CHOOSE || id == LUA_TRAINER_DUEL || id == LUA_DEFINE_TRAINER || id == LUA_COPY_TRAINER) {
        u32 limit = id == LUA_PAUSE_VIEW || id == LUA_PIXEL_SCREEN ? LUA_TRANSFER_LIMIT : LUA_STORAGE_LIMIT;
        char *buf = host_ptr(w2c_game_lua_buffer((w2c_game *)&g_game, 1), limit);
        if (!buf || (u64)r->args[0] > limit) return 0;
        memcpy(buf, bytes, r->args[0]);
    }
    if (!w2c_game_lua_service((w2c_game *)&g_game, slot, id)) return 0;
    dst = host_ptr(addr, sizeof *dst);
    if (!dst) return 0;
    *r = *dst;
    size_t capacity = 0;
    if (id == LUA_MAP_MARKERS) capacity = BW_REGION_MARKERS * sizeof(BwMarkerPosition);
    else if (id == LUA_LOAD || id == LUA_TABLE_ROWS) capacity = LUA_STORAGE_LIMIT;
    else if (id == LUA_ITEM_LABEL || id == LUA_MOVE_LABEL || id == LUA_SEEN_SPECIES_NAME || id == LUA_PLAYER_NAME || id == LUA_MON_NAME ||
             id == LUA_ABILITY_LABEL || id == LUA_PLACE_NAME) capacity = LUA_TEXT_CAP;
    else if (id == LUA_WILD_TABLE) capacity = WILD_TABLE_SIZE;
    if (capacity) {
        char *buf = host_ptr(w2c_game_lua_buffer((w2c_game *)&g_game, 1), capacity);
        if (!buf || (u64)r->result > capacity) return 0;
        memcpy(bytes, buf, (size_t)r->result);
    }
    return 1;
}

#include "../engine/lua_ui/console.h"
u32 w2c_eidos_lua_input(struct w2c_eidos *e, u32 action, u32 x, u32 y, u32 text)
{
    (void)e;
    return lua_console_input(action, (int)x, (int)y, module_string(text));
}
