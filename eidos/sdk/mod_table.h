/*
 * sdk/mod_table.h -- a mod's own data tables (docs/mod-tables.md).
 *
 * A mod names a table in its manifest:
 *
 *     table = <name> <path>
 *
 * The file at <path> (relative to the mod's folder) is text, one entry per
 * line:
 *
 *     # comment
 *     <key> = <value>
 *     default = <value>
 *
 * A key and a value are signed 32-bit numbers, decimal or 0x hex.  A value
 * can also be the name of a song or sound: `<mod>:<seq>`, a sequence a mod
 * adds, or a sequence's own name in the sound archive.  It reads as that
 * sequence's number (bw_vfs_sound_names_find, sdk/vfs.h).  A key
 * that is not in the table reads the `default` line's value, or 0 when
 * there is none.  Later lines win over earlier ones for the same key.
 *
 * A table belongs to the mod that names it: two mods can each have a table
 * called `caps`, and each reads its own.  The rules read a table as
 * `table.<name>[key]`; a mod with code reads it through the services
 * table's table_get.
 */
#ifndef BW_PORT_MOD_TABLE_H
#define BW_PORT_MOD_TABLE_H

#include "types.h"
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/* How many tables the port holds at once, for every mod together, and how
 * long a table's name may be. */
#define BW_MOD_TABLES_MAX     128
#define BW_MOD_TABLE_NAME_MAX 32

/* Static files and immutable Lua snapshots share a sorted wire format. */
typedef struct { s32 key, value; } BwModTableRow;

static inline const BwModTableRow *bw_mod_table_row(const BwModTableRow *rows, u32 count, s32 key)
{
    u32 lo = 0;
    while (lo < count) {
        u32 mid = lo + (count - lo) / 2;
        if (rows[mid].key == key) return &rows[mid];
        if (rows[mid].key < key) lo = mid + 1;
        else count = mid;
    }
    return NULL;
}

/*
 * Read the file at `path` as the table `name` of the mod whose namespace
 * is `ns`.  A table of the same mod and name read before is replaced.
 * 0, or -1 (the file is missing, a line is bad, or there is no room);
 * the reason goes to stderr with the mod's label.
 */
int bw_mod_table_load(const char *ns, const char *name, const char *path,
                      const char *label);

/* Whether the mod `ns` has a table `name`. */
int bw_mod_table_exists(const char *ns, const char *name);

/* Explicit keys of shared data profiles, last loaded mod first. */
int bw_mod_table_overlay(const char *name, int key, int fallback);
/* The tables of a mod that is only looked at (sdk/mod_check.c): until the next
 * call, `names` are there for every namespace, without a value.  count 0:
 * none.  The names are not copied. */
void bw_mod_table_checked(const char *const *names, u32 count);

/*
 * The value of `key` in the table `name` of the mod `ns`.  0 when the key
 * is in the table, 1 when it is not and *out holds the default, -1 when the
 * mod has no such table (*out is then 0).
 */
int bw_mod_table_get(const char *ns, const char *name, s32 key, s32 *out);

/* Copy explicit rows as consecutive signed 32-bit key/value pairs.
 * Returns byte count, -1 for no table, -2 when it exceeds capacity. */
int bw_mod_table_rows(const char *ns, const char *name, char *out, u32 capacity);
/* Last active Lua export wins. Return 1 if found, 0 otherwise. */
int bw_mod_table_export(const char *name, int key, int *out);

/* Tagged save ID for a visit, or zone 0 for the fallback. Read returns
 * the native recovery mode (1 nurse, 2 field only), or 0 if unknown. */
int bw_checkpoint_id(int zone);
int bw_checkpoint_read(int id, int *zone, int *town, int *x, int *z);

/* Alternate rods use exported Bag IDs and per-zone archive members.
 * A missing slot override leaves the native distribution in effect. */
int bw_fishing_is_rod(u32 item);
int bw_fishing_member(u16 rod, u16 zone);
int bw_fishing_pick_slot(u16 rod, u16 zone, u32 roll);
/* Steps after a battle that hardly ever start another in this zone, from the
 * exported table encounter_grace. 0 leaves Black's roll alone. */
int bw_encounter_grace(u16 zone);
/* Stable save codes 26..254. Code 25 is the native empty slot. */
u32 bw_fishing_shortcut_item(u32 code);
u32 bw_field_shortcut_item(u32 code);
u32 bw_mod_shortcut_item(u32 code);
u32 bw_mod_shortcut_code(u32 item);
void bw_fishing_select(u32 item);
u16 bw_fishing_take_rod(void);

/* The services table's table_get: the same, for the mod that is calling. */
int bw_mod_table_get_calling(const char *name, s32 key, s32 *out);

void bw_mod_table_remove_for(const char *ns);

/* Drop every table: at power-on and when the mod list changes. */
void bw_mod_table_reset(void);

#ifdef __cplusplus
}
#endif

#endif /* BW_PORT_MOD_TABLE_H */
