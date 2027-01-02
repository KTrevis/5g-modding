/* Desktop development only. The launcher passes a listening Unix socket.
 * One EOF-delimited request per connection. Never wait for I/O on a tick. */
#include <SDL3/SDL.h>
#include <errno.h>
#include <fcntl.h>
#include <poll.h>
#include <math.h>
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <unistd.h>
#include <lauxlib.h>
#include "host.h"
#ifdef KANTO_REPORTS
#include "reports.h"
#endif
#include "mod_loader.h"
#include "mod_api.h"
#include "lua/runtime.h"
#include "lua/bindings.h"
#include "dev_cli.h"
#include "input.h"

static int listener = -1, client = -1, paused;
static unsigned frame, steps;
static struct { unsigned frame, kind; } history[128];
static unsigned sequence, loads;
static char input[65537], output[262144];
static size_t received, used, sent;
static Uint64 deadline;

static void append(const char *fmt, ...)
{
    if (used >= sizeof output) return;
    va_list ap;
    va_start(ap, fmt);
    int n = vsnprintf(output + used, sizeof output - used, fmt, ap);
    va_end(ap);
    used = n < 0 ? sizeof output : used + (size_t)n;
}

static void quote(const char *s, size_t n)
{
    append("\"");
    for (size_t j = 0; j < n && used < sizeof output; ++j) {
        unsigned char c = s[j];
        if (c < 32) append("\\u%04x", c);
        else if (c == '"' || c == '\\') append("\\%c", c);
        else output[used++] = c;
    }
    append("\"");
}

static void string(const char *s) { quote(s, strlen(s)); }

static void fail(const char *msg)
{
    used = 0;
    append("{\"ok\":false,\"error\":");
    string(msg);
    append("}");
}

/* Only plain JSON values. Read tables raw, without running metamethods. */
static void value(lua_State *L, int depth)
{
    if (depth > 16 || used >= sizeof output) luaL_error(L, "result too deep or large");
    int idx = lua_gettop(L);
    switch (lua_type(L, idx)) {
    case LUA_TNIL: append("null"); break;
    case LUA_TBOOLEAN: append(lua_toboolean(L, idx) ? "true" : "false"); break;
    case LUA_TNUMBER:
        if (lua_isinteger(L, idx)) append("%lld", (long long)lua_tointeger(L, idx));
        else if (isfinite(lua_tonumber(L, idx))) append("%.17g", lua_tonumber(L, idx));
        else luaL_error(L, "non-finite number");
        break;
    case LUA_TSTRING: {
        size_t len;
        const char *s = lua_tolstring(L, idx, &len);
        quote(s, len);
        break;
    }
    case LUA_TTABLE: {
        luaL_checkstack(L, 4, "JSON");
        size_t n = lua_rawlen(L, idx), count = 0;
        lua_pushnil(L);
        while (lua_next(L, idx)) {
            if (n ? (!lua_isinteger(L, -2) || (size_t)lua_tointeger(L, -2) > n ||
                     lua_tointeger(L, -2) < 1) : lua_type(L, -2) != LUA_TSTRING)
                luaL_error(L, "expected a dense array or string keys");
            count++;
            lua_pop(L, 1);
        }
        if (n && count != n) luaL_error(L, "sparse array");
        if (!count || n) {
            append("[");
            for (size_t j = 1; j <= n; j++) {
                if (j > 1) append(",");
                lua_rawgeti(L, idx, j);
                value(L, depth + 1);
                lua_pop(L, 1);
            }
            append("]");
        } else {
            append("{");
            lua_pushnil(L);
            while (lua_next(L, idx)) {
                size_t len;
                const char *key = lua_tolstring(L, -2, &len);
                quote(key, len);
                append(":");
                value(L, depth + 1);
                if (--count) append(",");
                lua_pop(L, 1);
            }
            append("}");
        }
        break;
    }
    default: luaL_error(L, "unsupported result type");
    }
}

/* Only chunks from the private developer socket receive these capabilities.
 * Stopping takes effect at the next safe tick, never inside a Lua callback. */
static int debug_pause(lua_State *L)
{
    (void)L;
    paused = 1;
    steps = 0;
    return 0;
}

static int debug_frame(lua_State *L)
{
    lua_pushinteger(L, frame);
    return 1;
}

static int evaluate(lua_State *L)
{
    const char *src = lua_touserdata(L, 1);
    if (luaL_loadbufferx(L, src, strlen(src), "=dev", "t")) return lua_error(L);
    lua_pushcfunction(L, debug_pause);
    lua_pushcfunction(L, debug_frame);
    lua_call(L, 2, 1);
    value(L, 0);
    return 0;
}

