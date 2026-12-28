# Better Shinies

Better Shinies is an option in Quality of Life. This directory contains the editing tools. The module and follower table are built in `../quality-of-life/`.

The release customizes 141 Kanto, 92 Johto and 117 Hoenn species. The other 36
keep their official shiny palettes. The launcher loads the compiled
WebAssembly module automatically. No sprite files are shipped.
The mod only overrides palette data in memory. It never writes to the
save or the extracted game data.

## Shiny followers

All 350 custom battle palettes also have a field colour map. Ship
`eidos/tables/overworld-colours.txt` alongside the module. Eidos uses it
when the Followers mod supplies the corresponding shiny sprites. Disabling
Better Shinies restores the original SpriteCollab colours.

Each key in `follower-slots.json` is a species number. Inside each map,
keys are the shiny follower's original BGR555 colours in hexadecimal.
Values are battle palette slots 1–15. Unmapped colours keep their original
value. A shared field colour affects every pixel using it across all poses.

After changing a battle palette or slot map, regenerate the table and review
the offline page with Pillow and the local Black archive available.

    python3 mods/better-shinies/followers.py
    python3 mods/better-shinies/followers.py --check

Open `build-atlas/shinies/followers/index.html` locally. Its preview zoom
and transparent padding crop do not affect the game. Keep this page local
because it embeds battle sprites. The review list stays in browser storage
when available. Copy it or download the text file before moving the page.

## Add a species

Edit [palettes.json](palettes.json). Give each base species one entry.
For example, the following rule would give shiny Bulbasaur a custom color
at index 4 and copy index 8 of shiny Charizard to index 5.

```json
{
  "species": 1,
  "name": "Bulbizarre",
  "colors": { "4": "#70B878", "5": [6, 8] }
}
```

- `species` is the National Pokédex number from 1 to 649. The name is a
  label. Alternate forms with separate palettes need their own archive
  mapping and are outside this catalog.
- Color keys are indices 1 through 15. Index 0 is reserved for transparency.
  Omitted indices keep their original values. Check the actual indices for
  each sprite. The same index can mean different things across species.
- `[species, index]` reads the shiny color visible before this mod applies
  any rules. Rule order has no effect, even for mutual references.
- `#RRGGBB` uses the top five bits of each channel for DS BGR555.

Run the following commands from the repository root. The build uses the
Eidos WASI SDK. The tests also need Node.js. Ship the rebuilt `mod.wasm`
alongside the manifest. The game does not read the JSON at runtime.

```sh
./mods/better-shinies/build.sh
python3 mods/better-shinies/test.py
```

The build rejects duplicate rules, duplicate keys and invalid color values
before replacing the module. At startup the mod reads each required palette
once from archive `a/0/0/4`, member `20 * species + 19`. If a read fails,
no edits are applied. A failed write rolls back earlier overrides.

## Battle check

To check both sides in a disposable battle, run the following command.
Swap 4 and 5 for the reverse view. Remove both `s` suffixes for normal colors.

```sh
EIDOS_DEBUG_PARTY=4s:25 EIDOS_DEBUG_BATTLE="wild 5s 18" \
  ./play-test --mods "$PWD/mods/quality-of-life" --window --layout one \
  --press A@1295:4 --press A@1350:4 --press A@1420:4 \
  --frames 1810 --screenshot 1800 --screenshot-dir /tmp
```

## Complete offline comparison

Run `python3 mods/better-shinies/preview.py --all` from the repository root.
Open `build-atlas/shinies/atelier/complete/index.html` in a browser. All 386
species, including the unchanged shinies, are embedded in one file.
Type a name or number to jump to a row. This does not change the game.

## Palette preview

Run `python3 mods/better-shinies/preview.py` from the repository root.
Open the printed HTML path in a browser. The page uses indexed front and
back poses from the local game archive. Set `DATA` to override the Eidos
data directory. The generated page contains game graphics, so keep it local.

The preview reads the release catalog by default. All species appear in one list with the normal, official
shiny and proposed palettes side by side. Click a proposal to edit its
palette directly below the selected row. Use **Voir le JSON** to copy
the full catalog before closing the page. To preview that copy, pass
`--catalog /path/to/copy.json`. Changes in the page do not write to disk.

Add `--build` to compile the preview into an isolated test mod. For example:

```sh
python3 mods/better-shinies/preview.py --build
EIDOS_DEBUG_PARTY=9s:25 EIDOS_DEBUG_BATTLE="wild 3s 18" \
  ./play-test --mods "$PWD/build-atlas/shinies/atelier/mod" --window --layout one \
  --press A@1295:4 --press A@1350:4 --press A@1420:4 \
  --frames 1810 --screenshot 1800 --screenshot-dir /tmp
```

## Create and test new shinies

From the repository root, open a selection of base species by Pokédex
number. For example, to start the first three Sinnoh families, run

```sh
python3 mods/better-shinies/preview.py --only 387 388 389 390 391 392 393 394 395
```

Open the printed file, click a sprite in **Nouveau shiny**, then edit its
colors. **Voir le JSON** selects the edited rules for copying. Save them
to a temporary JSON file and replace generic labels with the species names.
The export contains only the displayed species with overrides.

To test a file named `/tmp/shinies.json` without changing the release, run

```sh
python3 mods/better-shinies/preview.py --changes /tmp/shinies.json --build
```

The test module in `build-atlas/shinies/atelier/changes/mod` includes the
release rules too. Each new rule replaces the entire rule for its species.
Use the battle command above with this directory as the mod path and the
new species IDs. After review, merge the approved entries into
`palettes.json`, rebuild, and run the tests. Keep the updated `mod.wasm`
with its source.
