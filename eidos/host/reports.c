/* Local collector. Only opted-in Lua reports include error text. Never copy logs
 * into automatic reports. The launcher drains completed files only. */
#if defined(__linux__) && !defined(_GNU_SOURCE)
#define _GNU_SOURCE
#endif
#include "host.h"
#include "reports.h"
#include "report_watch.h"
#include "report_build.h"
#include "mod_api.h"
#include "crash_log.h"
#include "sha256.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static char folder[1200], release[96], consent[20], mods_git[48] = "unknown", location[2304] = "-1 0 0 0 -";
static SDL_SpinLock lock;
static SDL_AtomicInt paused, playing, battle;
static ReportWatch monitor;
static int enabled, allowed;
static enum { CLOSED, ASK, PRIVACY, FAILED } page;
static char trainer[128];
static u8 seen[64][32];
static int count;

#if defined(__APPLE__) || defined(__linux__)
#include <signal.h>
#include "report_signal.h"
#include <fcntl.h>
#include <unistd.h>
#include <dlfcn.h>
#include <sys/ucontext.h>

/* Do not allocate, lock, unwind or enter SDL when the signal interrupts libc.
 * Publish the last complete header and append a fixed signal label and the relative PC. */
static struct {
    char text[2560];
    int length, digits;
} snapshot[2];
static volatile sig_atomic_t active;
static char signal_path[1400], signal_tmp[1400];
static uintptr_t image_base;

static void prepare_fault(void)
{
    if (!allowed) {
        active = 0;
        return;
    }
    int i = active == 1 ? 1 : 0;
    snapshot[i].length =
        snprintf(snapshot[i].text, sizeof snapshot[i].text, "K1\n%s\n%s\n%s\n%s\nfault-00\n%s\n", consent,
                 release, KANTO_BUILD_ID, SDL_GetPlatform(), location);
    snapshot[i].digits = (int)(strstr(snapshot[i].text, "\nfault-") - snapshot[i].text) + 7;
    active = i + 1;
}

static void fatal(int sig, siginfo_t *info, void *context)
{
    int i = active - 1;
    if (i < 0) goto done;
    ucontext_t *uc = context;
    uintptr_t pc = 0;
#if defined(__APPLE__) && defined(__aarch64__)
    pc = __darwin_arm_thread_state64_get_pc(uc->uc_mcontext->__ss);
#elif defined(__APPLE__) && defined(__x86_64__)
    pc = uc->uc_mcontext->__ss.__rip;
#elif defined(__aarch64__)
    pc = uc->uc_mcontext.pc;
#elif defined(__x86_64__)
    pc = uc->uc_mcontext.gregs[REG_RIP];
#endif
    char record[sizeof snapshot[0].text + 32]; /* suffix, relative PC and two newlines */
    int length = snapshot[i].length, digits = snapshot[i].digits;
    if (length <= 0 || length >= (int)sizeof snapshot[i].text || digits < 0 || digits > length - 2)
        goto done;
    int n = report_signal_header(record, snapshot[i].text, length, digits, sig, info);
    if (pc >= image_base && pc - image_base < 0x10000000) {
        pc -= image_base;
        record[n++] = '0';
        record[n++] = 'x';
        for (int shift = 28; shift >= 0; shift -= 4)
            record[n++] = "0123456789abcdef"[(pc >> shift) & 15];
    }
    record[n++] = '\n';
    record[n++] = '\n';
    int fd = open(signal_tmp, O_CREAT | O_WRONLY | O_TRUNC, 0600);
    if (fd >= 0) {
        ssize_t size = write(fd, record, n);
        close(fd);
        if (size == n) rename(signal_tmp, signal_path);
    }
done:
    /* SA_RESETHAND restores native crash handling for the re-raised signal. */
    raise(sig);
}

