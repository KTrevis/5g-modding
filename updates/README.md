# Kanto client updates

The [native updater](core/) verifies signed packages and builds local resources
from the player’s game files. [native.py](native.py) also provides the mod
catalog and theme used by the local web player.

## Identifying a release in a recording

The single-screen client shows the installed release in the lower right
with a text shadow and no background.
Tagged builds use the GitHub release tag (for example, `v1.0.6`) as the signed
`release.version`. The numeric revision still determines update order.
Older manifests and untagged builds display the UTC stamp as `vYYMMDD-HHMMSS` when available.
The updater writes the selected version to `profile/game-version` even when
error reporting is off. Local runs without a release stamp omit the label.

## Generating resources on the client

The [WebAssembly generators](generators/) run on the client. The maps archive
supplies programs, settings and original artwork. The client reuses outputs
when the inputs, program and size limit match.

- [recipes.json](generators/recipes.json) lists operations in dependency order.
  Inputs come from the package (`art/`), the IPKJ NitroFS
  cache (`raw/`), Black or White (`black/data/`), the HGSS library (`library/`),
  Black 2 or White 2 (`rom/black2/<file ID>`), Kanto (`base/`) or previous
  operations (`generated/`). All three imports retain the complete NitroFS
  data locally. New signed recipes can select other files without a new import.
  For [PWT portraits](generators/pwt.c), pass `u32/<member ID>` as a
  little-endian selector before `rom/black2/418`.
  [portrait.c](generators/portrait.c) builds a trainer's eight battle members
  from a HeartGold picture, with the still pose of another Kanto trainer.
  [overworld.c](generators/overworld.c) builds the sheet of a walking HeartGold
  character. Add one operation for each `hgss:<member>` line of the overworld table.
  Outputs can vary in size. The optional `sha256` field pins the output hash.
  It is required for the diploma Lua table that [diploma.c](generators/diploma.c)
  builds from Black’s local `a/2/0/1` archive.
- [groups.json](generators/groups.json) associates the nine conversion families with their programs. To change an existing member to a constant size, select its program and declare its path in [outputs.json](generators/outputs.json) with the value `null` or its SHA-256. The program receives the local concatenated archives and then the embedded fix, empty for one copy. The other members keep their original fingerprints. The client reuses the groups without requested output. The three Lua tables of the casino are always generated and checked by fingerprint in `mods/kanto/generated/`. The files of the same name in the repository ensure compatibility with the local launch and transition between two versions of the Windows launcher.
- Each program exports `generate(input, size, output, capacity)` and returns the number of bytes produced. Each input starts with its 32-bit little-endian length and ends on a four-byte multiple. The engine bans WASI imports, limits linear memory to 64 MiB and imposes a runtime budget. An error cancels the update before replacing files.
- A program is a C file or a Rust library. The [champion](generators/champion/)
  folder builds the Champion's room with Kenon's own code
  ([champion.rs](../kenon/core/src/champion.rs)). Install its target with
  `rustup target add wasm32-unknown-unknown`. Its allocator starts after the
  output buffer because the client writes the inputs from `__heap_base`. After
  a change, run `./scripts/maps/kenon-map sync`, then copy the hashes from `kenon-map.json`
  to `recipes.json`. The tests reject any difference between Kenon, the plan
  and the program.
- Bank 283 uses HeartGold terrain bank 13 (archive `a/0/4/4`) for Nugget Bridge. Kenon and the Champion generator both call `nugget_bridge` after adding the trees.
- The Champion generator also extends terrain banks 282–284 with [tree textures](../kenon/core/src/trees.rs). It reads Black’s terrain archive and adds Floccesy Town’s spring tree from Black 2 NitroFS file 361, member 214, to bank 284. Bank 282, used by the S.S. Anne, also gets the wood around the Royal Unova’s cabin doors (Black bank 265). The offline import keeps all three original banks intact.
- The [station generator](generators/station/) builds the hall, platform,
  shared texture bank and two furniture files. The collision masks come
  from the two Saffron plans at build time. The [shared model code](../kenon/core/src/station.rs)
  combines the closed train of field block 264 with the glass roof of
  boarding scene 0. The same generator builds Mt. Moon Square and its shop
  from HGSS blocks 393, 394 and 234, including the pond reflection, the animated
  shop door and the stairs. It copies Like Mail to the new Heart Mail slot 678.
  For the Route 22 Gate, the generator takes the display lists, collision grid
  and object placements from Kenon's compiled block 1471 at build time. It
  binds them to field model 3 from the player's Black or White archive.
  It also builds Vermilion Gym from HGSS block 313 with its two electric fences.
  Both Rust generators use [the same ABI](generators/wasm.rs).
