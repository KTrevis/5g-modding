/* Each exported check runs through a real Wasm import in the browser worker.
 * These are interface tests, including paths not enabled in the web UI. */
#include <fcntl.h>
#include <stdint.h>
#include <string.h>
#include <unistd.h>
#include <wasi/api.h>
#include "picker.h"
#include "wasm_host.h"

#define CHECK(name) __attribute__((export_name("check_" #name))) int check_##name(void)
#define UNSUPPORTED(call) ((call) == __WASI_ERRNO_NOSYS)
#define PATH "profile/saves/probe.bin"
static uint8_t bytes[128];
static const __wasi_ciovec_t data = { (const uint8_t *)"ABC", 3 };

static int sample(void)
{
    return open("/" PATH, O_CREAT | O_TRUNC | O_RDWR, 0600);
}

CHECK(clock_res_get)
{
    __wasi_timestamp_t resolution = 0;
    return __wasi_clock_res_get(__WASI_CLOCKID_MONOTONIC, &resolution) == 0 && resolution > 0;
}
CHECK(sched_yield) { return __wasi_sched_yield() == 0; }
CHECK(poll_oneoff)
{
    __wasi_subscription_t sub = {0};
    __wasi_event_t event = {0};
    __wasi_size_t count = 0;
    sub.userdata = 42;
    sub.u.tag = __WASI_EVENTTYPE_CLOCK;
    sub.u.u.clock.id = __WASI_CLOCKID_MONOTONIC;
    sub.u.u.clock.timeout = 1000000;
    return __wasi_poll_oneoff(&sub, &event, 1, &count) == 0 && count == 1
        && event.userdata == 42 && event.type == __WASI_EVENTTYPE_CLOCK && event.error == 0;
}
CHECK(fd_filestat_set_size)
{
    int fd = sample();
    return fd >= 0 && write(fd, "abc", 3) == 3 && ftruncate(fd, 1) == 0
        && ftruncate(fd, 4) == 0 && lseek(fd, 0, SEEK_CUR) == 3
        && pread(fd, bytes, 4, 0) == 4 && !memcmp(bytes, "a\0\0\0", 4);
}
CHECK(fd_pwrite)
{
    int fd = sample();
    return fd >= 0 && write(fd, "abcd", 4) == 4 && pwrite(fd, "x", 1, 1) == 1
        && lseek(fd, 0, SEEK_CUR) == 4 && pread(fd, bytes, 4, 0) == 4 && !memcmp(bytes, "axcd", 4);
}
CHECK(fd_renumber)
{
    int fd = sample();
    int other = open("/profile/saves/other", O_CREAT | O_RDWR, 0600);
    return fd >= 0 && other >= 0 && write(fd, "x", 1) == 1
        && __wasi_fd_renumber(fd, other) == 0 && pread(other, bytes, 1, 0) == 1
        && bytes[0] == 'x' && close(fd) == -1;
}

/* The native host returns ENOSYS for these capabilities. */
CHECK(fd_advise) { return UNSUPPORTED(__wasi_fd_advise(sample(), 0, 1, __WASI_ADVICE_NORMAL)); }
CHECK(fd_allocate) { return UNSUPPORTED(__wasi_fd_allocate(sample(), 0, 4)); }
CHECK(fd_fdstat_set_rights) { return UNSUPPORTED(__wasi_fd_fdstat_set_rights(sample(), __WASI_RIGHTS_FD_READ, 0)); }
CHECK(fd_filestat_set_times) { return UNSUPPORTED(__wasi_fd_filestat_set_times(sample(), 0, 0, __WASI_FSTFLAGS_MTIM_NOW)); }
CHECK(path_filestat_set_times)
{
    return sample() >= 0 && UNSUPPORTED(__wasi_path_filestat_set_times(3, 0, PATH, 0, 0, __WASI_FSTFLAGS_MTIM_NOW));
}
CHECK(path_symlink) { return UNSUPPORTED(__wasi_path_symlink(PATH, 3, "profile/saves/link")); }
CHECK(path_readlink)
{
    __wasi_size_t n;
    return UNSUPPORTED(__wasi_path_readlink(3, PATH, bytes, sizeof bytes, &n));
}
CHECK(sock_accept)
{
    __wasi_fd_t fd;
    return UNSUPPORTED(__wasi_sock_accept(4, 0, &fd));
}
CHECK(sock_recv)
{
    __wasi_size_t n;
    __wasi_roflags_t flags;
    __wasi_iovec_t buf = { bytes, sizeof bytes };
    return UNSUPPORTED(__wasi_sock_recv(4, &buf, 1, 0, &n, &flags));
}
CHECK(sock_send)
{
    __wasi_size_t n;
    return UNSUPPORTED(__wasi_sock_send(4, &data, 1, 0, &n));
}
CHECK(sock_shutdown) { return UNSUPPORTED(__wasi_sock_shutdown(4, __WASI_SDFLAGS_WR)); }

CHECK(pick_rom)
{
    char out[128] = {0};
    return bw_pick_rom(NULL, "Choose ROM", out, sizeof out) == BW_PICK_UNAVAILABLE && out[0];
}
CHECK(pick_save)
{
    char out[128] = {0};
    return bw_pick_save(NULL, BW_PICK_SAVE_IMPORT, "Import", "", "", out, sizeof out) == BW_PICK_UNAVAILABLE && out[0];
}
CHECK(console_open) { bw_host_console_open(); return 1; }

CHECK(single_module)
{
    return bw_host_game_given() == 0 && bw_host_game_next(1, 1) == 0;
}
CHECK(single_thread)
{
    return bw_host_cpu_count() == 1 && bw_host_cores() == 1 && bw_host_carried() == 1
        && bw_host_crew_give(0, 0, NULL, 0) == 0;
}
CHECK(discord)
{
    bw_host_discord_set("{}");
    bw_host_discord_stop();
    return bw_host_discord_available() == 0;
}
CHECK(speech)
{
    bw_host_speech_say("Hello", 1);
    bw_host_speech_hush();
    return bw_host_speech_there() == 0 && bw_host_speech_asked() == 0 && bw_host_speech_open() == 0;
}
CHECK(pad)
{
    char name[128] = {0};
    return bw_host_pad_learn(BW_PAD_LEARN_LOOK, name, sizeof name) == 0 && bw_host_test_pad("add") == -1;
}
CHECK(sun_data)
{
    uint8_t out = 42;
    return bw_host_sun_data(0, &out, sizeof out) == -1 && out == 42;
}

static void record(void *ctx, unsigned i)
{
    ((unsigned *)ctx)[i]++;
}
CHECK(par_run)
{
    unsigned visits[3] = {0};
    bw_host_par_run((unsigned)(uintptr_t)record, visits, 3);
    return visits[0] == 1 && visits[1] == 1 && visits[2] == 1;
}

/* WAMR cannot create threaded timers in the single-threaded web runtime. */
__attribute__((import_module("env"), import_name("os_cond_init"))) int os_cond_init(void *);
__attribute__((import_module("env"), import_name("os_cond_destroy"))) int os_cond_destroy(void *);
CHECK(os_cond_init) { return os_cond_init(bytes) != 0; }
CHECK(os_cond_destroy) { return os_cond_destroy(bytes) != 0; }