static void install_faults(void)
{
    Dl_info image;
    if (!dladdr((void *)fatal, &image)) return;
    image_base = (uintptr_t)image.dli_fbase;
    SDL_Time now = 0;
    SDL_GetCurrentTime(&now);
    snprintf(signal_path, sizeof signal_path, "%s/%019lld-fault.evt", folder, (long long)now);
    snprintf(signal_tmp, sizeof signal_tmp, "%s/fault.tmp", folder);
    prepare_fault();
    struct sigaction action = {0};
    sigemptyset(&action.sa_mask);
    action.sa_flags = SA_SIGINFO | SA_RESETHAND | SA_ONSTACK;
    action.sa_sigaction = fatal;
    int signals[] = {SIGBUS, SIGSEGV, SIGILL, SIGFPE, SIGABRT};
    for (unsigned i = 0; i < sizeof signals / sizeof *signals; i++) {
        struct sigaction old;
        if (!sigaction(signals[i], NULL, &old) && old.sa_handler == SIG_DFL)
            sigaction(signals[i], &action, NULL);
    }
}
#else
static void prepare_fault(void) {}
static void install_faults(void) {}
#endif

static void path(char *out, const char *name) { snprintf(out, 1400, "%s/%s", folder, name); }

static void prune(int keep)
{
    int n = 0;
    char **files = SDL_GlobDirectory(folder, "*.evt", 0, &n);
    if (!files) return;
    while (n > keep) {
        int oldest = 0;
        for (int i = 1; i < n; i++)
            if (strcmp(files[i], files[oldest]) < 0) oldest = i;
        char file[1400];
        path(file, files[oldest]);
        SDL_RemovePath(file);
        files[oldest] = files[--n];
    }
    SDL_free(files);
}

static bool save(const char *kind, const char *trace, const char *hashes, const char *message, size_t length)
{
    if (!enabled || !SDL_TryLockSpinlock(&lock)) return false;
    bool ok = false;
    if (allowed) {
        char file[1400], tmp[1400], name[80], header[16384];
        SDL_Time now = 0;
        SDL_GetCurrentTime(&now);
        snprintf(name, sizeof name, "%019lld-%llu.evt", (long long)now,
                 (unsigned long long)SDL_GetPerformanceCounter());
        path(file, name);
        path(tmp, "writing.tmp");
        /* K2 ends with a byte string. Newlines and embedded NULs are data. */
        int n = snprintf(header, sizeof header, "%s\n%s\n%s\n%s\n%s\n%s\n%s\n%s\n%s\n",
                         hashes ? "K2" : "K1", consent, release, KANTO_BUILD_ID, SDL_GetPlatform(),
                         kind, location, trace, hashes ? hashes : "");
        if (hashes && n > 0 && n < (int)sizeof header) {
            header[n++] = !message ? '-' : length > 8192 ? 'T' : 'M';
            if (length > 8192) length = 8192;
            if (length > sizeof header - n) n = -1;
            else if (length) {
                memcpy(header + n, message, length);
                n += (int)length;
            }
        }
        if (n > 0 && n < (int)sizeof header && SDL_SaveFile(tmp, header, (size_t)n)) {
            prune(14);
            ok = SDL_RenamePath(tmp, file);
        }
    }
    SDL_UnlockSpinlock(&lock);
    return ok;
}

/* Only numeric events cross the bridge. Do not retain event arguments,
 * dialogue, script operands or any input from the text editor. */
/* Store preformatted entries so the hot path only copies one bounded string.
 * 50 entries of three unsigned 32-bit numbers and three separators fit in 1650 bytes. */
static char history[1651];
static unsigned used, frame_number, turns, opcode, script_pc;
static char position[160] = "-1 0 0 0 -", scene[80] = "-", script[128] = "-", progress[129] = "-";
static int field_ready;

static void remember(unsigned code, unsigned value)
{
    if (used == 50) {
        const char *next = strchr(history, ',') + 1;
        memmove(history, next, strlen(next) + 1);
    } else ++used;
    size_t n = strlen(history);
    snprintf(history + n, sizeof history - n, "%s%u:%u:%u", n ? "," : "", frame_number, code, value);
}

/* Called under lock, outside the signal handler. The oldest entry comes first. */
static void publish(void)
{
    snprintf(location, sizeof location, "%s|%s|%s|%s|%s|%s|%d,%d,%u,%u,%u,%u|%s",
             position, KANTO_GIT, mods_git, scene, script, progress,
             field_ready, SDL_GetAtomicInt(&battle), turns, opcode, script_pc, frame_number, history);
    prepare_fault();
}

