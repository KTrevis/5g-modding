# Mod data tables

A mod can ship its own tables of numbers: level caps per badge, banned
species, gym trainer ids, a zone-to-area map. Rules and code read them by
key. The port only reads the files; what a table means is the mod's own
business.

## Declaring a table

One manifest line per table (`eidos_mod.txt`):

    table = caps tables/caps.txt

- The name is letters, digits and `_`, starts with a letter or `_`, and is
  at most 31 characters.
- The path is relative to the mod's folder.

The port holds up to 128 tables, counting every loaded mod. A
table that fails to load is reported on stderr (or in the `--mod-log`
file) with the mod's name, file and line, and the mod's other tables and
rules still load. A rule that reads a missing table is refused when it is
bound.

## The file

Text, one entry per line:

    # level cap per badge count
    0 = 12
    1 = 20        # after the first gym
    0x2 = 25
    -1 = 0
    default = 100

- A key and a value are signed 32-bit numbers, decimal or `0x` hex.
- `#` starts a comment, to the end of the line. Blank lines are skipped.
- `default = N` is the value of every key the table does not list. With no
  `default` line it is 0.
- When a key appears twice, the later line wins.
- At most 65536 entries per table, and the file is at most 16 MiB.

## Reading a table

**Rules** (`docs/mod-rules-language.md`):

    table.caps[badges]

The key is any number expression. A key the table does not have reads
the default.

**Code** (services table, interface version 4):

    s32 cap;
    int found = host->services->table_get("caps", badges, &cap);

`table_get` answers 0 when the key is in the table, 1 when it is not
(`*out` then holds the default), and -1 when the calling mod has no table
with that name (`*out` is then 0).

## Whose table

A table belongs to the mod that declares it. Two mods can each have a
table called `caps`, and each one reads its own. A mod cannot read another
mod's table.

## Lua tables

`Mod.ReadTable(name)` returns a copy of the calling mod’s explicit rows.
It omits defaults and resolves duplicates as in the original file. A missing
table or a table with more than 8192 rows returns `nil`. Read it at load
time or from a callback.

`Mod.ExportTable(name, rows)` publishes an immutable integer lookup for
native hooks. Call it once per name during initialization. Keys and values
are signed 32-bit integers. Each name is 1..31 bytes. Each mod can export
32 tables of at most 8192 entries each. The native
`bw_mod_table_export(name, key, &value)` function returns 1 for an explicit
match and 0 otherwise. For each key, the last loaded provider wins. An
unsuccessful reload keeps the previous snapshot. Unloading removes it.
An export never changes a source file or another mod’s private table.

[Adventure](../../mods/adventure/README.md) compiles checkpoint destinations,
recovery modes, rod registrations and shortcut pairs in the campaign’s VM.
[Kanto](../../mods/kanto/systems/field/field_services.lua) uses its own table names. It
keeps the existing tagged checkpoint IDs, item IDs and save layout.

## Field sprite depth

Export `field_sprite_depth` during initialization. Set an added zone ID
(427 or higher) to 1 to use the game's stronger depth offset for field
sprites. This keeps characters in front of tall counters visible. Missing
or other values preserve the zone's native setting. Check both sides of
the counter when enabling it.

## Field margins

Export `field_margins` at Lua initialization with `Mod.ExportTable`. Keys are
added zone IDs (427 or higher). Values select a scenery preset for the
single-screen renderer. Use 1 for forest, 2 for ocean, 3 for rock, 4 for
snow, 5 for summit and 6 for bay. A missing or invalid value leaves the
default background in place. The presets use the installed texture banks
listed in [field_margins.inc](../sdk/field_margins.inc).
