# Inventory and reconstruction from Japanese HeartGold

## First launch and shared cache

### Players

The [Eidos](../../eidos/launcher/src-tauri/src/heartgold.rs) launcher checks the active mods of the profile before starting the game. If Kanto lacks resources and the cache is absent or invalid, choose a Japanese HeartGold ROM unmodified in `.nds` format. Only the IPKJ revision whose hash is declared in [source.py](source.py) is accepted. Black and White retain their usual import. Direct engine launch bypasses this step.

The [converter](player.py) delivered with the launcher works offline. It does not contain the ROM. The launcher checks [582 direct outputs](../../eidos/launcher/src-tauri/src/heartgold.sha256) and [141 Kenon outputs](packs.sha256) before publishing the cache under `launcher/heartgold-ipkj-v1` in the Eidos data directory. It installs the missing files in the mod. Even if the profile is complete, it replaces the old copies of the repository whose path and SHA-256 appear together in [legacy.sha256](legacy.sha256). A second profile uses the same cache. A cancellation or error prevents the launch. Local changes are retained.

### Compilation of the launcher

Build on each target platform from the full repository. Cargo launches [build-heartgold.py](../../eidos/launcher/build-heartgold.py) to prepare the converter and Kenon for Tauri. This step uses Python 3.10+ with venv, pip and PyInstaller. The player does not install any Python dependencies. To test with a local ROM from `eidos/launcher/src-tauri`, run `DATA=/path/to/Noir.nds HEARTGOLD_JP=/path/to/HeartGold.nds cargo test --lib heartgold -- --include-ignored`. After modifying the recipes, check the new releases before updating the prints. Exclude the `sdat.txt` sound manifest that belongs to the mod.

### Portable version of Kanto for Windows