void reports_game_event(unsigned code, unsigned value)
{
    if (!enabled) return;
    SDL_LockSpinlock(&lock);
    if (code == BW_EVENT_BATTLE_START || code == BW_EVENT_BATTLE_END) {
        SDL_SetAtomicInt(&battle, code == BW_EVENT_BATTLE_START);
        if (code == BW_EVENT_BATTLE_START) turns = 0;
    }
    if (code == BW_EVENT_BATTLE_TURN) turns = value;
    if (code == BW_EVENT_SCRIPT_DONE) opcode = script_pc = 0;
    if (allowed) {
        remember(code, value);
        publish();
    }
    SDL_UnlockSpinlock(&lock);
}

void reports_command(unsigned op, unsigned pc)
{
    if (!enabled || !allowed) return;
    SDL_LockSpinlock(&lock);
    opcode = op;
    script_pc = pc;
    publish();
    SDL_UnlockSpinlock(&lock);
}

static const char *identifier(const char *id)
{
    if (!id || !*id || (trainer[0] && strstr(id, trainer)) ||
        strspn(id, "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_-") != strlen(id))
        return "-";
    return id;
}

void reports_context(int map, int x, int y, int z, const char *quest, int ready, const char *name,
                     const char *current, const char *source, const char *flags)
{
    if (!enabled) return;
    SDL_SetAtomicInt(&playing, ready);
    if (name && *name) SDL_strlcpy(trainer, name, sizeof trainer);
    if (!allowed) return;
    SDL_LockSpinlock(&lock);
    if (ready != field_ready) remember(201, ready);
    field_ready = ready;
    if (ready) {
        if (map != atoi(position)) remember(200, (unsigned)map);
        snprintf(position, sizeof position, "%d %d %d %d %.96s", map, x, y, z, identifier(quest));
        if (flags && *flags && strspn(flags, "012") == strlen(flags))
            SDL_strlcpy(progress, flags, sizeof progress);
    }
    current = identifier(current);
    if (strcmp(scene, current)) remember(202, strcmp(current, "-") != 0);
    SDL_strlcpy(scene, current, sizeof scene);
    if (!source || !strstr(source, ".lua:") || strlen(source) >= sizeof script || (trainer[0] && strstr(source, trainer)) ||
        strspn(source, "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_.-:") != strlen(source))
        source = "-";
    SDL_strlcpy(script, source, sizeof script);
    publish();
    SDL_UnlockSpinlock(&lock);
}

static void choose(int yes)
{
    char file[1400], tmp[1400];
    path(file, "consent");
    path(tmp, "choice.tmp");
    SDL_LockSpinlock(&lock);
    SDL_Time now = 0;
    SDL_GetCurrentTime(&now);
    snprintf(consent, sizeof consent, "v2:%016llx", (unsigned long long)now);
    allowed = 0;
    if (SDL_SaveFile(tmp, yes ? consent : "no", yes ? strlen(consent) : 2) && SDL_RenamePath(tmp, file)) {
        allowed = yes;
        page = CLOSED;
    } else {
        SDL_RemovePath(file);
        page = FAILED;
    }
    count = 0;
    used = opcode = script_pc = turns = field_ready = 0;
    history[0] = 0;
    strcpy(scene, "-");
    strcpy(script, "-");
    strcpy(progress, "-");
    strcpy(position, "-1 0 0 0 -");
    if (allowed) remember(204, 0);
    publish();
    if (!allowed) prune(0);
    SDL_UnlockSpinlock(&lock);
}

void reports_crash(const char *kind, const char *trace)
{
    if (enabled) bw_crash_log_say("Kanto %s build %s at %s\n", release, KANTO_BUILD_ID, location);
    save(kind, trace, NULL, NULL, 0);
}

