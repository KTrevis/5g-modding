/*
 * sdk/save_tidy.c -- a saves folder put in order (save_tidy.h).
 */

#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>

#include "mod_state.h"
#include "save.h"
#include "plat_dir.h"
#include "plat_save.h"
#include "save_layout.h"
#include "save_tidy.h"

#define PATH_MAX_LEN 600
#define LINE_MAX_LEN 256

/* ------------------------------------------------------------------ */
/* Whether an image holds a save                                       */
/* ------------------------------------------------------------------ */

/* The backup image as the game writes it: save_layout.h. */
#define FOOTER       (COPY_SIZE - 0x10u)

/* CRC-16/CCITT from 0xFFFF (the game's MATH_CalcCRC16CCITT). */
static unsigned crc16(const u8 *p, size_t n)
{
    unsigned c = 0xFFFFu;
    size_t i;
    int b;

    for (i = 0; i < n; i++) {
        c ^= (unsigned)p[i] << 8;
        for (b = 0; b < 8; b++) {
            c = (c & 0x8000u) ? ((c << 1) ^ 0x1021u) : (c << 1);
        }
        c &= 0xFFFFu;
    }
    return c;
}

static unsigned le16(const u8 *p)
{
    return (unsigned)p[0] | ((unsigned)p[1] << 8);
}

static u32 le32(const u8 *p)
{
    return (u32)p[0] | ((u32)p[1] << 8) | ((u32)p[2] << 16) | ((u32)p[3] << 24);
}

static int copy_holds(const u8 *c)
{
    return le32(c + FOOTER + 4) == COPY_SIZE && le16(c + FOOTER + 0xE) == crc16(c + CRC_TABLE, FOOTER - CRC_TABLE);
}

static int system_holds(const u8 *c)
{
    unsigned want = le16(c + CRC_TABLE + SYSTEM_ID * 2);

    return le16(c + SYSTEM_AT + SYSTEM_SIZE + 2) == want && crc16(c + SYSTEM_AT, SYSTEM_SIZE) == want;
}

int bw_save_bytes_loadable(const u8 *image, size_t size)
{
    const u8 *copies[2];
    int n = 0, i;

    if (image == NULL || size < SECOND_COPY + COPY_SIZE) {
        return 0;
    }
    if (copy_holds(image)) {
        copies[n++] = image;
    }
    if (copy_holds(image + SECOND_COPY)) {
        copies[n++] = image + SECOND_COPY;
    }
    if (n == 0) {
        return 0;                       /* no copy the game takes */
    }
    if (n == 2 && le32(copies[1] + FOOTER) > le32(copies[0] + FOOTER)) {
        const u8 *t = copies[0];        /* the newer copy first */

        copies[0] = copies[1];
        copies[1] = t;
    }
    for (i = 0; i < n; i++) {
        if (system_holds(copies[i])) {
            return copies[i][SYSTEM_AT + SYSTEM_ACTIVE] == 0;
        }
    }
    return 1;                           /* not sure: it stays a save */
}

int bw_save_image_loadable(const char *path)
{
    FILE *f;
    u8 *buf;
    long size;
    int r;

    if (path == NULL || (f = fopen(path, "rb")) == NULL) {
        return -1;
    }
    if (fseek(f, 0, SEEK_END) != 0 || (size = ftell(f)) < 0 || fseek(f, 0, SEEK_SET) != 0) {
        fclose(f);
        return -1;
    }
    if ((unsigned long)size < SECOND_COPY + COPY_SIZE) {
        fclose(f);
        return 0;                       /* empty or cut short: no save */
    }
    buf = (u8 *)malloc((size_t)size);
    if (buf == NULL) {
        fclose(f);
        return -1;
    }
    r = fread(buf, 1, (size_t)size, f) == (size_t)size ? bw_save_bytes_loadable(buf, (size_t)size) : -1;
    fclose(f);
    free(buf);
    return r;
}

/* ------------------------------------------------------------------ */
/* The folder                                                          */
/* ------------------------------------------------------------------ */

static void say(char *note, size_t n, const char *fmt, ...)
{
    va_list ap;

    if (note != NULL && n > 0) {
        va_start(ap, fmt);
        vsnprintf(note, n, fmt, ap);
        va_end(ap);
    }
}

static int join(char *out, size_t n, const char *dir, const char *name)
{
    int w = snprintf(out, n, "%s/%s", dir, name);

    return (w < 0 || (size_t)w >= n) ? -1 : 0;
}

/* A slot's file, relative to the folder: slot 1 is pokeblack.sav, slot n
 * slots/save<n>.sav (save_slots.c). */
static void slot_rel(int n, char *out, size_t size)
{
    if (n == 1) {
        snprintf(out, size, "pokeblack.sav");
    } else {
        snprintf(out, size, "slots/save%d.sav", n);
    }
}

static int exists(const char *saves, const char *rel)
{
    char p[PATH_MAX_LEN];

    return join(p, sizeof p, saves, rel) == 0 && bw_plat_path_kind(p) != BW_PATH_NONE;
}

static long mtime_of(const char *saves, const char *rel)
{
    char p[PATH_MAX_LEN];
    struct stat st;

    return join(p, sizeof p, saves, rel) == 0 && stat(p, &st) == 0 ? (long)st.st_mtime : 0;
}

/* A growing list of ints. */
typedef struct Ints {
    int *v;
    int n, cap;
} Ints;

static int ints_add(Ints *l, int x)
{
    if (l->n == l->cap) {
        int cap = l->cap ? l->cap * 2 : 16;
        int *v = (int *)realloc(l->v, (size_t)cap * sizeof *v);

        if (v == NULL) {
            return -1;
        }
        l->v = v;
        l->cap = cap;
    }
    l->v[l->n++] = x;
    return 0;
}

static int ints_has(const Ints *l, int x)
{
    int i;

    for (i = 0; i < l->n; i++) {
        if (l->v[i] == x) {
            return 1;
        }
    }
    return 0;
}

static int cmp_int(const void *a, const void *b)
{
    int x = *(const int *)a, y = *(const int *)b;

    return (x > y) - (x < y);
}

/* "<prefix><n><suffix>" with nothing after: n, else 0. */
static int number_in(const char *name, const char *prefix, const char *suffix)
{
    size_t lp = strlen(prefix), ls = strlen(suffix), ln = strlen(name);
    const char *p;
    long v = 0;

    if (ln <= lp + ls || strncmp(name, prefix, lp) != 0 || strcmp(name + ln - ls, suffix) != 0) {
        return 0;
    }
    for (p = name + lp; p < name + ln - ls; p++) {
        if (*p < '0' || *p > '9' || v > 100000000L) {
            return 0;
        }
        v = v * 10 + (*p - '0');
    }
    return (name[lp] == '0') ? 0 : (int)v;
}

typedef struct Scan {
    Ints *list;
    const char *prefix, *suffix;
} Scan;

