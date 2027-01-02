/*
 * sdk/mod_table.c -- a mod's own data tables (mod_table.h).
 *
 * A table is a sorted array of (key, value) pairs and a default; a read is
 * a binary search.  The tables are read once, when the loader loads the
 * mod, and live until the mod list changes.
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "mod_table.h"
#ifdef EIDOS_LUA
#include "lua/game.h"
#include "mod_loader.h"
#endif
#include "vfs.h"
#include "vfs_sdat.h"

typedef struct TableEntry {
    s32 key;
    s32 value;
} TableEntry;

typedef struct ModTable {
    char        ns[96];
    char        name[BW_MOD_TABLE_NAME_MAX];
    BwModTableRow *entries;
    u32         count;
    s32         fallback;   /* the `default` line, or 0 */
} ModTable;

static ModTable g_tables[BW_MOD_TABLES_MAX];
static u32      g_table_count;
static u16      selected_rod;

/* The entries a file may hold: a key per species, item or zone is a few
 * thousand; this leaves room for a map of every u16. */
#define TABLE_ENTRIES_MAX 0x10000u

extern const char *bw_mod_savedata_namespace(void);

/* ------------------------------------------------------------------ */
/* Reading a file                                                      */
/* ------------------------------------------------------------------ */

static char *read_text(const char *path)
{
    FILE *f = fopen(path, "rb");
    long n;
    char *buf;

    if (f == NULL) {
        return NULL;
    }
    if (fseek(f, 0, SEEK_END) != 0 || (n = ftell(f)) < 0 || n > (1L << 24) ||
        fseek(f, 0, SEEK_SET) != 0) {
        fclose(f);
        return NULL;
    }
    buf = (char *)malloc((size_t)n + 1);
    if (buf == NULL) {
        fclose(f);
        return NULL;
    }
    if (fread(buf, 1, (size_t)n, f) != (size_t)n) {
        free(buf);
        fclose(f);
        return NULL;
    }
    buf[n] = '\0';
    fclose(f);
    return buf;
}

static int is_space(char c)
{
    return c == ' ' || c == '\t' || c == '\r';
}

/* A signed number, decimal or 0x hex, the whole of [s, e). */
static int parse_s32(const char *s, const char *e, s32 *out)
{
    int neg = 0;
    unsigned long long v = 0;
    unsigned base = 10;

    if (s < e && (*s == '-' || *s == '+')) {
        neg = *s == '-';
        s++;
    }
    if (e - s > 2 && s[0] == '0' && (s[1] == 'x' || s[1] == 'X')) {
        base = 16;
        s += 2;
    }
    if (s >= e) {
        return -1;
    }
    for (; s < e; s++) {
        unsigned d;

        if (*s >= '0' && *s <= '9') {
            d = (unsigned)(*s - '0');
        } else if (base == 16 && *s >= 'a' && *s <= 'f') {
            d = (unsigned)(*s - 'a' + 10);
        } else if (base == 16 && *s >= 'A' && *s <= 'F') {
            d = (unsigned)(*s - 'A' + 10);
        } else {
            return -1;
        }
        v = v * base + d;
        if (v > 0x80000000ull) {
            return -1;
        }
    }
    if (!neg && v > 0x7FFFFFFFull) {
        return -1;
    }
    *out = neg ? (s32)(0 - (s64)v) : (s32)v;
    return 0;
}