void reports_lua(const char *trace, const char *hashes, const char *message, size_t length)
{
    if (!allowed || count >= 64 || !*trace) return;
    /* A hot reload can change code at the same location. Keep the existing
     * per-stack limit for errors whose message varies on every frame. */
    BwSha256 sha;
    u8 key[32];
    bw_sha256_start(&sha);
    bw_sha256_add(&sha, trace, strlen(trace) + 1);
    bw_sha256_add(&sha, hashes, strlen(hashes));
    bw_sha256_end(&sha, key);
    for (int i = 0; i < count; i++)
        if (!memcmp(key, seen[i], sizeof key)) return;
    if (save("lua", trace, hashes, message, length)) memcpy(seen[count++], key, sizeof key);
}

void reports_progress(void)
{
    SDL_AddAtomicInt(&monitor.heartbeat, 1);
}

void reports_pause(int value)
{
    SDL_SetAtomicInt(&paused, value);
    reports_progress();
}

static int SDLCALL watch(void *unused)
{
    (void)unused;
    for (;;) {
        SDL_Delay(500);
        bool active = !SDL_GetAtomicInt(&paused) && (SDL_GetAtomicInt(&playing) || SDL_GetAtomicInt(&battle));
        if (watch_stalled(&monitor, SDL_GetTicks(), active)) save("freeze", "", NULL, NULL, 0);
    }
    return 0;
}

static bool SDLCALL lifecycle(void *unused, SDL_Event *ev)
{
    (void)unused;
    watch_event(&monitor, ev->type);
    return true;
}

void reports_init(const char *profile)
{
    char file[1400];
    if (!profile || strlen(profile) > 1100) return;
    snprintf(folder, sizeof folder, "%s/reports", profile);
    snprintf(file, sizeof file, "%s/report-build", profile);
#if defined(EIDOS_KANTO_CHANNEL) || defined(EIDOS_KANTO_PORTABLE)
    char *version = SDL_LoadFile(file, NULL);
    if (version) {
        char *sep = strchr(version, '|');
        if (sep) {
            *sep++ = 0;
            SDL_strlcpy(mods_git, sep, sizeof mods_git);
        }
    }
#else
    if (!getenv("EIDOS_REPORT_TEST") || !getenv("EIDOS_WINDOW_HIDDEN")) return;
    char *version = SDL_strdup("local+1");
    SDL_strlcpy(mods_git, KANTO_LOCAL_MODS, sizeof mods_git);
#endif
    if (!version) return;
    SDL_strlcpy(release, version, sizeof release);
    SDL_free(version);
    if (!SDL_CreateDirectory(folder)) return;
    enabled = 1;
    path(file, "consent");
    char *choice = SDL_LoadFile(file, NULL);
    /* Previous prompts did not cover raw Lua messages. Preserve refusals. */
    if (choice && !strncmp(choice, "v2:", 3) && strlen(choice) == 19 &&
        strspn(choice + 3, "0123456789abcdef") == 16) {
        strcpy(consent, choice);
        allowed = 1;
    } else if (!choice || strcmp(choice, "no"))
        page = ASK;
    SDL_free(choice);
#if !defined(EIDOS_KANTO_CHANNEL) && !defined(EIDOS_KANTO_PORTABLE)
    const char *test = getenv("EIDOS_REPORT_TEST");
    if (!strcmp(test, "yes")) choose(1);
    if (!strcmp(test, "no")) {
        choose(0);
        page = CLOSED;
    }
    SDL_SetAtomicInt(&playing, 1);
#endif
    if (allowed && !used) remember(204, 0);
    publish();
    prune(15);
    install_faults();
    SDL_AddEventWatch(lifecycle, NULL);
    SDL_Thread *thread = SDL_CreateThread(watch, "freeze", NULL);
    if (thread) SDL_DetachThread(thread);
}

static int width, height, left, top, box;

bool reports_modal(void) { return enabled && page != CLOSED && width > 0; }

void reports_tick(void)
{
    if (!enabled) return;
    ++frame_number;
    reports_progress();
}

void reports_open(void)
{
    if (enabled && page == CLOSED) page = PRIVACY;
}