/* A walk owns the paused session one tick at a time. Never queue a long
 * press: a cutscene, breakpoint or lost client must not leave the pad held. */
static struct {
    unsigned zone, started, progress;
    int x, z, tx, tz, horizontal, stepped;
    const char *reason; /* NULL while moving */
} walk = {.reason = "idle"};

static void walk_tick(int start)
{
    u64 pos = w2c_game_dev_walk_position((w2c_game *)&g_game);
    int x = (int16_t)(pos >> 16), z = (int16_t)pos;
    unsigned zone = (uint16_t)(pos >> 32);
    if (!pos || (!start && zone != walk.zone)) {
        walk.reason = "interrupted";
        return;
    }
    if (start) {
        walk.started = walk.progress = frame;
        walk.zone = zone;
        walk.horizontal = x != walk.tx;
        walk.stepped = 0;
    } else if (walk.x != x || walk.z != z) {
        walk.progress = frame;
    }
    walk.x = x;
    walk.z = z;
    /* The displayed cell may change halfway through the stride. Release
     * the pad on entry and wait for player.step before turning or stopping. */
    int reached = walk.horizontal ? x == walk.tx : z == walk.tz;
    if (reached && (start || walk.stepped)) {
        if (x == walk.tx && z == walk.tz) {
            walk.reason = "arrived";
            return;
        }
        walk.horizontal = x != walk.tx;
        reached = 0;
    }
    walk.stepped = 0;
    if (frame - walk.progress >= 90 || frame - walk.started >= 10000) {
        walk.reason = reached ? "unfinished" : "blocked";
        return;
    }
    if (!reached) {
        unsigned key = walk.horizontal ? (x < walk.tx ? BW_KEY_RIGHT : BW_KEY_LEFT)
                                       : (z < walk.tz ? BW_KEY_DOWN : BW_KEY_UP);
        if (!w2c_game_dev_key((w2c_game *)&g_game, key, 1)) {
            walk.reason = "input-error";
            return;
        }
    }
    steps = 1;
}

void dev_event(unsigned kind, const BwEvent *event)
{
    if (listener < 0) return;
    if (kind == BW_EVENT_SAVE_LOAD) loads++;
    if (!walk.reason) {
        if (kind == BW_EVENT_PLAYER_STEP && event && event->size >= sizeof(BwPlayerStep)) {
            const BwPlayerStep *step = (const BwPlayerStep *)event;
            /* The field can repeat the previous tile during a stride. */
            walk.stepped = step->zone == walk.zone &&
                (walk.horizontal ? step->x == walk.tx : step->z == walk.tz);
        }
        if (kind == BW_EVENT_TRAINER_SPOTTED || kind == BW_EVENT_BATTLE_START ||
            kind == BW_EVENT_SAVE_LOAD) walk.reason = "interrupted";
    }
    unsigned i = sequence++ % 128;
    history[i].kind = kind;
    history[i].frame = frame;
}