Open `eidos.exe` in the extracted folder. Follow the prompts for the
[required games](../../README.md#run-locally). The launcher reuses completed
imports. Select **Play** when setup finishes. Saves stay in `profile/saves`.

Build with `./scripts/release/deploy build --platform windows`. The DLL uses the same C extractor and the same Rust converter as the other platforms. Player ns need neither Python nor Kenon. To update the DLL, follow the [publication guide](../../updates/README.md).

Build the Kanto setup artwork with Node 22.2 or newer, `@resvg/resvg-js`
2.6.2 and the WASI SDK. Prepare the English Black and Japanese HGSS archives
first. The title generator reads the original layers in a/0/2/6 and a/0/4/6
and the English Black 2 cartridge. Keep the private art outside the repository.
The existing home screen is independent. Use `-` for a neutral, text-only build.

```sh
node updates/ui/launcher.cjs /path/to/Black2.nds ~/.config/kanto-deploy/ui
```

### Development in the repository

The `./scripts/game/play` macOS script also prepares Kenon sources and maps. The first import creates an isolated Python environment and installs the [dependencies](requirements.txt) with pip. It takes Python 3.10 or more and access to the Python registry at this stage. To prepare a hidden session, use `HEARTGOLD_JP` or provide the file once in command line.

```sh
./scripts/assets/game-assets prepare --rom /path/to/HeartGold.nds --black2 /path/to/Black2.nds
./scripts/assets/game-assets catalog
./scripts/assets/game-assets catalog --find cycle_bike
```

Kanto requires one cartridge from each pair. Black or White and Black 2 or White 2 support EN, FR, DE, IT and ES. Use Japanese HeartGold or SoulSilver for the second slot. Local setup accepted a .nds or single-game ZIP for `--black2`. The [trainer generator](../../updates/generators/pwt.c) reads NitroFS file 418 and verified tall members for each of the even animated battle portraits. All target slots follow Black的s 760 original members. Local setup caches all NitroFS files by ID under `extract/black2/raw/`. Later recipes can use the cache without the ROM. The publisher still uses the original Japanese HeartGold reference to build conversion recipes.

The cache is located in `~/Library/Caches/kenon-assets`. The variable `KENON_ASSET_CACHE` allows you to choose another location. The lock serializes competing creations. Each worktree receives its own copies of ignored outputs. The command migrates the same old copies as the launcher, including `maps/plans` work images specific to the repository. Local variants are stored and listed in `extract/preserved.txt` if necessary. To restore an output, move the local copy and then restart `./scripts/assets/game-assets prepare`. A deleted raw cache requires the ROM again. No copy of the NDS file is kept.

- `extract/black/raw` points to the Eidos or `DATA` data directory.
- `extract/heartgold/raw` contains the 511 NitroFS files, including unnamed entries under `_unnamed`. The `files.json` file lists the ID, path and size.
- `extract/heartgold/kanto` contains the recipe outputs and the 3D ZIP generated from [library.tsv](library.tsv). Its 3,490 resources and index are compatible with historical scripts.
- `extract/black/catalog` and `extract/heartgold/catalog` contain galleries. Open offline `index.html` or read `index.json`. The command line search returns a JSON object by result with the preview path.

The gallery generation is separated from the game and requires Cargo. The categories cover decor models, textures, overworld sheets, trainers, icons and animations. The animations are indexed by archive, member and position, without animated reading. The numbered PNG boards refer to the local index in the folder. For the models, the dimensions are in squares, in the order width, depth and height. The images use the pixels. The `kenon_candidate` identifiers are calculated before recording in the compiler. The icons indicate the image and palette members, not the object number. The raw files remain available even without thumbnails.

## Independent verification

From the root, in a Python virtual environment:

```sh
python3 -m pip install -r assets/heartgold/requirements.txt
python3 assets/heartgold/rebuild.py /path/to/HeartGold.nds
python3 assets/heartgold/rebuild.py /path/to/HeartGold.nds --output build-hg
```

Without options, the command reconstructs into a temporary folder, compares the list of outputs and checks their contents with the working files. With `--output`, it creates a new folder and refuses to overwrite an existing folder. It uses the repository scripts, the tables below, the fixes and the mod's text manifest. It does not read the model ZIP or the reference PNGs to produce outputs.

## HGSS reconstruction inventory

| Count | Resources | How to reproduce |
| ---: | --- | --- |
| 151 | Original models, textures and animations | Extract the offsets in [models.tsv](models.tsv). |
| 36 | Modified façades and doors | Apply binary patches to the Japanese originals. |
| 9 | Route 17 | [Split blocks 176–179](../models/hgss/cycling/) into east and west halves, adjust terrain and water, and select textures from bank 16. |
| 18 | Streets | [Crop and adjust palettes](streets/recipes.json) from `a/0/4/4`. |
| 1 | Trainer Card | Derive the eight portraits in `kanto.leaders` from VS banners. |
| 57 | Floors, walls and rugs | [Kenon](../../kenon/core/src/bin/kenon-map/hgss/room/extract.py) crops, resizes and tiles textures from `a/0/4/4`. |
| 14 | NPC sheets | Apply the [offsets](sprites.tsv) to `a/0/8/1`, convert palettes and reorder 12 poses. Shift the captain up 1 px, the casino guest right 2 px and up 1 px, and Lance left 1 px. Ignore RGB values of transparent pixels. |
| 5 | Custom NPC sheets | Follow the [pose order](walking.py) for Brock, Misty, Blue, Oak and Lt. Surge. |
| 1 | Bicycle prop | Use the red `c_bike01` texture of `cycle_bike01`, member 83 of `a/1/4/8`. |
| 4 | Additional walking sprites | Red, Archer, Ariana and Petrel. |
| 82 | Battle portraits | Nine sets of eight members plus five animation files each for Lorelei and Agatha. |
| 28 | VS banners | Eleven individual trainers, two Team Rocket emblems and the executives’ composite portrait, each with a palette. |
| 440 | Sound library | 362 sequences, banks and samples from the [catalog](../music/hgss.csv). |
| 3 | Oak’s lab | Copies of sequence 1103, bank 700 and sample archive 700. |
| 24 | [Slot machines](../casino/README.md) | Three Lua modules, 15 sequences and three bank/sample pairs. |
| 2 | Metadata | Music catalog and sound manifest with a regenerated casino section. |

## Characters and combat

The perimeter covers the characters used by Kanto. Unused reference plates are not reconstructed. The comparison relates to the cells read by Kenon. It ignores the margins, credits and accompanying drawings of composite boards. Portraits and banners are generated separately.

- The 12 poses of Brock, Misty and Blue are re-ordered in the areas that Kenon then re-centers on the feet. The two green pixels added to the steps of Ondine are preserved. Chen uses columns 1, 2 and 4 on a double scale.
- The supplied Lt. Surge file contains 2,904 RGBA colors. The reconstruction directly uses the 16 palette entries of the member 162. The control checks the RGBA hash of this own version. It differs from the reference board, kept in the repository.
- [portraits.tsv](portraits.tsv) lists HGSS source members, destinations, offsets,
  palette indices and BGR555 adjustments. [The converter](portraits.py) reads
  battle poses from `a/0/5/8` and VS banners from `a/1/0/9`. It reverses the two
  blocks for Giovanni’s banner. Verification compares decompressed LZ11 data.
  [PWT battle portraits](../sprites/compat-battle.md#kanto-battle-portraits) use
  a separate import. The HGSS catalog still indexes the original poses.
- The portraits and banners have their own numbers, after the 760 members of `a/0/7/2` and the 44 of `a/1/8/0`. Never replace those of Black. The mod associates them with its [classes of trainers](../../eidos/docs/game-tables.md#trainer_classestxt). [obsolete.sha256](obsolete.sha256) lists the copies that the old versions placed on the trainers of Black. `./scripts/assets/game-assets` and the pitcher remove them.
- Oak's portrait comes from members 10 and 11 of `a/1/2/0`, his drawing in the introduction. The pixels are preserved and the animation is displayed at 66%.
- The external creations of Lorelei and Agatha remain intact, including portraits and banners. See [credits and conditions](../sprites/README.md#elite-four).
- The Cerulean City bike (`bike.png`) takes on the texture integrated with the model of the shop HGSS. The generator centers the drawing, aligns the wheels on line 30 and repeats the laying on the board of 256 × 256 pixels. Kenon keeps the code 196 and the member 767 for the seven bikes of the shop and the three street bikes. The player's bike remains unchanged.

## 3D edits

Each line of [models.tsv](models.tsv) indicates output, source NARC, member, position, size and SHA-256 hashes before and after processing. The 36 files of [patches](patches/) contain only BSDIFF differences. An unexpected source or output interrupts generation.

- Variants 1015, 1280 and 1288 start from 15, 280 and 288 respectively.
- Doors 16 and 220 have two doors. The museum 293 has a new entrance. The [doors](../models/hgss/gym_doors.py) and the [museum](../models/hgss/pewter_museum.py) also have historical generators.
- Other changes include window materials, ladders, walls and facade geometry. See [detail by city](../models/hgss/README.md).
- Kenon reads both gym door animations from Black’s `a/2/2/9` archive
  (member 32, local ID 93) during map compilation.

To save a model edit, extract the source segment indicated in the table, check its hash and generate `bsdiff4.diff(source, output)` from the two bytes suites. Save the result on `patches/<nom>.bsdiff`, specify `bsdiff` and update the output hash. Relaunch the complete check with the ROM. The inventory test alone does not validate the application of the patches.

## Map compilation

The [compiler](packs.py) reads the plans of the repository and uses the Black or White ROM chosen in Eidos. For the development, `DATA` indicates this ROM or its extraction. The Kenon binary reads the models and textures produced by the conversion in `KENON_ROM_ASSETS`. Without this variable it consults the worktree. The [manifest](packs.sha256) lists 141 outputs, including 84 map blocks, 8 texture banks for maps, 8 building packs and their 8 texture banks, member 29 of `a/0/6/9` and 32 sprites. The 779 and 780 locations remain reserved for the external creations of PurpleZaffre. The 764 sprite uses Lt. Surge's IPKJ board instead of the old noise capture.

To modify these resources, update the plans or recipes and then compile in a new directory with `./scripts/maps/kenon-map compile maps/plans OUTPUT`. Compare the files in `OUTPUT/mod`, then publish with `./scripts/maps/kenon-map sync`. The commands `sync`, `watch` and `dev` update the hashes in `packs.sha256` to each publication of Kanto. If a declared file is missing, the publication stops. Commit `packs.sha256` with `kenon-map.json`. The manifest describes the base that players have already imported. A new or changed HGSS resource goes through a [WebAssembly program](../../updates/README.md#generating-resources-on-the-client) and `.gitignore`. Publishing these keep the distributed hash in `packs.sha256`. The Champion's room works this way, with block `a/0/0/8/1560` and bank `a/0/1/4/284`. `./scripts/assets/game-assets prepare` installs these versions for local play and keeps the base in the cache.

The [historical sprite index](../sprites/hgss/README.md) keeps the credits. PNGs are consulted in local catalogues. PurpleZaffre's mixed ZIP remains local. [Other sounds](../music/README.md) and external illustrations have their own re-use conditions.