static int name_char(char c)
{
    return (c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z') || (c >= '0' && c <= '9') ||
           c == '_' || c == '-' || c == '.';
}

/* Whether [s, e) is a sequence's name: `<mod>:<seq>`, where a mod's name
 * may hold anything, or a name of the archive, which starts with no digit. */
static int is_sound_name(const char *s, const char *e)
{
    const char *p;

    if (s >= e) {
        return 0;
    }
    if (memchr(s, ':', (size_t)(e - s)) != NULL) {
        return *s != ':' && e[-1] != ':';
    }
    for (p = s; p < e; p++) {
        if (!name_char(*p)) {
            return 0;
        }
    }
    return !(*s >= '0' && *s <= '9') && *s != '-' && *s != '.';
}

/*
 * A value in [s, e): a number, or a sequence's name, which stands for its
 * number.  0, 1 for a name that is not there, -1 for anything else.  The
 * names are opened at the first name of the file (`*opened`).
 */
static int parse_value(const char *s, const char *e, struct BwSoundNames **names,
                       int *opened, s32 *out)
{
    char name[2 * BW_SDATM_NAME_MAX + 2];
    size_t n = (size_t)(e - s);
    int id;

    if (parse_s32(s, e, out) == 0) {
        return 0;
    }
    if (!is_sound_name(s, e) || n >= sizeof name) {
        return -1;
    }
    memcpy(name, s, n);
    name[n] = '\0';
    if (!*opened) {
        *opened = 1;
        *names = bw_vfs_sound_names_open(BW_SDATM_SEQ);
    }
    id = bw_vfs_sound_names_find(*names, name);
    if (id < 0) {
        return 1;
    }
    *out = id;
    return 0;
}

/*
 * Parse the text into `t`.  Duplicate keys: the later line wins.  qsort is
 * not stable, so the line number is the sort's tie-break, and a pass after
 * the sort keeps the last line of each run of one key.
 */
typedef struct LineEntry {
    s32 key;
    s32 value;
    u32 line;
} LineEntry;

static int cmp_line_entry(const void *a, const void *b)
{
    const LineEntry *x = (const LineEntry *)a;
    const LineEntry *y = (const LineEntry *)b;

    if (x->key != y->key) {
        return x->key < y->key ? -1 : 1;
    }
    return x->line < y->line ? -1 : (x->line > y->line ? 1 : 0);
}

static int parse_lines(const char *text, ModTable *t, const char *label,
                       const char *name, const char *path,
                       struct BwSoundNames **names)
{
    LineEntry *lines = NULL;
    u32 n = 0, cap = 0, lineno = 0, i, out;
    const char *p = text;
    int opened = 0;

    t->fallback = 0;
    while (*p != '\0') {
        const char *s = p, *e, *eq, *ke, *vs;
        s32 key, value;
        int known;

        while (*p != '\0' && *p != '\n') {
            p++;
        }
        e = p;
        if (*p == '\n') {
            p++;
        }
        lineno++;
        {
            const char *h = memchr(s, '#', (size_t)(e - s));

            if (h != NULL) {
                e = h;
            }
        }
        while (s < e && is_space(*s)) {
            s++;
        }
        while (e > s && is_space(e[-1])) {
            e--;
        }
        if (s == e) {
            continue;
        }
        eq = memchr(s, '=', (size_t)(e - s));
        if (eq == NULL) {
            fprintf(stderr, "mod %s: %s line %u: '=' is missing\n", label, path,
                    (unsigned)lineno);
            free(lines);
            return -1;
        }
        ke = eq;
        while (ke > s && is_space(ke[-1])) {
            ke--;
        }
        vs = eq + 1;
        while (vs < e && is_space(*vs)) {
            vs++;
        }
        known = parse_value(vs, e, names, &opened, &value);
        if (known < 0) {
            fprintf(stderr, "mod %s: %s line %u: the value is not a number or a song's name\n",
                    label, path, (unsigned)lineno);
            free(lines);
            return -1;
        }
        if (known > 0) {
            fprintf(stderr, "mod %s: table '%s' (%s line %u): %.*s = %.*s: there is no song of this name, "
                            "the line is left out\n",
                    label, name, path, (unsigned)lineno, (int)(ke - s), s, (int)(e - vs), vs);
            continue;
        }
        if ((size_t)(ke - s) == 7 && memcmp(s, "default", 7) == 0) {
            t->fallback = value;
            continue;
        }
        if (parse_s32(s, ke, &key) != 0) {
            fprintf(stderr, "mod %s: %s line %u: the key is not a number\n",
                    label, path, (unsigned)lineno);
            free(lines);
            return -1;
        }
        if (n == cap) {
            u32 ncap = cap == 0 ? 64u : cap * 2u;
            LineEntry *grown;

            if (ncap > TABLE_ENTRIES_MAX) {
                fprintf(stderr, "mod %s: %s has more than %u entries\n", label,
                        path, (unsigned)TABLE_ENTRIES_MAX);
                free(lines);
                return -1;
            }
            grown = (LineEntry *)realloc(lines, (size_t)ncap * sizeof(*grown));
            if (grown == NULL) {
                free(lines);
                return -1;
            }
            lines = grown;
            cap = ncap;
        }
        lines[n].key = key;
        lines[n].value = value;
        lines[n].line = lineno;
        n++;
    }

    t->entries = NULL;
    t->count = 0;
    if (n == 0) {
        free(lines);
        return 0;
    }
    qsort(lines, n, sizeof(*lines), cmp_line_entry);
    t->entries = (BwModTableRow *)malloc((size_t)n * sizeof(*t->entries));
    if (t->entries == NULL) {
        free(lines);
        return -1;
    }
    out = 0;
    for (i = 0; i < n; i++) {
        if (i + 1 < n && lines[i + 1].key == lines[i].key) {
            continue;   /* a later line has the same key */
        }
        t->entries[out].key = lines[i].key;
        t->entries[out].value = lines[i].value;
        out++;
    }
    t->count = out;
    free(lines);
    return 0;
}

static int parse_table(const char *text, ModTable *t, const char *label,
                       const char *name, const char *path)
{
    struct BwSoundNames *names = NULL;
    int rc = parse_lines(text, t, label, name, path, &names);

    bw_vfs_sound_names_close(names);
    return rc;
}

/* ------------------------------------------------------------------ */
/* The registry                                                        */
/* ------------------------------------------------------------------ */

static ModTable *find(const char *ns, const char *name)
{
    u32 i;

    if (ns == NULL || name == NULL) {
        return NULL;
    }
    for (i = 0; i < g_table_count; i++) {
        if (strcmp(g_tables[i].ns, ns) == 0 && strcmp(g_tables[i].name, name) == 0) {
            return &g_tables[i];
        }
    }
    return NULL;
}

int bw_mod_table_load(const char *ns, const char *name, const char *path,
                      const char *label)
{
    ModTable t;
    ModTable *slot;
    char *text;

    if (label == NULL) {
        label = ns != NULL ? ns : "";
    }
    if (ns == NULL || *ns == '\0' || name == NULL || *name == '\0' ||
        path == NULL) {
        return -1;
    }
    if (strlen(name) >= BW_MOD_TABLE_NAME_MAX || strlen(ns) >= sizeof t.ns) {
        fprintf(stderr, "mod %s: the table name '%s' is too long\n", label, name);
        return -1;
    }
    text = read_text(path);
    if (text == NULL) {
        fprintf(stderr, "mod %s: the table '%s' cannot be read from %s\n",
                label, name, path);
        return -1;
    }
    memset(&t, 0, sizeof t);
    if (parse_table(text, &t, label, name, path) != 0) {
        free(text);
        return -1;
    }
    free(text);
    snprintf(t.ns, sizeof t.ns, "%s", ns);
    snprintf(t.name, sizeof t.name, "%s", name);

    slot = find(ns, name);
    if (slot != NULL) {
        free(slot->entries);
    } else {
        if (g_table_count >= BW_MOD_TABLES_MAX) {
            fprintf(stderr, "mod %s: no room for the table '%s'\n", label, name);
            free(t.entries);
            return -1;
        }
        slot = &g_tables[g_table_count++];
    }
    *slot = t;
    return 0;
}

static const char *const *g_checked;
static u32 g_checked_n;

void bw_mod_table_checked(const char *const *names, u32 count)
{
    g_checked = count != 0u ? names : NULL;
    g_checked_n = g_checked != NULL ? count : 0u;
}

int bw_mod_table_exists(const char *ns, const char *name)
{
    u32 k;

    for (k = 0; name != NULL && k < g_checked_n; k++) {
        if (g_checked[k] != NULL && strcmp(g_checked[k], name) == 0) {
            return 1;
        }
    }
    return find(ns, name) != NULL;
}

int bw_mod_table_get(const char *ns, const char *name, s32 key, s32 *out)
{
    const ModTable *t = find(ns, name);
    if (!t) {
        if (out) *out = 0;
        return -1;
    }
    const BwModTableRow *row = bw_mod_table_row(t->entries, t->count, key);
    if (out) *out = row ? row->value : t->fallback;
    return row ? 0 : 1;
}

int bw_mod_table_overlay(const char *name, int key, int fallback)
{
    for (u32 i = g_table_count; i; --i) {
        const ModTable *t = &g_tables[i - 1];
        if (strcmp(t->name, name)) continue;
        const BwModTableRow *row = bw_mod_table_row(t->entries, t->count, key);
        if (row) return row->value;
    }
    return fallback;
}

int bw_mod_table_get_calling(const char *name, s32 key, s32 *out)
{
    return bw_mod_table_get(bw_mod_savedata_namespace(), name, key, out);
}

int bw_mod_table_rows(const char *ns, const char *name, char *out, u32 capacity)
{
    const ModTable *t = find(ns, name);
    if (!t) return -1;
    _Static_assert(sizeof(BwModTableRow) == 8, "expected two signed 32-bit integers");
    u32 size = t->count * sizeof(BwModTableRow);
    if (size > capacity) return -2;
    if (size) memcpy(out, t->entries, size);
    return (int)size;
}

static int export_owner(const char *name, int key, int *out)
{
#ifdef EIDOS_LUA
    BwLuaTableLookup query = {.h={sizeof query, LUA_TABLE_LOOKUP}, .key=key};
    if (!name || strlen(name) >= sizeof query.name || !out) return 0;
    strcpy(query.name, name);
    int slot = bw_lua_event(LUA_TABLE_LOOKUP, &query.h);
    if (!slot) return 0;
    *out = query.value;
    return slot;
#else
    (void)name; (void)key; (void)out;
    return 0;
#endif
}

int bw_mod_table_export(const char *name, int key, int *out)
{
    return export_owner(name, key, out) != 0;
}

void bw_mod_table_remove_for(const char *ns)
{
    u32 keep = 0;
    for (u32 i = 0; i < g_table_count; ++i) {
        if (!strcmp(g_tables[i].ns, ns)) free(g_tables[i].entries);
        else g_tables[keep++] = g_tables[i];
    }
    g_table_count = keep;
}

void bw_mod_table_reset(void)
{
    u32 i;

    for (i = 0; i < g_table_count; i++) {
        free(g_tables[i].entries);
    }
    memset(g_tables, 0, sizeof g_tables);
    g_table_count = 0;
    selected_rod = 0;
}

/* A tagged save ID selects one complete destination. A visit must come
 * from the same provider as the site, tile and recovery mode. */
static int checkpoint(int id, int expected, int *site, int *tile)
{
    if (id < 0x8000 || id > 0xffff) return 0;
    int owner = export_owner("checkpoint_site", id, site);
    int mode;
    if (!owner || (expected && owner != expected) ||
        export_owner("checkpoint_tile", id, tile) != owner ||
        export_owner("checkpoint_mode", id, &mode) != owner ||
        *site < 65536 || !(*site & 65535) || (*site & 32768) ||
        *tile < 0 || (*tile & 32768)) return 0;
    return mode == 1 || mode == 2 ? mode : 0;
}

int bw_checkpoint_read(int id, int *zone, int *town, int *x, int *z)
{
    int site, tile;
    int mode = checkpoint(id, 0, &site, &tile);
    if (!mode) return 0;
    if (zone) *zone = site >> 16;
    if (town) *town = site & 65535;
    if (x) *x = tile >> 16;
    if (z) *z = tile & 65535;
    return mode;
}

int bw_checkpoint_id(int zone)
{
    if (zone < 0 || zone > 32767) return 0;
    int id, site, tile;
    int owner = export_owner("checkpoint_ids", zone, &id);
    return owner && checkpoint(id, owner, &site, &tile) ? id : 0;
}

static s32 rod_key(u16 item, u16 zone)
{
    return (s32)(((u32)item << 16) | zone);
}

int bw_fishing_is_rod(u32 item)
{
    int flag;
    return item && item <= 65535 && item != 447 &&
           bw_mod_table_export("rod_items", item, &flag) && flag == 1;
}

int bw_fishing_member(u16 rod, u16 zone)
{
    int member;
    return bw_mod_table_export("rod_members", rod_key(rod, zone), &member) &&
           member >= 0 && member <= 65535 ? member : -1;
}

int bw_encounter_grace(u16 zone)
{
    int steps;
    return bw_mod_table_export("encounter_grace", zone, &steps) && steps > 0 ? steps : 0;
}

int bw_fishing_pick_slot(u16 rod, u16 zone, u32 roll)
{
#ifdef EIDOS_LUA
    if (roll >= 100) return -1;
    int packed;
    int provider = export_owner("rod_weights", rod_key(rod, zone), &packed);
    /* Only the campaign supplying this row may interpret the native roll. */
    BwModLua mod;
    if (!provider || !bw_mod_loader_lua(provider - 1, &mod)) return -1;
    BwLuaFishingSlot pick = {.h={sizeof pick, LUA_FISHING_SLOT}, .weights=(u32)packed,
                             .rod=rod, .zone=zone, .roll=(u8)roll, .slot=255};
    bw_lua_event_for(LUA_FISHING_SLOT, &pick.h, mod.ns);
    return pick.slot < 5 ? pick.slot : -1;
#else
    (void)rod; (void)zone; (void)roll;
    return -1;
#endif
}

/* Codes are explicit so changing encounter tables or adding a rod does
 * not change registered items in existing saves. 255 is the list cancel ID. */
static u32 shortcut_item(const char *shortcuts, const char *codes, u32 code)
{
    if (code <= 25 || code >= 255) return 0;
    int item, reverse;
    int owner = export_owner(shortcuts, code, &item);
    if (!owner || item <= 0 || item > 65535 || item == 447 ||
        export_owner(codes, item, &reverse) != owner || reverse != (int)code) return 0;
    return item;
}

u32 bw_fishing_shortcut_item(u32 code)
{
    return shortcut_item("rod_shortcuts", "rod_codes", code);
}

/* A key item its mod handles with Mod.OnFieldItem. */
u32 bw_field_shortcut_item(u32 code)
{
    return bw_fishing_shortcut_item(code) ? 0 : shortcut_item("item_shortcuts", "item_codes", code);
}

/* Every registered item a mod added: its name in the list. */
u32 bw_mod_shortcut_item(u32 code)
{
    u32 rod = bw_fishing_shortcut_item(code);
    return rod ? rod : bw_field_shortcut_item(code);
}

u32 bw_mod_shortcut_code(u32 item)
{
    int code;
    return item && item <= 65535 &&
           (bw_mod_table_export("rod_codes", item, &code) || bw_mod_table_export("item_codes", item, &code)) &&
           bw_mod_shortcut_item(code) == item ? (u32)code : 25;
}

void bw_fishing_select(u32 item)
{
    selected_rod = item <= 65535 ? (u16)item : 0;
}

u16 bw_fishing_take_rod(void)
{
    u16 rod = selected_rod;
    selected_rod = 0;
    return bw_fishing_is_rod(rod) ? rod : 447;
}