- [closed_tiles.c](generators/closed_tiles.c) blocks tiles of an imported map block, such as the Pokémon Center's east wing at Mt. Silver. List them in the plan's `closed_after_import`, then pass each one to the recipe as `u32/<row * 32 + column>`. The offline import keeps the original block.
- The cache is found in `tools/generated` and its index in `tools/generation.json`. The game applies explicit model patches last. ROM sources and backups are never destinations.

The native import base retains its two reference recipes. The Python scripts that make them and the Kenon map compiler remain development tools. A modification of these scripts does not automatically become a WebAssembly program. To change the result remotely, implement the transformation in a generation program.

### Following Pokémon

The `followers` mod is checked by default for a new selection. If the launcher has stored a selection, check `followers` in **Mods**. QoL's Better Shinies option customizes the colors after restarting. The signed package includes PNGs declared in the overworld table, credits and licenses. Work sources and local previews remain excluded.

Versions with `followers` require engine 2. Generation 1 client rejects PNG in a mod before checking the application update. For migration, first distribute generation 2 clients with `followers` unchecked, then activate the mod. Players still on generation 1 after this activation will have to install the new client manually.

### Additional trainer classes

The `kanto` mod declares its trainers in `trainer_classes.txt` and requires engine 5 for the Rocket class emblems. An older client keeps its contents installed.

### Edit an already imported HeartGold model

1. Launch `./scripts/assets/game-assets prepare`. Keep the recipes, reference plans and `assets/heartgold/packs.sha256` of the distributed version. Work on a local copy of the model, out of the shared cache.
2. Compile a variant in a new folder with Kenon. To edit a single template, copy the retouched resource to the same path in a private copy of the resource tree. For example, from the root:

```sh
work=$(mktemp -d)
mkdir -p "$work/worktree/assets/models" "$work/worktree/kenon/core/src/bin/kenon-map"
cp -R assets/models/hgss "$work/worktree/assets/models/"
cp -R kenon/core/src/bin/kenon-map/hgss "$work/worktree/kenon/core/src/bin/kenon-map/"
# Edit the copy in "$work/worktree/assets/models/hgss/".
DATA="$PWD/extract/black/raw" KENON_ROM_ASSETS="$work/worktree" ./scripts/maps/kenon-map compile maps/plans "$work/output"
python3 updates/model_patches.py "$work/output/mod"
```

3. Check the `.delta` files produced in `assets/heartgold/map-patches/`. The command replaces the full set of patches. It compares each member compiled with the reference import and checks the BSDiff result. It covers the map blocks, buildings, textures and sprites compiled. To cancel a change, restore the source and regenerate the differences. If several models share a member, their patch is common. Do not run `./scripts/maps/kenon-map sync` on the variant, because it would change the base.
4. Commit only the project-specific patches and sources. Only one ZIP `maps` contains the differences and maps. Any modification of a fix results in the download of the full ZIP. A new Windows client also receives the differences in its ZIP.

The client checks the fingerprints of the imported members, patches and results before validating the update. An incompatible database prevents the installation of the new version. The client keeps the previous one and writes the error in `tools/update.log`. At the launch, it rebuilds the active members in `tools/hgss-models/` and mounts this directory after Kanto and its HGSS library. Eidos thus selects the modified member. The original model and the raw library remain intact. A complete installation also works without raw cache. A city specific variant requires a separate member or location in Kenon plans.

### Changing Library Resources

To export a local reference to a temporary directory, execute the following commands at the repository root.

