# Translating Kanto

Use [strings.txt](strings.txt) as the English reference. Add translated lines to
`strings.fr.txt`, `strings.de.txt`, `strings.it.txt`, `strings.es.txt` or
`strings.en.txt` in this directory. Eidos uses the cartridge language.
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
for `msg.*` changes only. It writes the translated lines to
`a/0/0/2/<bank>.fr.msg`. Include those files with the catalog. Keep the
original bank files intact. Removing a translation and exporting again clears
the generated override. Restart the game to reload all text.

## Adding text

Add the English line to the catalog and call `L("section.key", value)` from
a script that imports `local L = require("kanto_text")`. Keep save keys,
NPC IDs and other game logic independent of displayed text. For Kenon data,
keep the `npc.<id>.<field>` and `town.<zone>` entries in sync with the editor.
For native additions, mirror the mod's new lines as `msg.<bank>.<line>`.
See the [Eidos format](../../eidos/docs/mod-strings.md).