static int scan_entry(void *ctx, const char *name)
{
    Scan *s = (Scan *)ctx;
    int n = number_in(name, s->prefix, s->suffix);

    if (n > 0) {
        (void)ints_add(s->list, n);
    }
    return 0;
}

/* The numbers of the files "<prefix><n><suffix>" in `dir` (relative). */
static void scan_numbers(const char *saves, const char *dir, const char *prefix, const char *suffix, Ints *out)
{
    char p[PATH_MAX_LEN];
    Scan s;

    s.list = out;
    s.prefix = prefix;
    s.suffix = suffix;
    if (join(p, sizeof p, saves, dir) == 0 && bw_plat_path_kind(p) == BW_PATH_DIR) {
        (void)bw_plat_list_dir(p, scan_entry, &s);
    }
}

/* ------------------------------------------------------------------ */
/* The plan                                                            */
/* ------------------------------------------------------------------ */

typedef struct Move {
    char from[200], to[200];
} Move;

typedef struct Plan {
    Move *moves;
    int nmoves, cap;
    char *games;            /* the lines games/games.ini ends with ("" none new) */
    size_t games_len, games_cap;
    int slot;               /* slot.txt's new number; 0: as it is */
    int retire;             /* games.ini to games.ini.moved */
    char retire_to[96];
    int to_pool, set_aside, renumbered;
} Plan;

static int plan_move(Plan *p, const char *from, const char *to)
{
    if (p->nmoves == p->cap) {
        int cap = p->cap ? p->cap * 2 : 16;
        Move *m = (Move *)realloc(p->moves, (size_t)cap * sizeof *m);

        if (m == NULL) {
            return -1;
        }
        p->moves = m;
        p->cap = cap;
    }
    snprintf(p->moves[p->nmoves].from, sizeof p->moves[0].from, "%s", from);
    snprintf(p->moves[p->nmoves].to, sizeof p->moves[0].to, "%s", to);
    p->nmoves++;
    return 0;
}

static int plan_games_line(Plan *p, const char *line)
{
    size_t n = strlen(line);

    if (p->games_len + n + 2 > p->games_cap) {
        size_t cap = (p->games_cap ? p->games_cap * 2 : 1024) + n;
        char *g = (char *)realloc(p->games, cap);

        if (g == NULL) {
            return -1;
        }
        p->games = g;
        p->games_cap = cap;
    }
    memcpy(p->games + p->games_len, line, n);
    p->games_len += n;
    p->games[p->games_len++] = '\n';
    p->games[p->games_len] = '\0';
    return 0;
}

static void plan_free(Plan *p)
{
    free(p->moves);
    free(p->games);
    memset(p, 0, sizeof *p);
}

/* A name in `dir` that is free on the disk and in the plan: "<base><ext>",
 * else "<base>-2<ext>", "<base>-3<ext>" and on. */
static void free_name(const char *saves, const Plan *p, const char *dir, const char *base, const char *ext,
                      char *out, size_t size)
{
    int k, i, taken;

    for (k = 1;; k++) {
        if (k == 1) {
            snprintf(out, size, "%s/%s%s", dir, base, ext);
        } else {
            snprintf(out, size, "%s/%s-%d%s", dir, base, k, ext);
        }
        taken = exists(saves, out);
        for (i = 0; !taken && i < p->nmoves; i++) {
            taken = strcmp(p->moves[i].to, out) == 0;
        }
        if (!taken) {
            return;
        }
    }
}

static int read_slot_txt(const char *saves)
{
    char path[PATH_MAX_LEN];
    FILE *f;
    int n = 1;

    if (join(path, sizeof path, saves, "slot.txt") == 0 && (f = fopen(path, "rb")) != NULL) {
        if (fscanf(f, "%d", &n) != 1 || n == 0) {
            n = 1;
        }
        fclose(f);
    }
    return n;
}

/* The lines of a games.ini: (slot, the rest of the line after the slot). */
typedef struct Rec {
    int slot;
    char rest[LINE_MAX_LEN];
} Rec;

static int read_records(const char *saves, const char *rel, Rec **out, int *count)
{
    char path[PATH_MAX_LEN], line[LINE_MAX_LEN];
    FILE *f;
    int cap = 0;

    *out = NULL;
    *count = 0;
    if (join(path, sizeof path, saves, rel) != 0 || (f = fopen(path, "rb")) == NULL) {
        return 0;
    }
    while (fgets(line, sizeof line, f) != NULL) {
        char *rest = line;
        long n;

        if (line[0] == '#') {
            continue;
        }
        n = strtol(line, &rest, 10);
        if (rest == line || n < 1 || n > 100000000L) {
            continue;
        }
        rest[strcspn(rest, "\r\n")] = '\0';
        if (*count == cap) {
            Rec *r;

            cap = cap ? cap * 2 : 16;
            r = (Rec *)realloc(*out, (size_t)cap * sizeof *r);
            if (r == NULL) {
                fclose(f);
                return -1;
            }
            *out = r;
        }
        (*out)[*count].slot = (int)n;
        snprintf((*out)[*count].rest, sizeof (*out)[0].rest, "%s", rest);
        (*count)++;
    }
    fclose(f);
    return 0;
}

/* ------------------------------------------------------------------ */
/* The saves' per-save mod files                                       */
/* ------------------------------------------------------------------ */