static void click(int x, int y)
{
    x -= left;
    y -= top;
    if (x < 8 || x >= box - 8 || y < 137 || y >= 167 || abs(x - box / 2) < 8) return;
    int right = x >= box / 2;
    if (page == ASK)
        choose(right);
    else if (page == PRIVACY && right) {
        if (allowed)
            choose(0);
        else
            page = ASK;
    } else
        page = CLOSED;
}

bool reports_event(SDL_Event *ev)
{
    if (!reports_modal()) return false;
    if (ev->type == SDL_EVENT_KEY_DOWN) {
        if (!ev->key.repeat && ev->key.key == SDLK_ESCAPE) {
            if (page == ASK)
                choose(0);
            else
                page = CLOSED;
        }
        return true;
    }
    if (ev->type == SDL_EVENT_MOUSE_BUTTON_DOWN || ev->type == SDL_EVENT_FINGER_DOWN) {
        SDL_Window *window = SDL_GetWindowFromEvent(ev);
        int x, y, w, h;
        if (ev->type == SDL_EVENT_FINGER_DOWN) {
            x = ev->tfinger.x * width;
            y = ev->tfinger.y * height;
        } else {
            if (ev->button.which == SDL_TOUCH_MOUSEID) return page != CLOSED;
            if (!window || !SDL_GetWindowSize(window, &w, &h) || w <= 0 || h <= 0) return false;
            x = ev->button.x * width / w;
            y = ev->button.y * height / h;
        }
        click(x, y);
        return true;
    }
    return ev->type == SDL_EVENT_MOUSE_WHEEL;
}

static void line(EidosUiCtx c, int y, const char *s, u32 color)
{
    c.clip = (EidosUiRect){left + 8, top + y, box - 16, 16};
    ui_text(&c, left + 12, top + y, s, color, UI_INK, UI_FONT_MEDIUM, 1);
}

void reports_draw(EidosUiCtx c)
{
    if (!enabled) return;
    width = c.canvas->w;
    height = c.canvas->h;
    c.clip = (EidosUiRect){0, 0, width, height};
    if (page == CLOSED) return;
    box = SDL_min(354, width - c.safe_l - c.safe_r - 6);
    left = c.safe_l + (width - c.safe_l - c.safe_r - box) / 2;
    top = c.safe_t + (height - c.safe_t - c.safe_b - 176) / 2;
    ui_panel(&c, left, top, box, 176, 0, 6, 0x112536, 0x68caba, 255);
    const char *action = "Close", *cancel = "Back";
    if (page == ASK) {
        line(c, 10, "Automatic error reports", 0x91ead6);
        line(c, 34, "Send crashes, freezes and Lua errors", UI_WHITE);
        line(c, 50, "with messages and script hashes?", UI_WHITE);
        line(c, 66, "Build, platform, stack, map, position,", UI_WHITE);
        line(c, 80, "quest progress and recent game events.", UI_WHITE);
        line(c, 94, "Errors may include names or paths.", UI_WHITE);
        line(c, 111, "Kanto server. Settings > Privacy.", 0xa7cddd);
        cancel = "Decline";
        action = "Allow";
    } else if (page == PRIVACY) {
        line(c, 10, "Automatic error reports", 0x91ead6);
        line(c, 40, allowed ? "Reports are on." : "Reports are off.", UI_WHITE);
        line(c, 65, "Crashes, freezes and Lua errors only.", UI_WHITE);
        line(c, 82, "Includes Lua messages and hashes.", UI_WHITE);
        if (allowed) line(c, 108, "Turning off clears pending reports.", 0xffbc9b);
        action = allowed ? "Turn off" : "Enable...";
    } else {
        line(c, 20, "Could not save your choice", 0x91ead6);
        line(c, 55, "Check available disk space.", UI_WHITE);
    }
    for (int i = 0; i < 2; i++) {
        int x = left + 8 + i * box / 2;
        ui_panel(&c, x, top + 137, box / 2 - 16, 30, 0, 4, i ? 0x126b64 : 0x28455d, i ? 0x7be6d0 : 0x568299,
                 255);
        ui_text(&c, x + 10, top + 145, i ? action : cancel, UI_WHITE, UI_INK, UI_FONT_MEDIUM, 1);
    }
}