static void dispatch(char *cmd)
{
    char *arg = strchr(cmd, '\n');
    if (!arg) { fail("missing argument"); return; }
    *arg++ = 0;
    append("{\"ok\":true,\"result\":");
    if (!strcmp(cmd, "loads")) {
        append("%u", loads);
    } else if (!strcmp(cmd, "status")) {
        int count = 0;
        SDL_Window **windows = SDL_GetWindows(&count);
        int visible = count && !(SDL_GetWindowFlags(windows[0]) & SDL_WINDOW_HIDDEN);
        SDL_free(windows);
        append("{\"frame\":%u,\"paused\":%s,\"pid\":%d,\"visible\":%s}", frame,
               paused && !steps ? "true" : "false", getpid(), visible ? "true" : "false");
    } else if (!strcmp(cmd, "pause") || !strcmp(cmd, "resume") || !strcmp(cmd, "step")) {
        if (!walk.reason) walk.reason = "interrupted";
        paused = strcmp(cmd, "resume") != 0;
        steps = 0;
        if (!strcmp(cmd, "step")) {
            char *end;
            unsigned long n = strtoul(arg, &end, 10);
            if (*end || !n || n > 1000000) { fail("invalid step count"); return; }
            steps = (unsigned)n;
        }
        append("%u", frame + steps);
    } else if (!strcmp(cmd, "prompt")) {
        append("{\"message\":%s,\"question\":%u,\"ending\":%s}",
               w2c_game_dev_message((w2c_game *)&g_game) ? "true" : "false", w2c_game_dev_question((w2c_game *)&g_game),
               w2c_game_dev_ending((w2c_game *)&g_game) ? "true" : "false");
    } else if (!strcmp(cmd, "native_prompt")) {
        append("%s", w2c_game_dev_native_prompt((w2c_game *)&g_game) ? "true" : "false");
    } else if (!strcmp(cmd, "question")) {
        append("%u", w2c_game_dev_question((w2c_game *)&g_game));
    } else if (!strcmp(cmd, "walk")) {
        int x, z;
        char extra;
        if (!paused || steps) { fail("walk requires pause"); return; }
        if (sscanf(arg, "%5d %5d%c", &x, &z, &extra) != 2 ||
            x < 0 || x > 32767 || z < 0 || z > 32767) {
            fail("walk X Z (0..32767)"); return;
        }
        walk.tx = x;
        walk.tz = z;
        walk.reason = NULL;
        walk_tick(1);
        append("true");
    } else if (!strcmp(cmd, "walk-result")) {
        if (!walk.reason) append("null");
        else string(walk.reason);
    } else if (!strcmp(cmd, "draw")) {
        if (!paused || steps) { fail("draw requires pause"); return; }
        w2c_game_dev_draw((w2c_game *)&g_game);
        steps = 1;
        append("%u", frame + steps);
    } else if (!strcmp(cmd, "show") || !strcmp(cmd, "hide")) {
        int count = 0;
        SDL_Window **windows = SDL_GetWindows(&count);
        int ok = count && (cmd[0] == 's' ? SDL_ShowWindow(windows[0]) : SDL_HideWindow(windows[0]));
        SDL_free(windows);
        if (!ok) { fail("window unavailable"); return; }
        append("true");
    } else if (!strcmp(cmd, "stop")) {
        SDL_Event quit = {.type = SDL_EVENT_QUIT};
        if (!SDL_PushEvent(&quit)) { fail("quit failed"); return; }
        paused = 0;
        steps = 0;
        append("true");
    } else if (!strcmp(cmd, "save") || !strcmp(cmd, "saved")) {
        int result = (int)w2c_game_dev_save((w2c_game *)&g_game, !strcmp(cmd, "save"));
        if (result < 0) { fail("save failed or field busy"); return; }
        append("%d", result);
    } else if (!strcmp(cmd, "flush") || !strcmp(cmd, "restore")) {
        if (!paused || !w2c_game_dev_checkpoint((w2c_game *)&g_game, !strcmp(cmd, "restore"))) {
            fail("checkpoint requires pause and clean save"); return;
        }
        append("true");
    } else if (!strcmp(cmd, "key")) {
        unsigned buttons, hold;
        if (sscanf(arg, "%u %u", &buttons, &hold) != 2 || !hold ||
            !w2c_game_dev_key((w2c_game *)&g_game, buttons, hold)) { fail("invalid key"); return; }
        append("true");
    } else if (!strcmp(cmd, "screenshot")) {
        size_t len = strlen(arg) + 1;
        char *path = host_ptr(w2c_game_dev_shot_path((w2c_game *)&g_game), 1024);
        if (!path || len > 1024) { fail("invalid path"); return; }
        memcpy(path, arg, len);
        if (!w2c_game_dev_shot((w2c_game *)&g_game)) { fail("screenshot failed"); return; }
        append("true");
    } else if (!strcmp(cmd, "events")) {
        append("[");
        for (unsigned j = sequence > 128 ? sequence - 128 : 0; j < sequence; j++) {
            unsigned i = j % 128;
            append("{\"seq\":%u,\"frame\":%u,\"kind\":%u,\"name\":", j, history[i].frame, history[i].kind);
            const char *name = bw_lua_event_name(history[i].kind);
            string(name ? name : "");
            append(j + 1 == sequence ? "}" : "},");
        }
        append("]");
    } else if (!strcmp(cmd, "logs")) {
        append("[");
        const BwLuaLog *log;
        for (unsigned j = 0; (log = bw_lua_log(j)); j++) {
            append("%s{\"slot\":%u,\"level\":%d,\"name\":", j ? "," : "", log->slot, log->level);
            string(log->name);
            append(",\"text\":");
            string(log->text);
            append("}");
        }
        append("]");
    } else if (!strcmp(cmd, "mods")) {
        append("[");
        int count = 0;
        for (unsigned j = 0; j < BW_MOD_LOADER_MAX; j++) {
            BwModLua mod;
            if (!bw_mod_loader_lua(j, &mod)) continue;
            append("%s{\"slot\":%u,\"name\":", count++ ? "," : "", j);
            string(mod.name);
            append(",\"namespace\":");
            string(mod.ns);
            append(",\"live\":%s,\"error\":", bw_lua_bindings(j) ? "true" : "false");
            const BwLuaError *error = bw_lua_error(j);
            if (error) string(error->message); else append("null");
            append("}");
        }
        append("]");
    } else if (!strcmp(cmd, "eval") || !strcmp(cmd, "reload")) {
        char *end;
        unsigned long slot = strtoul(arg, &end, 10);
        if (end == arg || slot >= BW_MOD_LOADER_MAX || *end != '\n') { fail("invalid slot"); return; }
        if (!strcmp(cmd, "reload")) {
            if (!bw_lua_reload(slot)) {
                const BwLuaError *err = bw_lua_error(slot);
                fail(err ? err->message : "reload failed"); return;
            }
            append("true");
        } else {
            BwLuaBindings *b = bw_lua_bindings(slot);
            if (!b || b->busy) { fail("no available Lua state"); return; }
            lua_State *L = b->L;
            b->busy = 1;
            bw_lua_budget(L);
            lua_pushcfunction(L, evaluate);
            lua_pushlightuserdata(L, end + 1);
            int error = lua_pcall(L, 1, 0, 0);
            b->busy = 0;
            if (error) {
                fail(lua_type(L, -1) == LUA_TSTRING ? lua_tostring(L, -1) : "Lua error");
                lua_pop(L, 1);
                return;
            }
        }
    } else { fail("unknown command"); return; }
    append("}");
    if (used >= sizeof output) fail("result too large");
}

