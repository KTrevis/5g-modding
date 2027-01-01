# Translating Kanto

## Switch languages while playing

Open **Options → Game → LANGUAGE**. Use Left or Right and close
settings to apply the choice. The profile remembers it in `settings.ini`.
**Automatic** follows the Black or White cartridge and falls back to English
when no matching catalog is installed. **English** and **Italiano** override
only Kanto text. The original game and other mods keep their own language.
A language change refreshes the campaign's Lua labels and text banks without
restarting the game. A suspended scene defers the Lua refresh until it ends.

## Enable or remove a language

[languages.txt](languages.txt) declares the base language first and the
menu labels in display order. The profile stores a separate choice for each
campaign. Existing Kanto selections migrate on the next settings save.

Keep drafts outside the mod. To enable French, copy the reviewed
`strings.fr.txt` into this directory. To disable it, move the file back out.
Run `python3 mods/kanto/tools/localize.py --sync` from the repository root
after either change. This updates all native banks and removes obsolete
generated translations. Run without arguments to check the files and print
the cartridge-to-catalog mapping. Restart the game to discover newly installed catalogs.

## Catalog format

Set `translation.credit` in the translated catalog to one short line naming
the translators. Options shows it as soon as the player highlights that
language. Leave it empty to omit the credit.

Use [strings.txt](strings.txt) as the English reference. Add translated lines to
`strings.fr.txt`, `strings.de.txt`, `strings.it.txt`, `strings.es.txt` or
`strings.en.txt` in this directory. The selector lists installed languages.
An absent or empty entry falls back to the original. A partial catalog works.

```ini
parcel.you_delivered_oaks_parcel = You delivered Oak's Parcel.
intro.1_yo_2_gramps_isnt_around = {2}, it's {1}! Gramps isn't here!
```

- Save as UTF-8. Keep the keys stable when editing the source text.
- Keep the numbered values such as `{1}` and `{2}`. You can change their order.
  Open the Lua file named in the section heading to check the arguments.
- Let Eidos wrap dialogue. Preserve intentional `\n` breaks and native control
  codes such as `{BE01}` and `{0100:0}` in the opening speech.
- Test short labels at game scale. Trainer names and nicknames must fit their
  game fields. Battle messages must fit the 127-byte limit.

## Validate and apply

Run these commands from the repository root. Replace `fr` with the language code.

```sh
python3 mods/kanto/tools/localize.py --export fr
python3 mods/kanto/tools/localize.py
```

Lua and the Pokédex read the catalog directly. The export step is needed
for `msg.*`, `pc.*` and regional name changes. It writes the translated lines to
`a/0/0/2/<bank>.fr.msg`. Include those files with the catalog. Keep the
original bank files intact. Removing a translation and exporting again clears
the generated override. Restart the game to reload all text.

## Regional PCs

The [PC hooks](../regions/pc.lua) look up the current zone in the region
registry on each interaction. Regions without a profile keep the cartridge
script. Register the region in [campaign/regions.lua](campaign/regions.lua).
Add `<id> = <catalog>` to [pc_profiles.txt](pc_profiles.txt). The catalog
must match the region's `dex` field. Supply `region.<id>`, `pc.<id>.report`,
`pc.<id>.storage`, `pc.<id>.unavailable` and a matching `<catalog>.dex`.
The report receives the region name. The shared count receives the number
caught and the catalog size. Run `python3 mods/kanto/tools/localize.py --sync`
and include both `generated/pc.lua` and `a/0/0/3/314*.msg`. The first
41 lines belong to Black. The PC uses the added lines for regional reports.

## Adding text

Add the English line to the catalog and call `L("section.key", value)` from
a script that imports `local L = require("kanto_text")`. Keep save keys,
NPC IDs and other game logic independent of displayed text. For Kenon data,
keep the `npc.<id>.<field>` and `town.<zone>` entries in sync with the editor.
For native additions, mirror the mod's new lines as `msg.<bank>.<line>`.
See the [Eidos format](../../eidos/docs/mod-strings.md).