```sh
./scripts/assets/game-assets prepare
python_hg=$(python3 -c 'from assets.heartgold.cache import python; print(python())')
work=$(mktemp -d)
"$python_hg" updates/hgss_library.py "$work/hgss.zip" "$work/HGSS"
mkdir -p "$work/edits/hgss/overworld"
cp "$work/HGSS/hgss/overworld/165.png" "$work/edits/hgss/overworld/"
# Edit the copy. Keep its format and dimensions.
python3 updates/model_patches.py --assets "$work/edits"
```

The editor folder contains only the files to change, with their relative paths. The command replaces all `assets/heartgold/asset-patches/` patches. Remove a file from the edits and restart the command to cancel its fix. The Kenon pack patches remain independent. Check the changes before publishing **Game**.

Accepted paths cover `hgss/overworld/` images, `hgss/battle/` and `hgss/vs/` members, `hgss/3d/` containers and Kanto portraits imported into `a/0/7/2/` and `a/1/8/0/`. A model embedded in a map also requires the recompilation of its pack. Publish audio settings with `mods/kanto/wb_sound_data.sdat/hgss.txt`. Only settings and differences join the unique ZIP of maps. Never add the library to the repository.

### Launcher screens

The launcher uses the built-in theme by default. To use custom
[setup artwork](../assets/heartgold/README.md), set `KANTO_DEPLOY_HOME` to
a local configuration directory and place `setup-pairs.png` and `home.png`
in its `ui/` subdirectory. The launcher ignores older two-column setup images.

The native launcher and local wiki share [setup.def](ui/setup.def). Edit the
three slot labels, button positions and sprite rows there. The slot order
matches the SDL picker enum. The wiki reads the same definition during its
build and uses the launcher theme selected by `native.theme` at runtime.
Regenerate the artwork with [launcher.cjs](ui/launcher.cjs) after changing
the labels or button sheet. Keep private themes outside the repository.

### First installation on macOS, Linux, Android and iOS