static void poll_client(void)
{
    if (client < 0) {
        client = accept(listener, NULL, NULL);
        if (client < 0) return;
        if (fcntl(client, F_SETFL, O_NONBLOCK) < 0) goto done;
#ifdef SO_NOSIGPIPE
        int yes = 1;
        setsockopt(client, SOL_SOCKET, SO_NOSIGPIPE, &yes, sizeof yes);
#endif
        deadline = SDL_GetTicks() + 2000;
        received = used = sent = 0;
    }
    if (SDL_GetTicks() > deadline) goto done;
    if (!used) {
        ssize_t n = recv(client, input + received, sizeof input - received, 0);
        if (n < 0 && (errno == EAGAIN || errno == EWOULDBLOCK)) return;
        if (n < 0) goto done;
        received += n;
        if (received == sizeof input || memchr(input, 0, received)) fail("invalid request");
        else if (n) return;
        else {
            input[received] = 0;
            dispatch(input);
        }
    }
    if (used >= sizeof output) fail("result too large");
    ssize_t n = send(client, output + sent, used - sent, MSG_NOSIGNAL);
    if (n < 0 && (errno == EAGAIN || errno == EWOULDBLOCK)) return;
    if (n > 0 && (sent += n) < used) return;
done:
    close(client);
    client = -1;
}

void dev_tick(void)
{
    static int initialized;
    if (!initialized) {
        initialized = 1;
        const char *fd = getenv("EIDOS_DEV_FD");
        if (fd && atoi(fd) > 2) {
            struct sockaddr_storage addr;
            socklen_t len = sizeof addr;
            int s = atoi(fd);
            if (!getsockname(s, (struct sockaddr *)&addr, &len) && addr.ss_family == AF_UNIX &&
                !fcntl(s, F_SETFL, O_NONBLOCK)) listener = s;
        }
    }
    if (listener < 0) return;
    frame++;
    if (!walk.reason && !steps) walk.reason = "interrupted"; /* debugger pause */
    if (steps) --steps;
    if (!walk.reason) walk_tick(0);
    do {
        poll_client();
        if (!paused || steps) break;
#ifdef KANTO_REPORTS
        reports_pause(1);
#endif
        SDL_PumpEvents();
        if (SDL_HasEvent(SDL_EVENT_QUIT)) { paused = 0; break; }
        /* Wake as soon as the next request or its EOF arrives. Still pump
         * window events on idle sessions, and never block a running tick. */
        struct pollfd fd = {client < 0 ? listener : client, used && client >= 0 ? POLLOUT : POLLIN, 0};
        poll(&fd, 1, 2);
    } while (1);
#ifdef KANTO_REPORTS
    reports_pause(0);
#endif
}