static int legacy_state_name(const char *rel, char *out, size_t size)
{
    size_t n = strlen(rel), i;

    if (n > 4 && strcmp(rel + n - 4, ".sav") == 0) {
        n -= 4;
    }
    if (n == 0 || n + 1 > size || n >= 64) {
        return -1;
    }
    for (i = 0; i < n; i++) {
        char c = rel[i];

        out[i] = (char)(c == '/' || c == '\\' ? '-'
                        : (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '-'
                              || c == '_' ? c : '_');
    }
    out[n] = '\0';
    return 0;
}

int bw_save_state_name(const char *rel, char *out, size_t size)
{
    const char prefix[] = "multiplayer/games/";
    const char *game, *end;

    /* A space and an underscore both used to become '_'. Leave the old,
     * potentially shared file alone and give BOTH spellings new names.
     * Hex also fits a full 23-byte game name and its backup number. */
    if (strncmp(rel, prefix, sizeof prefix - 1) == 0 &&
        (end = strchr(game = rel + sizeof prefix - 1, '/')) != NULL &&
        (strcmp(end, "/host.sav") == 0 || number_in(end, "/host-before-restore-", ".sav") > 0) &&
        (strspn(game, "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-") < (size_t)(end - game)
         || strlen(rel) - 4 >= 64)) {
        static const char hex[] = "0123456789abcdef";
        char key[64] = "mp-";
        size_t used = 3;
        int k = number_in(end, "/host-before-restore-", ".sav"), n;

        for (; game < end; game++) {
            unsigned c = (unsigned char)*game;

            if (used + 2 >= sizeof key) {
                return -1;
            }
            key[used++] = hex[c >> 4];
            key[used++] = hex[c & 15];
        }
        n = snprintf(key + used, sizeof key - used, "-host-%d", k);
        if (n < 0 || used + (size_t)n >= sizeof key || used + (size_t)n >= size) {
            return -1;
        }
        memcpy(out, key, used + (size_t)n + 1);
        return 0;
    }
    return legacy_state_name(rel, out, size);
}

/*
 * The per-save layer keeps a mod's data for a save in
 * mods/<namespace>/<the save's name>.bin (and files it moved aside,
 * <name>.bin.<suffix>).  A save that moves takes its files along: each
 * move of a save is followed in the plan by the moves of its files, and a
 * file already at a new name (left by a save that is gone) is moved aside
 * first, to aside-<name>, never written over.
 *
 * Until the saves named their files, every save used "pokeblack": such a
 * file goes to the save it was written with, when that is one save other
 * than pokeblack.sav (its header's save_check is that save's checksum,
 * the layer's rule: the CRC-32 of the chip's 512 KB with the save's bytes
 * first).  A file of no other save stays pokeblack.sav's.
 */
typedef struct StateFile {
    char ns[72], name[128];
} StateFile;

typedef struct StateFiles {
    StateFile *v;
    int n, cap;
    const char *ns;             /* (the listing: the folder being read) */
} StateFiles;

static int state_file_add(StateFiles *l, const char *ns, const char *name)
{
    if (strlen(ns) >= sizeof l->v[0].ns || strlen(name) >= sizeof l->v[0].name) {
        return 0;               /* (no name the layer writes) */
    }
    if (l->n == l->cap) {
        int cap = l->cap ? l->cap * 2 : 32;
        StateFile *v = (StateFile *)realloc(l->v, (size_t)cap * sizeof *v);

        if (v == NULL) {
            return -1;
        }
        l->v = v;
        l->cap = cap;
    }
    snprintf(l->v[l->n].ns, sizeof l->v[0].ns, "%s", ns);
    snprintf(l->v[l->n].name, sizeof l->v[0].name, "%s", name);
    l->n++;
    return 0;
}

static int list_state_file(void *ctx, const char *name)
{
    StateFiles *l = (StateFiles *)ctx;

    if (strstr(name, ".bin") != NULL && strpbrk(name, "\t\r\n") == NULL) {
        return state_file_add(l, l->ns, name);
    }
    return 0;
}

typedef struct StateDirs {
    const char *saves;
    StateFiles *files;
} StateDirs;

static int list_state_dir(void *ctx, const char *name)
{
    StateDirs *d = (StateDirs *)ctx;
    char p[PATH_MAX_LEN];

    if (strpbrk(name, "\t\r\n") != NULL) {
        return 0;
    }
    if (snprintf(p, sizeof p, "%s/mods/%s", d->saves, name) >= (int)sizeof p) {
        return -1;
    }
    if (bw_plat_path_kind(p) != BW_PATH_DIR) {
        return 0;
    }
    d->files->ns = name;
    return bw_plat_list_dir(p, list_state_file, d->files);
}

static int state_files(const char *saves, StateFiles *files)
{
    StateDirs dirs = {saves, files};
    char path[PATH_MAX_LEN];

    if (join(path, sizeof path, saves, "mods") != 0) {
        return -1;
    }
    return bw_plat_path_kind(path) == BW_PATH_NONE ? 0 : bw_plat_list_dir(path, list_state_dir, &dirs);
}

static int state_file_at(const StateFiles *l, const char *ns, const char *name)
{
    int i;

    for (i = 0; i < l->n; i++) {
        if (strcmp(l->v[i].ns, ns) == 0 && strcmp(l->v[i].name, name) == 0) {
            return i;
        }
    }
    return -1;
}

/* One file's move in the plan, and in the list that stands for the folder
 * as the plan leaves it. */
static int plan_state_move(Plan *p, StateFiles *l, int i, const char *to_name)
{
    char from[200], to[200];

    if (snprintf(from, sizeof from, "mods/%s/%s", l->v[i].ns, l->v[i].name) >= (int)sizeof from
        || snprintf(to, sizeof to, "mods/%s/%s", l->v[i].ns, to_name) >= (int)sizeof to
        || strlen(to_name) >= sizeof l->v[i].name) {
        return 0;               /* (a name too long to be one of the layer's) */
    }
    if (plan_move(p, from, to) != 0) {
        return -1;
    }
    snprintf(l->v[i].name, sizeof l->v[i].name, "%s", to_name);
    return 0;
}

/* The files of the save named `from` (stem) to the save named `to`. */
static int plan_state_follow(Plan *p, StateFiles *l, const char *from, const char *to)
{
    size_t lf = strlen(from);
    int i;

    for (i = 0; i < l->n; i++) {
        const char *rest = l->v[i].name + lf;
        char want[160];
        int j;

        if (strncmp(l->v[i].name, from, lf) != 0 || strncmp(rest, ".bin", 4) != 0 || (rest[4] != '\0' && rest[4] != '.')
            || snprintf(want, sizeof want, "%s%s", to, rest) >= (int)sizeof want) {
            continue;
        }
        if ((j = state_file_at(l, l->v[i].ns, want)) >= 0) {
            char aside[200];
            int k;

            for (k = 1;; k++) {             /* a file a gone save left there: aside, not written over */
                if (k == 1) {
                    snprintf(aside, sizeof aside, "aside-%s", want);
                } else {
                    snprintf(aside, sizeof aside, "aside-%d-%s", k, want);
                }
                if (state_file_at(l, l->v[j].ns, aside) < 0) {
                    break;
                }
            }
            if (plan_state_move(p, l, j, aside) != 0) {
                return -1;
            }
        }
        if (plan_state_move(p, l, i, want) != 0) {
            return -1;
        }
    }
    return 0;
}

extern u32 bw_mod_savedata_crc(const void *data, u32 size)
#if defined(__GNUC__) || defined(__clang__)
    __attribute__((weak))
#endif
    ;
extern u32 bw_mod_savedata_image_check(const void *save, u32 len, u32 chip_size)
#if defined(__GNUC__) || defined(__clang__)
    __attribute__((weak))
#endif
    ;

#define CHIP_SIZE 0x80000u

/* The layer's checksum of a save file (its save_check), or 0 when it
 * cannot be read. */
static u32 save_file_check(const char *saves, const char *rel)
{
    char path[PATH_MAX_LEN];
    u8 *chip;
    FILE *f;
    u32 crc = 0;

    if (bw_mod_savedata_image_check == NULL || join(path, sizeof path, saves, rel) != 0 ||
        (f = fopen(path, "rb")) == NULL) {
        return 0;
    }
    if ((chip = (u8 *)malloc(CHIP_SIZE)) != NULL) {
        size_t got = fread(chip, 1, CHIP_SIZE, f);

        crc = got > 0 && !ferror(f) ? bw_mod_savedata_image_check(chip, (u32)got, CHIP_SIZE) : 0;
        free(chip);
    }
    fclose(f);
    return crc;
}

/* The header's save_check of a state file (mods/<ns>/<name>), 0 when there
 * is none. */
static u32 state_file_check(const char *saves, const char *ns, const char *name)
{
    char path[PATH_MAX_LEN];
    u8 head[BW_MOD_STATE_HEADER_SIZE];
    FILE *f;
    u32 check = 0;

    if (snprintf(path, sizeof path, "%s/mods/%s/%s", saves, ns, name) >= (int)sizeof path
        || (f = fopen(path, "rb")) == NULL) {
        return 0;
    }
    if (fread(head, 1, sizeof head, f) == sizeof head && le32(head) == BW_MOD_STATE_MAGIC) {
        check = le32(head + 20);
    }
    fclose(f);
    return check;
}

/* A successful migration (even one with no mod data) is final. In
 * particular, clearing a game's progress must not cause another copy of
 * the same image in a solo slot to donate its progress on every load. */
static void claim_marker(const char *name, char *out, size_t size)
{
    snprintf(out, size, "mods/.%s.claimed", name);
}

static int copy_state_file(const char *saves, const StateFile *file, const char *dest, u32 check)
{
    char path[PATH_MAX_LEN];
    long len;
    u8 *data;
    int ok;

    if (snprintf(path, sizeof path, "%s/mods/%s/%s", saves, file->ns, file->name) >= (int)sizeof path ||
        (len = bw_save_read(path, NULL, 0)) < BW_MOD_STATE_HEADER_SIZE ||
        len > BW_MOD_STATE_HEADER_SIZE + BW_MOD_SAVEDATA_MAX_PAYLOAD ||
        (data = (u8 *)malloc((size_t)len)) == NULL) {
        return -1;
    }
    ok = bw_save_read(path, data, (u32)len) == len && le32(data) == BW_MOD_STATE_MAGIC && le32(data + 20) == check &&
         le32(data + 8) <= (u32)len - BW_MOD_STATE_HEADER_SIZE && bw_mod_savedata_crc != NULL &&
         bw_mod_savedata_crc(data + BW_MOD_STATE_HEADER_SIZE, le32(data + 8)) == le32(data + 12) &&
         join(path, sizeof path, saves, dest) == 0 &&
         bw_save_write_atomic(path, data, (u32)len) == 0;
    free(data);
    return ok ? 0 : -1;
}

/* A pending write is recovered over the committed file. Select one source
 * for both, even if several saves have byte-for-byte identical chips. */
static int claim_namespace(const char *saves, const StateFile *files, int count,
                           const char *name, const char *legacy, u32 check)
{
    const StateFile *selected[2] = {NULL, NULL};
    char source[64] = "";
    int i, ambiguous = 0, copied = 0;

    for (i = 0; i < count; i++) {
        const StateFile *f = &files[i];
        const char *suffix = strchr(f->name, '.');
        char stem[64];
        int pending, specific;

        if (!suffix || (size_t)(suffix - f->name) >= sizeof stem) {
            continue;
        }
        pending = strcmp(suffix, ".bin.pending") == 0;
        if (!pending && strcmp(suffix, ".bin") != 0) {
            continue;
        }
        snprintf(stem, sizeof stem, "%.*s", (int)(suffix - f->name), f->name);
        if (strcmp(stem, name) == 0) {
            return 0;   /* never augment the game's own files from another save */
        }
        specific = strcmp(stem, legacy) == 0;
        if (!specific && (strcmp(source, legacy) == 0 ||
            (strcmp(stem, "pokeblack") != 0 && !number_in(stem, "slots-save", "") &&
             !number_in(stem, "games-game", "")))) {
            continue;
        }
        if (state_file_check(saves, f->ns, f->name) != check) {
            continue;
        }
        if (strcmp(source, stem) != 0) {
            if (*source && !specific) {
                ambiguous = 1;
                continue;
            }
            snprintf(source, sizeof source, "%s", stem);
            selected[0] = selected[1] = NULL;
            ambiguous = 0;
        }
        selected[pending] = f;
    }
    if (ambiguous) {
        fprintf(stderr, "eidos: save: multiple solo matches for %s/%s, keeping them separate\n", files->ns, name);
        return 0;
    }
    /* Preserve the newest write first if a migration is interrupted. */
    for (i = 1; i >= 0; i--) {
        const StateFile *f = selected[i];
        char to[180];

        if (f != NULL) {
            snprintf(to, sizeof to, "mods/%s/%s.bin%s", f->ns, name, i ? ".pending" : "");
            if (!exists(saves, to)) {
                if (copy_state_file(saves, f, to, check) != 0) {
                    return -1;
                }
                copied++;
            }
        }
    }
    return copied;
}

static int claim_state(const char *saves, const char *rel, const char *name, int mark)
{
    StateFiles l = {0};
    char path[PATH_MAX_LEN], legacy[80], marker[96];
    u32 check = 0;
    int i, end, copied = 0;

    if (exists(saves, "tidy.txt")) {
        return -1;    /* a pending move must finish before the game opens */
    }
    claim_marker(name, marker, sizeof marker);
    if (exists(saves, marker) || strstr(rel, "/host-before-restore-") != NULL ||
        (check = save_file_check(saves, rel)) == 0) {
        return 0;
    }
    if (legacy_state_name(rel, legacy, sizeof legacy) != 0 || state_files(saves, &l) != 0) {
        free(l.v);
        return -1;
    }
    /* list_state_dir appends one complete namespace at a time. */
    for (i = 0; i < l.n; i = end) {
        int moved;

        for (end = i + 1; end < l.n && strcmp(l.v[end].ns, l.v[i].ns) == 0; end++) {
        }
        moved = claim_namespace(saves, l.v + i, end - i, name, legacy, check);
        if (moved < 0) {
            free(l.v);
            return -1;
        }
        copied += moved;
    }
    free(l.v);
    if (mark && (join(path, sizeof path, saves, marker) != 0 || bw_save_write_atomic(path, "", 0) != 0)) {
        return -1;
    }
    return copied;
}

int bw_save_state_claim(const char *saves, const char *rel, const char *name)
{
    return claim_state(saves, rel, name, 1);
}

static int plan_state_files(const char *saves, Plan *p, const Ints *solo, const Ints *pool)
{
    StateFiles l = {0};
    StateDirs d;
    char path[PATH_MAX_LEN], from[160], to[160];
    int i, nsaves = solo->n + pool->n, m, nmoves = p->nmoves;
    u32 *checks = NULL;

    if (join(path, sizeof path, saves, "mods") != 0 || bw_plat_path_kind(path) != BW_PATH_DIR) {
        return 0;
    }
    d.saves = saves;
    d.files = &l;
    (void)bw_plat_list_dir(path, list_state_dir, &d);
    if (l.n == 0) {
        free(l.v);
        return 0;
    }
    /* the files all saves shared: to the save they were written with */
    for (i = 0; i < l.n; i++) {
        u32 want;
        int k, found = -1, many = 0;

        if (strcmp(l.v[i].name, "pokeblack.bin") != 0 || (want = state_file_check(saves, l.v[i].ns, "pokeblack.bin")) == 0) {
            continue;
        }
        if (checks == NULL) {
            if ((checks = (u32 *)calloc((size_t)(nsaves > 0 ? nsaves : 1), sizeof *checks)) == NULL) {
                free(l.v);
                return -1;
            }
            for (k = 0; k < nsaves; k++) {
                char rel[96];

                if (k < solo->n) {
                    slot_rel(solo->v[k], rel, sizeof rel);
                } else {
                    snprintf(rel, sizeof rel, "games/game%d.sav", pool->v[k - solo->n]);
                }
                checks[k] = save_file_check(saves, rel);
            }
        }
        for (k = 0; k < nsaves; k++) {
            if (checks[k] == want) {
                many += found >= 0;
                found = k;
            }
        }
        if (found < 0 || many > 0 || (found < solo->n && solo->v[found] == 1)) {
            continue;           /* pokeblack.sav's, or no single save's: it stays */
        }
        if (found < solo->n) {
            slot_rel(solo->v[found], from, sizeof from);
        } else {
            snprintf(from, sizeof from, "games/game%d.sav", pool->v[found - solo->n]);
        }
        if (bw_save_state_name(from, to, sizeof to) == 0 && state_file_at(&l, l.v[i].ns, strcat(to, ".bin")) < 0) {
            /* (first in the plan: the saves' own moves then take it along) */
            if (plan_state_move(p, &l, i, to) != 0) {
                free(checks);
                free(l.v);
                return -1;
            }
        }
    }
    free(checks);
    /* the moves just added go first: they name the files by the saves'
     * names before any save moves */
    if (p->nmoves > nmoves) {
        int added = p->nmoves - nmoves;
        Move *tmp = (Move *)malloc((size_t)added * sizeof *tmp);

        if (tmp == NULL) {
            free(l.v);
            return -1;
        }
        memcpy(tmp, p->moves + nmoves, (size_t)added * sizeof *tmp);
        memmove(p->moves + added, p->moves, (size_t)nmoves * sizeof *tmp);
        memcpy(p->moves, tmp, (size_t)added * sizeof *tmp);
        free(tmp);
    }
    /* each save's own move, then its files' (in the plan's order) */
    {
        Plan out = *p;
        Move *all = p->moves;
        int total = p->nmoves;

        out.moves = NULL;
        out.nmoves = out.cap = 0;
        for (m = 0; m < total; m++) {
            if (plan_move(&out, all[m].from, all[m].to) != 0) {
                free(out.moves);
                free(l.v);
                return -1;
            }
            if (strncmp(all[m].from, "mods/", 5) == 0) {
                continue;
            }
            if (bw_save_state_name(all[m].from, from, sizeof from) == 0
                && bw_save_state_name(all[m].to, to, sizeof to) == 0
                && plan_state_follow(&out, &l, from, to) != 0) {
                free(out.moves);
                free(l.v);
                return -1;
            }
        }
        free(p->moves);
        p->moves = out.moves;
        p->nmoves = out.nmoves;
        p->cap = out.cap;
    }
    free(l.v);
    return 0;
}

/* The plan for the folder as it is now: 0 made (maybe empty), -1 failed. */
static int make_plan(const char *saves, Plan *p)
{
    Ints solo = {0}, pool = {0}, keep = {0}, gone = {0};
    Rec *old = NULL, *have = NULL;
    int nold = 0, nhave = 0, i, k_next = 0, cur, cur_to = 0, newest = 0, stray = 0, first = 0;
    long newest_t = -1;
    char rel[96], to[96], line[LINE_MAX_LEN + 16];

    memset(p, 0, sizeof *p);
    /* the slots that hold a file */
    scan_numbers(saves, "slots", "save", ".sav", &solo);
    for (i = 0; i < solo.n; i++) {
        if (solo.v[i] == 1) {
            char abs_path[PATH_MAX_LEN];

            /* slots/save1.sav is no slot's file: a save the player put there */
            stray = join(abs_path, sizeof abs_path, saves, "slots/save1.sav") == 0 && bw_save_image_loadable(abs_path) == 1;
            solo.v[i] = solo.v[--solo.n];
            i--;
        }
    }
    if (exists(saves, "pokeblack.sav")) {
        (void)ints_add(&solo, 1);
    }
    qsort(solo.v, (size_t)solo.n, sizeof *solo.v, cmp_int);
    /* the games already in games/ and their lines */
    scan_numbers(saves, "games", "game", ".sav", &pool);
    if (read_records(saves, "games/games.ini", &have, &nhave) != 0
        || read_records(saves, "games.ini", &old, &nold) != 0) {
        goto fail;
    }
    for (i = 0; i < pool.n; i++) {
        k_next = pool.v[i] > k_next ? pool.v[i] : k_next;
    }
    for (i = 0; i < nhave; i++) {
        k_next = have[i].slot > k_next ? have[i].slot : k_next;
        snprintf(line, sizeof line, "%d%s", have[i].slot, have[i].rest);
        if (plan_games_line(p, line) != 0) {
            goto fail;
        }
    }
    cur = read_slot_txt(saves);
    /* 1. an older eidos's Multiplayer screen games: to games/ */
    for (i = 0; i < nold; i++) {
        int n = old[i].slot;

        if (!ints_has(&solo, n) || ints_has(&gone, n)) {
            continue;                   /* its save is not there: the line goes */
        }
        k_next++;
        slot_rel(n, rel, sizeof rel);
        snprintf(to, sizeof to, "games/game%d.sav", k_next);
        snprintf(line, sizeof line, "%d%s", k_next, old[i].rest);
        if (plan_move(p, rel, to) != 0 || plan_games_line(p, line) != 0 || ints_add(&gone, n) != 0) {
            goto fail;
        }
        if (n == cur) {
            cur_to = -k_next;
        }
        p->to_pool++;
    }
    if (nold > 0 || exists(saves, "games.ini")) {
        p->retire = 1;
        free_name(saves, p, ".", "games", ".ini.moved", p->retire_to, sizeof p->retire_to);
        memmove(p->retire_to, p->retire_to + 2, strlen(p->retire_to + 2) + 1);     /* (no "./") */
    }
    /* 2. the files that hold no save: to unreadable/ */
    for (i = 0; i < solo.n; i++) {
        int n = solo.v[i];
        char abs_path[PATH_MAX_LEN], base[32];

        if (ints_has(&gone, n)) {
            continue;
        }
        slot_rel(n, rel, sizeof rel);
        if (join(abs_path, sizeof abs_path, saves, rel) != 0) {
            goto fail;
        }
        if (bw_save_image_loadable(abs_path) != 0) {
            (void)ints_add(&keep, n);   /* a save, or a file not read: it stays */
            continue;
        }
        snprintf(base, sizeof base, "slot%d", n);
        free_name(saves, p, "unreadable", base, ".sav", to, sizeof to);
        if (plan_move(p, rel, to) != 0 || ints_add(&gone, n) != 0) {
            goto fail;
        }
        p->set_aside++;
    }
    /* 3. the player's slots/save1.sav: slot 1 when that is free, else after the others (4) */
    if (stray && !ints_has(&keep, 1)) {
        if (plan_move(p, "slots/save1.sav", "pokeblack.sav") != 0) {
            goto fail;
        }
        first = 1;
        newest = 1;
        newest_t = mtime_of(saves, "slots/save1.sav");
        cur_to = cur == 1 ? 1 : cur_to;
        p->renumbered++;
    }
    /* the saves left close up in their order */
    for (i = 0; i < keep.n; i++) {
        int n = keep.v[i], t = i + 1 + first;
        long mt;

        slot_rel(n, rel, sizeof rel);
        mt = mtime_of(saves, rel);
        if (mt > newest_t) {
            newest_t = mt;
            newest = t;
        }
        if (n == cur) {
            cur_to = t;
        }
        if (t == n) {
            continue;
        }
        slot_rel(t, to, sizeof to);
        if (plan_move(p, rel, to) != 0) {
            goto fail;
        }
        p->renumbered++;
    }
    /* 4. */
    if (stray && !first) {
        slot_rel(keep.n + 1, to, sizeof to);
        if (plan_move(p, "slots/save1.sav", to) != 0) {
            goto fail;
        }
        if (mtime_of(saves, "slots/save1.sav") > newest_t) {
            newest = keep.n + 1;
        }
        p->renumbered++;
    }
    /* slot.txt: the save it named, where it went */
    if (cur_to != 0) {
        p->slot = cur_to;
    } else if (ints_has(&gone, cur)) {
        p->slot = newest != 0 ? newest : 1;     /* its file was set aside */
    } else if (newest != 0 && (cur > 0 ? !ints_has(&solo, cur) : !ints_has(&pool, -cur))) {
        p->slot = newest;               /* its file is gone (the player deleted it) */
    }
    if (p->slot == cur) {
        p->slot = 0;
    }
    if (plan_state_files(saves, p, &solo, &pool) != 0) {
        goto fail;
    }
    free(solo.v);
    free(pool.v);
    free(keep.v);
    free(gone.v);
    free(old);
    free(have);
    return 0;
fail:
    free(solo.v);
    free(pool.v);
    free(keep.v);
    free(gone.v);
    free(old);
    free(have);
    plan_free(p);
    return -1;
}

static int plan_empty(const Plan *p)
{
    return p->nmoves == 0 && p->slot == 0 && !p->retire;
}

/* tidy.txt: the plan, one step a line, "end" last. */
static int plan_write(const char *saves, const Plan *p)
{
    char path[PATH_MAX_LEN];
    size_t cap = 256 + (size_t)p->nmoves * 420 + p->games_len * 2, n = 0;
    char *text = (char *)malloc(cap);
    const char *g;
    int i, r;

    if (text == NULL || join(path, sizeof path, saves, "tidy.txt") != 0) {
        free(text);
        return -1;
    }
    n += (size_t)snprintf(text + n, cap - n, "# the saves folder put in order (sdk/save_tidy.h)\n");
    for (i = 0; i < p->nmoves; i++) {
        /* Multiplayer game names can contain spaces. A tab separates
         * those paths, while older plans still use a single space. */
        const Move *m = &p->moves[i];
        char sep = strchr(m->from, ' ') || strchr(m->to, ' ') ? '\t' : ' ';

        n += (size_t)snprintf(text + n, cap - n, "move %s%c%s\n", m->from, sep, m->to);
    }
    for (g = p->games; g != NULL && *g != '\0';) {
        size_t len = strcspn(g, "\n");

        n += (size_t)snprintf(text + n, cap - n, "games %.*s\n", (int)len, g);
        g += len + (g[len] == '\n');
    }
    if (p->slot != 0) {
        n += (size_t)snprintf(text + n, cap - n, "slot %d\n", p->slot);
    }
    if (p->retire) {
        n += (size_t)snprintf(text + n, cap - n, "retire %s\n", p->retire_to);
    }
    n += (size_t)snprintf(text + n, cap - n, "counts %d %d %d\nend\n", p->to_pool, p->set_aside, p->renumbered);
    r = bw_save_write_atomic(path, text, (u32)n);
    free(text);
    return r;
}

/* The plan back from tidy.txt: 1 read, 0 none there, -1 not whole. */
static int plan_read(const char *saves, Plan *p)
{
    char path[PATH_MAX_LEN], line[LINE_MAX_LEN + 420];
    FILE *f;
    int ended = 0;

    memset(p, 0, sizeof *p);
    if (join(path, sizeof path, saves, "tidy.txt") != 0 || (f = fopen(path, "rb")) == NULL) {
        return 0;
    }
    while (fgets(line, sizeof line, f) != NULL) {
        line[strcspn(line, "\r\n")] = '\0';
        if (strncmp(line, "move ", 5) == 0) {
            char *from = line + 5, *to = strchr(from, '\t');

            if (to == NULL) {
                to = strchr(from, ' ');
            }
            if (to == NULL) {
                break;
            }
            *to++ = '\0';
            if (strlen(from) >= sizeof p->moves[0].from || strlen(to) >= sizeof p->moves[0].to ||
                plan_move(p, from, to) != 0) {
                break;
            }
        } else if (strncmp(line, "games ", 6) == 0) {
            (void)plan_games_line(p, line + 6);
        } else if (strncmp(line, "slot ", 5) == 0) {
            p->slot = atoi(line + 5);
        } else if (strncmp(line, "retire ", 7) == 0) {
            p->retire = 1;
            snprintf(p->retire_to, sizeof p->retire_to, "%s", line + 7);
        } else if (strncmp(line, "counts ", 7) == 0) {
            (void)sscanf(line + 7, "%d %d %d", &p->to_pool, &p->set_aside, &p->renumbered);
        } else if (strcmp(line, "end") == 0) {
            ended = 1;
        }
    }
    fclose(f);
    if (!ended) {
        plan_free(p);
        return -1;
    }
    return 1;
}

/* The folder a relative file is in, made. */
static int make_parent(const char *saves, const char *rel)
{
    char dir[PATH_MAX_LEN];
    const char *slash = strrchr(rel, '/');

    if (slash == NULL) {
        return 0;
    }
    if (snprintf(dir, sizeof dir, "%s/%.*s", saves, (int)(slash - rel), rel) >= (int)sizeof dir) {
        return -1;
    }
    return bw_plat_mkdirs(dir);
}

/* One move: done already when the file is at its new name and gone from
 * the old.  A file at the new name with the old one still there is never
 * written over: the step fails. */
static int do_move(const char *saves, const Move *m, char *note, size_t note_size)
{
    char from[PATH_MAX_LEN], to[PATH_MAX_LEN];
    int have_from, have_to;

    if (join(from, sizeof from, saves, m->from) != 0 || join(to, sizeof to, saves, m->to) != 0) {
        return -1;
    }
    have_from = bw_plat_path_kind(from) == BW_PATH_FILE;
    have_to = bw_plat_path_kind(to) != BW_PATH_NONE;
    if (!have_from) {
        return 0;                       /* moved before, or gone: nothing to do */
    }
    if (have_to) {
        say(note, note_size, "The saves were not put in order: %s is there already, and %s stays.", m->to, m->from);
        return -1;
    }
    if (make_parent(saves, m->to) != 0) {
        say(note, note_size, "The saves were not put in order: the folder of %s could not be made.", m->to);
        return -1;
    }
    /* (the move itself refuses a file that came at the new name since the
     * check above: never written over) */
    switch (bw_plat_move_new(from, to)) {
    case 0:
        return 0;
    case 1:
        say(note, note_size, "The saves were not put in order: %s is there already, and %s stays.", m->to, m->from);
        return -1;
    default:
        say(note, note_size, "The saves were not put in order: %s could not be moved to %s.", m->from, m->to);
        return -1;
    }
}

/*
 * tidy.step: how many of the plan's moves are done, written after each
 * one.  A name can come up twice in a plan (slot 2's file set aside, then
 * slot 3's save moved into slot 2), so a start that goes on must not judge
 * the done moves by the files: it goes on from the step.  A crash between
 * a move and its step leaves that one move to do again, and it is seen as
 * done (its file gone from the old name, at the new one).
 */
static int read_step(const char *saves)
{
    char path[PATH_MAX_LEN];
    FILE *f;
    int n = 0;

    if (join(path, sizeof path, saves, "tidy.step") == 0 && (f = fopen(path, "rb")) != NULL) {
        if (fscanf(f, "%d", &n) != 1 || n < 0) {
            n = 0;
        }
        fclose(f);
    }
    return n;
}

static int write_step(const char *saves, int n)
{
    char path[PATH_MAX_LEN], text[16];
    int w = snprintf(text, sizeof text, "%d\n", n);

    return join(path, sizeof path, saves, "tidy.step") == 0 ? bw_save_write_atomic(path, text, (u32)w) : -1;
}

static int plan_run(const char *saves, const Plan *p, char *note, size_t note_size)
{
    char path[PATH_MAX_LEN], to[PATH_MAX_LEN];
    /* EIDOS_TIDY_STOP_AFTER=n (docs/test-switches.md): a crash after n
     * moves, for the test that the next start goes on */
    const char *stop = getenv("EIDOS_TIDY_STOP_AFTER");
    int i, stop_after = stop != NULL && stop[0] != '\0' ? atoi(stop) : -1;

    for (i = read_step(saves); i < p->nmoves; i++) {
        if (i == stop_after) {
            say(note, note_size, "The saves were not put in order: stopped after %d moves (EIDOS_TIDY_STOP_AFTER).", i);
            return -1;
        }
        if (do_move(saves, &p->moves[i], note, note_size) != 0 || write_step(saves, i + 1) != 0) {
            return -1;
        }
    }
    if (p->games_len > 0) {
        size_t n = strlen("# the saves the Multiplayer screen made (sdk/save_games.h)\n");
        char *text = (char *)malloc(n + p->games_len + 1);
        int r;

        if (text == NULL || join(path, sizeof path, saves, "games") != 0 || bw_plat_mkdirs(path) != 0
            || join(path, sizeof path, saves, "games/games.ini") != 0) {
            free(text);
            return -1;
        }
        memcpy(text, "# the saves the Multiplayer screen made (sdk/save_games.h)\n", n);
        memcpy(text + n, p->games, p->games_len);
        r = bw_save_write_atomic(path, text, (u32)(n + p->games_len));
        free(text);
        if (r != 0) {
            return -1;
        }
    }
    if (p->slot != 0) {
        char text[16];
        int w = snprintf(text, sizeof text, "%d\n", p->slot);

        if (join(path, sizeof path, saves, "slot.txt") != 0 || bw_save_write_atomic(path, text, (u32)w) != 0) {
            return -1;
        }
    }
    if (p->retire && join(path, sizeof path, saves, "games.ini") == 0 && bw_plat_path_kind(path) == BW_PATH_FILE) {
        if (join(to, sizeof to, saves, p->retire_to) != 0 || bw_plat_move_new(path, to) != 0) {
            say(note, note_size, "The saves were not put in order: games.ini could not be kept as %s.", p->retire_to);
            return -1;
        }
    }
    return 0;
}

static int g_aside;             /* files the last tidying put into unreadable/ */

static int tidy_locked(const char *saves, char *note, size_t note_size)
{
    char path[PATH_MAX_LEN];
    Plan p;
    int r;

    r = plan_read(saves, &p);
    if (r < 0) {
        say(note, note_size, "The saves were not put in order: tidy.txt in %s is not whole.", saves);
        return -1;
    }
    if (r == 0) {
        if (make_plan(saves, &p) != 0) {
            say(note, note_size, "The saves in %s could not be read to put them in order.", saves);
            return -1;
        }
        if (plan_empty(&p)) {
            plan_free(&p);
            return 0;
        }
        /* (step 0 first: a step left by an older plan never counts for this one) */
        if (write_step(saves, 0) != 0 || plan_write(saves, &p) != 0) {
            plan_free(&p);
            say(note, note_size, "The saves were not put in order: tidy.txt could not be written in %s.", saves);
            return -1;
        }
    }
    if (plan_run(saves, &p, note, note_size) != 0) {
        plan_free(&p);
        if (note == NULL || note[0] == '\0') {
            say(note, note_size, "The saves in %s were not put in order; the next start goes on.", saves);
        }
        return -1;
    }
    if (join(path, sizeof path, saves, "tidy.txt") == 0) {
        (void)remove(path);
    }
    if (join(path, sizeof path, saves, "tidy.step") == 0) {
        (void)remove(path);         /* (only once the plan is gone) */
    }
    say(note, note_size,
        "The saves in %s were put in order: %d Multiplayer screen game(s) to games/, %d file(s) with no save "
        "set aside in unreadable/, %d save(s) numbered again.",
        saves, p.to_pool, p.set_aside, p.renumbered);
    g_aside = p.set_aside;
    plan_free(&p);
    return 1;
}

int bw_saves_tidy_aside(void)
{
    return g_aside;
}

int bw_saves_tidy(const char *saves, char *note, size_t note_size)
{
    void *lock;
    int r;

    say(note, note_size, "%s", "");
    if (saves == NULL || saves[0] == '\0' || bw_plat_path_kind(saves) != BW_PATH_DIR) {
        return 0;
    }
    /* one process at a time: another eidos (or the launcher's) at work on
     * the folder finishes it, and this one leaves it be */
    lock = bw_plat_lock_folder(saves);
    if (lock == NULL) {
        return 0;
    }
    r = tidy_locked(saves, note, note_size);
    bw_plat_unlock_folder(lock);
    return r;
}

/* A restore uses the same restartable sequence of non-overwriting moves
 * as the slot tidy. Stage every copy first, including the native image.
 * The old image leaves first and the new one arrives last, so a restart
 * can never open a new image while the old mod files are still in place. */
static int stage_copy(const char *saves, Plan *p, const char *to, const StateFile *file, u32 check,
                      const u8 *data, u32 size)
{
    char tmp[200], path[PATH_MAX_LEN];
    int k;

    /* A previous interrupted write may have left its own .tmp beside
     * the save. Its move to the backup must not consume our new copy. */
    for (k = 1; k < 1000; k++) {
        if (snprintf(tmp, sizeof tmp, k == 1 ? "%s.tmp" : "%s.tmp-%d", to, k) >= (int)sizeof tmp ||
            join(path, sizeof path, saves, tmp) != 0) {
            return -1;
        }
        if (bw_plat_path_kind(path) != BW_PATH_FILE) {
            break;
        }
    }
    if (k == 1000 || (file != NULL ? copy_state_file(saves, file, tmp, check) :
                                    bw_save_write_atomic(path, data, size)) != 0) {
        return -1;
    }
    if (plan_move(p, tmp, to) != 0) {
        (void)remove(path);
        return -1;
    }
    return 0;
}

static int has_state(const StateFiles *files, const char *name)
{
    int i;
    size_t n = strlen(name);

    for (i = 0; i < files->n; i++) {
        if (strncmp(files->v[i].name, name, n) == 0 && strncmp(files->v[i].name + n, ".bin", 4) == 0) {
            return 1;
        }
    }
    return 0;
}

/* With no image, retire a new game's leftover state (e.g. a host sent
 * "no save" after the guest's save was removed). Never delete it. */
static int replace_game(const char *saves, const char *name, const char *dst, const char *src,
                        const u8 *image, u32 size)
{
    StateFiles files = {0};
    Plan p = {0};
    char old[128], backup[96], marker[96], path[PATH_MAX_LEN], source[80];
    int i, k, stage = -1, rc = -1;
    void *lock = bw_plat_lock_folder(saves);

    if (lock == NULL) {
        return -1;
    }
    if (exists(saves, "tidy.txt") || (dst != NULL && exists(saves, dst) && claim_state(saves, dst, name, 0) < 0) ||
        state_files(saves, &files) != 0) {
        goto done;
    }
    for (k = 1; k < 1000; k++) {
        if (dst != NULL) {
            snprintf(old, sizeof old, "%.*s-before-restore-%d.sav", (int)strlen(dst) - 4, dst, k);
            if (bw_save_state_name(old, backup, sizeof backup) != 0) {
                goto done;
            }
            if (exists(saves, old)) {
                continue;
            }
        } else {
            snprintf(backup, sizeof backup, "aside-%d-%s", k, name);
        }
        if (!has_state(&files, backup)) {
            break;
        }
    }
    if (k == 1000) {
        goto done;
    }
    if (dst != NULL && exists(saves, dst)) {
        if (join(path, sizeof path, saves, dst) != 0 || bw_plat_path_kind(path) != BW_PATH_FILE ||
            plan_move(&p, dst, old) != 0) {
            goto done;
        }
    }
    if (plan_state_follow(&p, &files, name, backup) != 0) {
        goto done;
    }
    for (i = 0; i < p.nmoves; i++) {
        if (join(path, sizeof path, saves, p.moves[i].from) != 0 || bw_plat_path_kind(path) != BW_PATH_FILE) {
            goto done;
        }
    }
    stage = p.nmoves;
    if (src != NULL) {
        /* Match the exact bytes staged below, even if the source slot
         * has changed on disk since the Continue card was read. */
        u32 check = bw_mod_savedata_image_check != NULL ? bw_mod_savedata_image_check(image, size, CHIP_SIZE) : 0;
        size_t n;

        if (bw_save_state_name(src, source, sizeof source) != 0) {
            goto done;
        }
        n = strlen(source);
        for (i = 0; i < files.n; i++) {
            const StateFile *f = &files.v[i];
            char to[180];
            u32 stored;

            if (strncmp(f->name, source, n) != 0 ||
                (strcmp(f->name + n, ".bin") != 0 && strcmp(f->name + n, ".bin.pending") != 0)) {
                continue;
            }
            stored = state_file_check(saves, f->ns, f->name);
            if (!stored || !check) {
                goto done;
            }
            if (stored != check) {
                continue;   /* a file left by a different image of this slot */
            }
            snprintf(to, sizeof to, "mods/%s/%s%s", f->ns, name, f->name + n);
            if (stage_copy(saves, &p, to, f, check, NULL, 0) != 0) {
                goto done;
            }
        }
    }
    claim_marker(name, marker, sizeof marker);
    if ((!exists(saves, marker) && stage_copy(saves, &p, marker, NULL, 0, NULL, 0) != 0) ||
        (dst != NULL && stage_copy(saves, &p, dst, NULL, 0, image, size) != 0)) {
        goto done;
    }
    if (p.nmoves == 0) {
        rc = 0;
    } else if (write_step(saves, 0) == 0 && plan_write(saves, &p) == 0) {
        stage = -1;     /* the journal now owns the staged files */
        rc = tidy_locked(saves, NULL, 0) < 0 ? -1 : 0;
    }
done:
    if (stage >= 0) {
        for (i = stage; i < p.nmoves; i++) {
            if (join(path, sizeof path, saves, p.moves[i].from) == 0) {
                (void)remove(path);
            }
        }
    }
    plan_free(&p);
    free(files.v);
    bw_plat_unlock_folder(lock);
    return rc;
}

int bw_save_restore_game(const char *saves, const char *src, const char *game, const u8 *image, u32 size)
{
    char dst[96], name[64];

    if (strpbrk(game, "/\\\t\r\n") != NULL || strcmp(game, ".") == 0 || strcmp(game, "..") == 0 ||
        snprintf(dst, sizeof dst, "multiplayer/games/%s/host.sav", game) >= (int)sizeof dst ||
        bw_save_state_name(dst, name, sizeof name) != 0) {
        return -1;
    }
    return replace_game(saves, name, dst, src, image, size);
}

int bw_save_state_new_game(const char *saves, const char *name)
{
    return replace_game(saves, name, NULL, NULL, NULL, 0);
}