Open Eidos and follow the prompts for the [required games](../README.md#run-locally).
On mobile, use the system file picker. Cancelling an import preserves completed
imports. After setup and the update check, select **Play**. The launcher
shows **Loading...** during startup.
The first launch works offline with the signed mods bundled in the app.

Place each personal mod in its own folder under `mods/` and restart K5.

- Windows portable: `K5/mods/`, beside `eidos.exe`.
- macOS: `~/Library/Application Support/eidos/eidos/K5/mods/`.
- Linux: `~/.local/share/eidos/eidos/K5/mods/`.
- iOS: `K5/mods/` in the app’s Documents folder.
- Android: `Documents/eidos/K5/mods/` with shared storage access, otherwise in the app’s private folder.

`EIDOS_KANTO_DIR` still overrides the data folder. The launcher manages
official mods in `.mods/`. Only install personal mods from trusted sources.

When starting, the launcher adds personal folders in name order, respecting dependencies. Hidden folders and symbolic links are ignored. To disable a mod, move its folder out of `mods/`. In case of folder conflict or ID, the official version remains a priority. See `tools/personal-mods.log` for duplicates, missing dependencies and launcher limits.

The first migration moves the files followed by the old signed manifest, including changes made directly in an official mod. It keeps the additional personal files and does not replace a file already installed in `.mods/`. The following updates only remove the files managed in `.mods/` and the caches of the launcher. The profile and its backups remain separate. The signed repository and archives keep their `mods/` paths for former clients. This separation requires an update of the launcher.

### HeartGold Library of the five Kanto clients

At the first import of Japanese HeartGold IPKJ, the client checks the ROM and extracts the 511 NitroFS files in `heartgold/ipkj-v1/` at the root of Kanto. Provide about 122 MiB in addition to the converted outputs. This directory stays on the device, separate from mods and the Black import. It does not contain the `.nds` file. Keep this folder when replacing Windows client.

The `files.json` index lists files by NitroFS ID with their path, size and SHA-256. In the 308 NARC and the two SDAT, the identifier of a member is its position in `members`. Each pair gives the beginning in bytes from the beginning of the file and the length. The 56,700 NARC members and 4,199 SDAT entries remain in their archives. The index delivered with the client serves as a reference for checking local files.

The first release after extraction builds `heartgold/ipkj-v1/HGSS/`. The `hgss.zip` recipe is integrated with clients. It contains the ranges of archives to copy, indexes and differences to apply locally. The 9,611 files represent about 57 MiB before rounded by the file system. Also provide space for a temporary copy during a reconstruction. The client checks the fingerprints to the generation. A modified recipe or a missing or incorrect file triggers the reconstruction from the cache. Delete the `HGSS/.complete` marker to force the reconstruction.

Eidos loads Kanto, then HGSS, generated resources and active patches. See the guides of [sprites and portraits](../assets/heartgold/sprite_library.md), [models, textures and animations](../assets/heartgold/nitro3d.md) and [audio](../assets/heartgold/audio_library.md). The identifiers are specific to each archive. The graphical index is in `HGSS/hgss/sprites.json`.

The two Kanto manifests remain checked separately. If an output is missing or changes, the client reconstructs it with the installed recipes and verified local sources. The five platforms apply the same embedded fix. The engine 3 can then generate variants with the signed programs. The indexing of a resource does not automatically assign it a game ID.

The launcher checks the index and fingerprints of HGSS source files. If the library is missing, incomplete or corrupted, it asks for the HeartGold ROM, even if conversion outputs still exist.

### Build the native importer

On the build machine, `./scripts/assets/game-assets prepare` must have access to Black data and the Japanese IPKJ cache. The build checks the fingerprints of the cache files before producing a local BSDiff fix. The application reads the HeartGold ROM file table checked, extracts the library and then applies the patch to the relevant local NitroFS archives. The unchanged SDAT files are referenced by position and length. Both manifests are used to check outputs. Eidos extracts Black or White with its C install.

The `onboarding.zip` build file contains this patch, launcher images, mod resources, and a signed version of scripts. It is linked to the native client. No folder transfer from a PC or Python installation on the device is necessary. ROMs and cache remain local. To modify the initial import base, rebuild the applications. To modify the Lua or our maps, choose **Game**.

### Check the library offline

From the root, with the local cache and HeartGold dependencies, test the portable converter and native module. The portable test uses the local binary of Kenon. The Rust test uses a temporary local package.

```sh
./scripts/assets/game-assets prepare
cargo build --locked --release --manifest-path kenon/Cargo.toml --target-dir kenon/target -p kenon-core --bin kenon-map
python_hg=$(python3 -c 'from assets.heartgold.cache import python; print(python())')
"$python_hg" updates/test_heartgold_library.py
work=$(mktemp -d)
"$python_hg" updates/rom_patch.py "$work/recipe.zip"
"$python_hg" updates/hgss_library.py "$work/hgss.zip"
python3 -m zipfile -c "$work/onboarding.zip" "$work/recipe.zip" "$work/hgss.zip"
KANTO_BUNDLE="$work/onboarding.zip" cargo test --locked --manifest-path updates/core/Cargo.toml --features onboarding
```

To simulate a client update, copy the public manifest, its archives and
`channel.json` into one folder. Run this test with a Python that has
`cryptography`.

```sh
KANTO_PUBLISHED="$published" KANTO_BUNDLE="$work/onboarding.zip" cargo test --locked --manifest-path updates/core/Cargo.toml --features onboarding published_client -- --ignored
```

### Check Mac or Linux Client

Run the test from the repository root with all three local cartridges.

```sh
python3 updates/test_onboarding.py /path/to/Eidos.app /path/to/Black.nds /path/to/HeartGold.nds /path/to/Black2.nds
```

The test uses a temporary profile and provides paths instead of opening system selectors. For Linux, run it on Linux with the path of the AppImage. It checks the signature of the Mac application, the two imports and the fingerprints of the files. It then restarts the game without the ROMs.

### Player controls and data

- Choose **Allow** or **Decline** on first launch. In single-screen mode,
  open **Settings → Privacy → Automatic error reports** to change your
  choice. The `report-privacy` mod adds this control.
  Turning reports off deletes pending events. An HTTP request already in
  flight cannot be recalled.
- Report other bugs on Discord. The game has no feedback form and sends
  no screenshots or comments. The uploader discards old manual reports.
- Local crash files in `profile/crashes` can contain sensitive text. Keep
  them private. Only structured records in `profile/reports` enter the
  queue. The collector does not attach stderr, local variables, ROMs or saves.
  Lua errors include the exact error string, which can contain names, paths
  or other text supplied by a mod. Previous opt-ins require renewed consent.
  Declining remains in effect. The sender includes up to 8192 bytes and marks
  longer errors with `extra.lua_truncated`. Invalid UTF-8 is preserved in
  `extra.lua_message_hex`. Non-string errors have no message to copy.
- `extra.lua_scripts` pairs each Lua stack location with the SHA-256 of
  the bytes passed to the compiler, including syntax errors. Two different
  scripts with the same basename in one VM have ambiguous debug locations.
  The collector omits ambiguous hashes. Compare a release file with
  `git show <mods_git>:mods/kanto/campaign/kanto_text.lua | shasum -a 256`.
- Reports contain the signed release version and
  revision, native build ID, platform, error type, relative instruction
  addresses or Lua basenames and lines, and the last known map and position.
  The quest field identifies the first active registered quest. Scene ID and
  script basename with definition line are separate. A dash means unknown.
  Map -1 means no field sample yet. Field readiness distinguishes transitions
  from the last known position. Reports also include battle state, turn,
  last observed script opcode and offset, and the first 128 registry phases
  (0 other, 1 active, 2 rewarded). These fields are snapshots, not a replay.
- The rolling history contains at most 50 events with relative frame numbers.
  These include map changes, warps, NPC IDs, menus, encounters, moves, turns,
  story flag IDs, scene boundaries, dialogue actions and badge IDs. The queue
  never stores dialogue content, responses, script operands or typed input
  in this history. The sender validates each field. GlitchTip retains a copy
  under `extra.history` even if it drops the breadcrumbs interface.
- Sentry events use the playtest environment. Lua grouping uses source
  locations. Native grouping uses relative PCs and can change between
  builds. Freezes group by map.
- The collector keeps at most 16 completed events including one reserved
  fault slot. Each local record is limited to 16 KiB.
  It drops the oldest entries first. The uploader runs in a worker on launch.
  The Windows bootstrap also drains after game exit.
- The sender checks consent again before each request, rejects redirects,
  persists Sentry rate limits and retries temporary failures on a later
  launch using the same event ID. A lost acknowledgement can cause an HTTP
  retry. Never rely on exactly-once network delivery.
- The watchdog monitors frame progress during field play and battles.
  It suspends checks outside gameplay, during file dialogs, debugger pauses,
  backgrounding and long scheduling gaps. A blocked process must be
  restarted to upload the event. An OS kill or a stalled watchdog itself
  can leave no report.

### Native symbols

Enable `-DEIDOS_REPORT_SYMBOLS=ON` to keep debugging symbols in the
local build directory under `symbols/`. Set `KANTO_SYMBOLS` to choose where
to archive a second copy. Keep both copies outside the player package.
The build tag selects the matching map, optional Apple
DWARF file or Windows EXE and PDB pair. Apple host line lookup uses `atos`.
Generated wasm2c frames generally resolve to functions and offsets only.
For manual lookup use the build tag and `extra.trace` from the same event.

```sh
python3 updates/symbolize.py path/to/symbols/BUILD_ID.map "0x1234 0x5678"
# Windows requires llvm-symbolizer on PATH and the archived EXE and PDB.
python3 updates/symbolize.py path/to/symbols/BUILD_ID "0x1234 0x5678"
```

Traps retain only frames belonging to the game image. Windows also attempts
to record the exception PC. POSIX fatal signals use a preformatted record
and the interrupted PC when available. They do not unwind a damaged stack
or replace an existing signal handler. OS and driver frames, optimized-away
calls, source lines in link maps and full native freeze stacks are unavailable.

### Offline verification

Run from the repository root with the usual local assets and disposable save.

```sh
./scripts/assets/game-assets prepare
cargo test --locked --manifest-path updates/core/Cargo.toml
python3 updates/test_symbolize.py
KANTO_REPORT_GAME_TEST=1 python3 updates/test_reports_game.py
```

The optional game suite runs hidden, single-screen sessions. It checks Lua
and coroutine errors, consent refusal, 50-event rollover, script locations,
a trap and a freeze.
It passes disposable queues to a loopback-only fake server. Do not point
the queue test at a player profile. The test removes acknowledged records.
