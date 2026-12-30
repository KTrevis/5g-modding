# Publish Kanto

Run `./scripts/release/deploy` from the repository root. Use the arrow keys and Enter to choose the game, the [Metaxy](../metaxy/DEPLOYMENT.md) relay or local preparation. Space checks or unchecks a mod. Check the summary before confirming. Both services use the same VPS.

## Launcher release notes

Before publishing the game, use the [Kanto changelog skill](../.agents/skills/kanto-changelog/SKILL.md)
to compare the planned release with the live version. Write the notes in English.
Run `./scripts/release/deploy changelog` to verify the public manifest with the channel key and
show the release version, mod commit, selected mods and notes. This command is read-only.

To add a page manually, run `python3 updates/changelog.py` with one to three
quoted English sentences of up to 56 characters each. With no arguments the
command validates and prints the [history](changelog.json). Keep this file
in Git. An empty list clears the launcher notes on the next game update.
Manual deployments use the file directly. Reports-only updates preserve the live notes.

The launcher shows the latest page after sync and before play. Players can
browse up to five pages by mouse, touch or keyboard. The installed signed
manifest also supplies notes offline. The launcher hides the panel when
there are no notes. Windows, macOS, Linux and Android need a launcher build
with this feature. Later notes ship through `./scripts/release/deploy game`.

## First publication

1. On macOS or Linux, install Python 3.11 or later, pip and OpenSSH. The first launch installs Rich, Questionary and cryptography in the user cache. The Windows compilation also uses Zig and Rust.
2. On the Linux VPS, install Docker, Compose v2 with `--wait`, tar, flock and sha256sum. The SSH account must be able to use Docker without sudo.
3. Choose **Game** or **Metaxy**. Check or modify the pre-filled SSH target and port. Leave the port empty to use the OpenSSH configuration. Upon confirmation, the script records the common settings in `~/.config/kanto-deploy/vps.json`. The relay uses port 4141 and the update server uses port 8080. The script does not change the firewall. Check both addresses in the summary.
4. Choose **Game** and then mods to publish. The script releases Lua files, libraries, data tables and maps from local sources, including uncommitted changes. No Windows ZIP required.
5. To generate a first Windows client, choose **Local build** and enable Windows from the platform list. The CLI compiles the engine and tools from the repository. Distribute the ZIP produced by a trusted channel. Close the game and extract the new ZIP into the same parent folder. Keep `profile/`, `extract/` and `heartgold/`. Run `eidos.exe` to start the game.
6. Save the `~/.config/kanto-deploy/signing.key` private key offline. Keep it on the publishing machine. Clients and the server must keep the same publication key. To switch machines, transfer the key before restarting the script. Changing the public key or integrated URL requires reconfiguring the clients.

The server keeps the archives in `~/.kanto-updates/public/`. The Compose project is called `kanto-updates`. On the VPS, run `cd ~/.kanto-updates && docker compose -p kanto-updates ps` to see its state. The `metaxy` project and its volume of worlds are independent.

## SSH preferences

The CLI saves the target, port and mods in `~/.config/kanto-deploy/vps.json` with owner-only access. A local compilation keeps the target of the VPS. Cancelling before confirmation preserves the previous settings.

In an interactive terminal on macOS, the CLI uses the keychain for SSH passwords (`Kanto Deploy SSH` service). If the password is refused, enter the new one on the following request. Confirmation requests and temporary codes remain manual. SSH keys remain managed by OpenSSH. The CLI complies with any existing `SSH_ASKPASS` or `SSH_ASKPASS_REQUIRE` settings. On Linux, use the usual SSH agent.

## Game Scope

The five platforms read the same signed manifest (format 3, API 7). The Rust client checks the signature before selecting its packages. Windows uses `engine`, `windows_ui`, `windows_bootstrap` and `windows_assets`. macOS and Linux choose their application in `desktop`. Android uses `android`. Mods and maps are common.

### Engine compatibility

In [engine.json](engine.json), `current` indicates the generation of the compiled engine. Increment this number for a new native capability. Increase `minimum` only when the content requires this capability. Both values start at 1. The mobile build number remains independent.

The signed manifest contains `min_engine`. An outdated client keeps the installed content and logs the reason in `tools/update.log`. On Mac, Linux and Android, the client is looking for an up-to-date application. Windows installs the engine and content in the same transaction. If the Windows engine kept on the server is too old, the publication requires it to be rebuilt. Distribute compatible mobile applications before raising the minimum.

### Windows upgrade from engine 5

Include Windows in the first engine 6 deployment. The publisher keeps two
independently signed releases in the same response. The outer release retains
the last two-ROM mods and maps and updates the Windows runtime, launcher and
bootstrap. Keep those package ZIPs available for players who skip releases.
The Windows process must exit before the new launcher can take over.

On restart, the new launcher checks the existing Black and HeartGold imports
and asks for Black 2 or White 2 if missing. Engine 6 reads the signed
`engine6` entry from the network and commits it after the required import.
The installed state always describes the outer release until that commit.
Content-only and reports-only publications retain the upgrade path.

### Require an additional Nintendo DS game

Kanto requires Black or White (EN, FR, DE, IT, ES), Japanese HeartGold or SoulSilver (IPKJ/IPGJ), and Black 2 or White 2 (EN, FR, DE, IT, ES). [roms.json](roms.json) declare additional mandate cartridges. For unanticipated imports, set `KANTO_ROM_BLACK2` to the Black 2 or White 2 .nds path. The stable `black2` description covers both games. The client checks the header and the required PWT data. It stores all NitroFS files by ID in `roms/black2.nitro` with a SHA-256 trailer. A complete legacy Black 2 cache remains valid. A profile with only the old PWT archive needs one more import. The picker can then release the original ROM. HGSS checks the archive used by the conversion receipts. Unbound and accepted a removal.

Distribute the engine 4 and its launcher on Windows, Android, macOS and Linux before publishing the first requirement. On Windows, let the launcher replace itself when the game closes and then restarts. Old boot programs do not know how to request a third ROM.

1. Read a local reference copy with the script below. The name `demo` is a stable identifier, in tiny spaces without spaces. The last argument tells the player the title, region and version to choose from.

   ```sh
   python3 updates/roms.py --add /path/to/game.nds demo "Demo game - Europe"
   ```

2. Check the new entry in [roms.json](roms.json). Only the title, ID, game code, size and SHA-256 hashes are saved. To change the accepted version, replace the entry with the result of the command without `--add`.
3. In [recipes.json](generators/recipes.json), use an entry like `rom/demo/42` to read NitroFS file number 42. The number refers to the file in the game's FAT, not an internal member of NARC. The ROM is mandatory even if no generator reads it yet.
4. Publish with `./scripts/release/deploy game`. The server receives the signed manifest and programs. Keep ROMs and extractions out of the repository.

Other descriptors require a complete ROM of at most 512 MiB. It keeps NitroFS files by number in `roms/<sha256>.nitro`. It checks this cache on startup. Changing the files used by the programs does not require a new import. A change to the required ROM or a corrupt cache triggers a new request. In windowless mode, provide a local path with `KANTO_ROM_DEMO` for `demo` ID.

The player must provide each ROM before they can start the game. Cancel closes the launcher. The last signed requirement received is kept in `tools/required-release.json` while waiting, including offline. A client who has never received the publication cannot know it. To remove a requirement, also delete the recipes that use this identifier and publish a new revision. The local cache remains intact.

### Generating resources on the client

Kanto requires engine 6 for signed portrait selectors and full sequel imports. Distribute compatible clients for Windows, macOS, Linux and Android first. Then, `./scripts/release/deploy game` compiles the programs of [generators](generators/) with the Eidos WASI SDK. The signed `maps` archive contains WebAssembly modules, settings and original GLB and PNG artwork. This command does not launch any HeartGold converters. It continues to publish Kenon maps and other files created by mod authors.

To change the empty slots of the pouch, modify [holes.c](generators/holes.c) for the single-screen map or [plate.c](generators/plate.c) for the DS plate. Publish with `./scripts/release/deploy game`. The client regenerates the silhouettes from mesh or tiles. It keeps files whose entries, program and size limit are unchanged. The old development files in `mods/kanto` remain usable with the local launcher.

- [recipes.json](generators/recipes.json) lists operations in dependency order.
  Inputs come from the package (`art/`), the IPKJ NitroFS
  cache (`raw/`), Black or White (`black/data/`), the HGSS library (`library/`),
  Black 2 or White 2 (`rom/black2/<file ID>`), Kanto (`base/`) or previous
  operations (`generated/`). All three imports retain the complete NitroFS
  data locally. New signed recipes can select other files without a new import.
  For [PWT portraits](generators/pwt.c), pass `u32/<member ID>` as a
  little-endian selector before `rom/black2/418`.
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
- The Champion generator also extends terrain banks 282–284 with [tree textures](../kenon/core/src/trees.rs). It reads Black’s terrain archive and adds Floccesy Town’s spring tree from Black 2 NitroFS file 361, member 214, to bank 284. The offline import keeps all three original banks intact.
- The [station generator](generators/station/) builds the hall, platform,
  shared texture bank and two furniture files. The collision masks come
  from the two Saffron plans at build time. The [shared model code](../kenon/core/src/station.rs)
  combines the closed train of field block 264 with the glass roof of
  boarding scene 0. The same generator builds Mt. Moon Square and its shop
  from HGSS blocks 393, 394 and 234, including the pond reflection, the animated
  shop door and the stairs. It copies Like Mail to the new Heart Mail slot 678.
  Both Rust generators use [the same ABI](generators/wasm.rs).
- The cache is found in `tools/generated` and its index in `tools/generation.json`. The game applies explicit model patches last. ROM sources and backups are never destinations.

The native import base retains its two reference recipes. The Python scripts that make them and the Kenon map compiler remain development tools. A modification of these scripts does not automatically become a WebAssembly program. To change the result remotely, implement the transformation in a generation program.

### Following Pokémon

The `followers` mod is checked by default for a new selection. If the launcher has stored a selection, check `followers` in **Mods**. QoL's Better Shinies option customizes the colors after restarting. The signed package includes PNGs declared in the overworld table, credits and licenses. Work sources and local previews remain excluded.

Versions with `followers` require engine 2. Generation 1 client rejects PNG in a mod before checking the application update. For migration, first distribute generation 2 clients with `followers` unchecked, then activate the mod. Players still on generation 1 after this activation will have to install the new client manually.

### Additional trainer classes

The `kanto` mod declares its trainers in `trainer_classes.txt` and requires engine 5 for the Rocket class emblems. An older client keeps its contents installed.

### Publish remote applications

Kanto builds for Windows, macOS, Linux and Android include signed updates, GlitchTip and player privacy controls. The build checks the update channel, the GlitchTip configuration and the corresponding code presence in the binaries. The signed manifest and the player’s consent determine whether the client sends reports.

For Android test clients, choose one of the following commands.

```sh
./scripts/release/deploy game --platform all --android-debug
./scripts/release/deploy game --platform android --android-debug
./scripts/release/deploy game --platform windows --platform macos --platform linux
```

With **Game**, `all` refers to Windows, macOS, Linux and Android. For a signed Android release, remove `--android-debug` and configure the keystore. The local command `build` remains separate from the publication. Omitting a platform keeps its latest version on the server. `./scripts/release/deploy game` alone updates the content. Maps remain in a single archive. `--windows-engine` remains an alias for `--platform windows`.

On Mac, the publication targets the compiled binary architecture (arm64 or x86_64). Linux targets the AppImage x86_64. The client checks the signed manifest, size, SHA-256 and paths, then the local signature of the Mac bundle or the AppImage header. Install the application in a writable folder. The file system must accept the atomic exchange of two paths. On Linux, run the AppImage directly. An extract executable does not replace itself.

The current game keeps its content. Relaunch the application to use the new version. In case of failure, consult `tools/desktop-update.log` and `tools/update.log`. The client keeps a single previous version per application in `.kanto-previous-<application-name>`. To restore it, close the game and return this copy to its offline location. Correct the publication before reconnecting. Do not store files in this folder.

### Windows installation

Open `eidos.exe`, the only file at the root of the decompressed ZIP. The launcher updates and starts `tools/game.exe`. SDL remains next to the engine in `tools/`.

### Windows native launcher update

Windows ZIPs do not contain either Python or Kenon. The DLL loads both conversion recipes and import manifests. It restores the necessary files to the boot program in `tools/` before syncing.

Launch `./scripts/release/deploy game --windows-engine` to publish the changes. The `windows_ui` package contains only `launcher.dll`, its copy of `SDL3.dll`, `home.png`, `setup.png` and `buttons.png` in `tools/ui/`. The original ZIP contains these five files from the same signed package. Check images before publication, including [local screens](#launcher-screens).

Once the imports are checked, the client downloads the updated package to `tools/launcher-next.zip` during the normal update. The change takes effect at the next launch, even offline. Before loading the DLL, `eidos.exe` checks the signature of the installed manifest, the file list, the size and SHA-256 of the package. It keeps the previous files in `tools/.trial` until the launcher returns. Mod synchronization uses a separate log in `tools/.pending`.

If the load fails, the client restores the five files and tries again with the previous launcher. A failed initialization or a shutdown during the launch triggers the restoration at the next start. See `tools/launcher.log` in case of failure. A corrupt pending archive is downloaded again at the next revision published. After a load failure, publish a corrected package with a new hash to prevent repeated retries. Launcher rollback ends when `kanto_launch` returns after the player selects **Play** or closes the launcher normally. It does not cover the running game. Keep this interface and its C signature.

### Windows Startup Program

To migrate a former client, close the game and replace once `eidos.exe` at the root with the new ZIP. Keep the `tools` directory, profile and imports. The new ZIPs already incorporate this capability.

`./scripts/release/deploy game --platform windows` also publishes the boot program, the audio banks added by the mods and the default settings. ROM files and personal settings remain local. The program keeps the boot lock during the replacement. A copy of the current program awaits its closing, checks the signed manifest and `tools/bootstrap-next.zip`, and then replaces `eidos.exe`. In case of any problem, consult `tools/bootstrap.log`. To restore the previous program, close the game and copy `tools/bootstrap-previous.exe` to the root under the name `eidos.exe`.

### Maps

With the `kanto` mod, the manifest contains a `maps` package of about 8 MB. It brings together our `mods/kanto/a` files and mod images, including untracked files. The client downloads it as soon as a file changes and installs it with scripts. Clients built before supporting maps ignore this package and always receive scripts. Rebuild and redistribute the five clients once to activate.

The files converted from HeartGold (lists `heartgold.sha256` and `packs.sha256`) remain with the player. The patches below allow you to modify the resources already imported. Mods can reference the library resources without changing the client. Adding a conversion format or changing the engine still requires a new version. A map removed from the package remains on disk, except for the old known copies that masked the content of Black. A removed fix stops applying.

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
4. Commit only the project-specific patches and sources. Publish with **Game**. Only one ZIP `maps` contains the differences and maps. Any modification of a fix results in the download of the full ZIP. A new Windows client also receives the differences in its ZIP.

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

## Build the clients

Choose **Local build** then select platforms with Space. Check that the URL is accessible from the devices before compiling. A loopback address points to the device itself. The `~/.config/kanto-deploy/channel.json` file contains the URL and the public key.

For the five targets on an Apple Silicon Mac, install Rust with Cargo, Xcode, CMake, Ninja, SDL3, the JDK, Android SDK and Android NDK. Linux requires Docker and the module tools (CMake and Ninja). The compilation calls `./scripts/assets/game-assets prepare` to prepare local resources. The first build downloads the compilation tools and dependencies. Provide several free GBs.

```sh
rustup target add x86_64-pc-windows-gnu aarch64-linux-android aarch64-apple-ios
./scripts/release/deploy build --platform all
```

Repeat `--platform` for a subset. The five targets share a compilation of the WebAssembly module. The default build folder is `~/.config/kanto-deploy/build`. Other worktrees have separate subfolders.

- Windows x64 produces `~/Downloads/Kanto-Windows-x64.zip` with `./scripts/release/deploy build --platform windows`.
- macOS produces `eidos/Eidos.app` in the build folder with built-in SDL3. The local signature allows testing. To distribute the application out of this Mac, provide the Developer ID signature and notarization.
- Linux x86_64 produces `linux/Kanto-Linux-x86_64.AppImage` in the build folder with `./scripts/release/deploy build --platform linux`. The engine is compiled in a container Ubuntu 22.04. It takes glibc 2.35 or later to play. Make the file executable with `chmod +x`, then open it. SDL3 and the downloaded tools remain in the Docker `eidos-linux-cache` volume.
- Android ARM64 produces an APK signed in `eidos/android/app/build/outputs/apk/debug/` or `release/` according to the key.
- iOS ARM64 produces `ios/eidos.app` in the build folder. Sign to install.

### Android ARM64

Installing once the client who can process signed updates (build 301 or later). `./scripts/release/deploy build --platform android` uses the configured keystore or local debugging key for testing. A publication with the latter explicitly requests `--android-debug`. Test APKs are not suitable for public distribution.

The number automatically progresses from 302. The last number and fingerprints of the test and distribution certificates are kept in `android-build.json` under `KANTO_DEPLOY_HOME` for all worktrees of this machine. On another station, use `--mobile-build N` with a number higher than those already distributed. Keep the same signature key. A local build does not send anything to the VPS.

At the start, the client checks the manifest, the announced certificate and the version number before downloading. It then checks the size and SHA-256 of the archive, the name of the package, the number and the certificate of the APK. Only this private APK is accessible for read by the installer. Android asks for confirmation of the player and can propose to him to authorize this source. If the player cancels, the client keeps the game installed and reuses the archive verified at the next sync. See `tools/android-update.log` in case of failure. The publication refuses a change of certificate or a number less than or equal to the number published.

For a signed distribution, configure `EIDOS_KEYSTORE`, `EIDOS_KEYSTORE_PASSWORD`, `EIDOS_KEY_ALIAS` and, if necessary, `EIDOS_KEY_PASSWORD`. The CLI checks the APK with Android SDK tools. It does not publish anything on the blinds.

### iOS

The local build `./scripts/release/deploy build --platform ios --mobile-build 301` provides `CFBundleVersion`. Sign the application with the appropriate distribution profile and use the usual channel of the platform.

### Launcher screens

The launcher uses the three-column [setup artwork](../assets/heartgold/README.md) from `~/.config/kanto-deploy/ui/setup-pairs.png` and the existing private `home.png`. Old two-column setup images are ignored. Builds without private artwork use the build-in text theme. Deployment with `--windows-engine` sends them to Windows players. Other platforms retain the theme of the build.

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

## Subsequent releases

Relaunch **Game** without recreating the client ZIP. The script compares the hashes with those of the server. It sends the new archive by SSH, checks the files on site and replaces the last manifest. The old archives remain available for the current downloads. Their cleaning is manual.

- For a quest, a Lua library or a map, modify local sources.
- To add a mod, create `mods/<id>/eidos_mod.json` with a Lua, `library: "lua"` or `code: "mod.wasm"` entry point. Compile the WebAssembly module before selecting it.
- **Mods** lists all manifests. [mods.txt](mods.txt) mods are checked at the first launch. The CLI then remembers the exact selection for **Game** and **Local build**, even if the connection fails. Validate with Enter after selecting at least one mod and all its dependencies. The selection replaces the previous one.
- For a new native feature, publish the relevant desktop targets with `./scripts/release/deploy game --platform …`. Redistribute the iOS app separately.
- Common content includes maps, Lua scripts out of tests and types, mod manifests and text tables at the root and under `eidos/tables`. Check text files before publication. The script excludes ROMs, extracted archives, sound banks and backups. The theme of the Windows launcher travels in its own signed package.
- On Windows, also publish `--platform windows` to update the boot program, audio banks and default settings. The launcher, extractors and recipes follow the DLL.

The client checks the Ed25519 signature of the manifest and then the size and SHA-256 of the modified archives before installing the version. The revision depends on the clock of the publishing machine. Each local build and each publication automatically receive an identifier based on the date and UTC time of this revision. To return to a previous version, republish its sources and build with a new revision. Backups are not automatically migrated.

If the server is unavailable or a check fails, the client keeps the local version. See `tools/update.log`. In case of interruption during copying, the next launch restores the saved files before trying again. Local changes to the managed files can be overwritten.

## Direct commands

These commands run without confirmation. Without `--mod`, the script resumes the stored selection. With `--mod`, it returns the basic mods and adds each specified mod. The 19 basic mods appear in [mods.txt](mods.txt). The SSH target can be an alias. The script uses the host name resolved by OpenSSH. If the VPS has another public address, specify `--host` once. The client uses the host of its update URL for Metaty. At each launch, it synchronizes only `relay` and `relay_port` in the `[network]` section of `profile/settings.ini`.

```sh
./scripts/release/deploy relay joueur@vps
./scripts/release/deploy game \
  --client ~/Downloads/Kanto-Windows-x64.zip
./scripts/release/deploy game --mod navdex
```

Use `-p` to change the SSH port and `--port` to change the selected service. After a port change of the relay, republish the game to broadcast this port in the signed manifest. For HTTPS, use `./scripts/release/deploy game --local-only --url https://game.example.org` behind a proxy. The same name must also join Metaty directly on its TCP port. An explicit new SSH target replaces the stored VPS. A local preparation reuses the configured VPS or, failing that, the local loop.

## Isolated local test

```sh
export KANTO_DEPLOY_HOME="$(mktemp -d)"
./scripts/release/deploy build \
  --client /tmp/Kanto-test.zip --url http://127.0.0.1:8080
export KANTO_PUBLIC="$KANTO_DEPLOY_HOME/public"
docker compose -p kanto-local -f updates/compose.yaml up -d --wait
curl -fsS http://127.0.0.1:8080/health
./scripts/release/deploy build --mod navdex
PYTHONPATH="$(echo "$KANTO_DEPLOY_HOME"/cache/python-*-2)" python3 updates/test_release.py
docker compose -p kanto-local -f updates/compose.yaml down
```

The local loop address assumes that the client is running on the server machine. To test from another PC, indicate the address accessible from this PC and set `KANTO_LISTEN` to the desired interface before starting Composure.

## Kanto playtest reports

Every Kanto client built with `./scripts/release/deploy` requires the public project DSN.
Put one unquoted `KANTO_GLITCHTIP_DSN=https://PUBLIC_KEY@glitchtip.nikev.fr/1`
line in `~/.config/kanto-deploy/glitchtip.env` (or under `KANTO_DEPLOY_HOME`).
An explicit environment variable takes priority. A missing or invalid value
stops native builds, including the Windows bootstrap. Content-only publication
does not need a DSN. The build never reads dashboard credentials.

For Kanto, use the dashboard at `https://glitchtip.nikev.fr/` and the build
DSN `https://PUBLIC_KEY@glitchtip.nikev.fr/1`. Set
`GLITCHTIP_DOMAIN=https://glitchtip.nikev.fr` and leave `BASE_PATH` unset.
Caddy redirects old dashboard links and proxies legacy envelope POSTs at
`https://mc.nikev.fr/glitch-tip/api/1/envelope/` directly to the same project.
Expose the project envelope endpoint to testers over HTTPS, suppress proxy
access logs and forwarded client IPs, and enable IP scrubbing at both
organization and project level.
Do not use the SSH tunnel's loopback URL in a distributed client.

### Change automatic reports remotely

Rebuild and redistribute clients once, including mobile apps and the Windows
bootstrap. Edit [reports.json](reports.json) and run `./scripts/release/deploy reports`.
This signs a new revision of the live manifest without publishing local game
content or restarting the server. Each `./scripts/release/deploy game` publication also
includes these settings. Clients use the latest installed settings offline.
Older manifests use the original full report. A change takes effect after
the next successful sync, including for previously queued records.

- `enabled` controls collection and upload. When disabled, pending records
  remain local until reporting resumes.
- `lua` and `freeze` include Lua errors and freezes. Set both to false for
  native faults and traps only. The sender discards excluded events.
- `location` includes the map, coordinates and current quest. History can
  also identify maps, so set `history` to 0 to omit that information.
- `context` includes game state, source revisions and history.
- `history` keeps the last 0 to 50 events in both copies of the history.

The settings filter outgoing data. They cannot change consent, redirect
uploads, execute code or collect new fields. New native capture logic and
DSN changes require a new client build.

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
  queue. Automatic records exclude stderr, raw Lua errors, variable values,
  user identity, ROMs and saves. They contain the signed release version and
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
  fault slot. Each has up to 4 KiB of structured data.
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

### Diagnose a GlitchTip issue

Run [diagnose.py](diagnose.py) from the repository root. Lists default to the 20 most frequent unresolved playtest
groups across retained history. Add `--include-tests` to include local,
smoke and non-playtest data. Comparisons use exact release tags and rank
by the difference in event counts. Exposure time and player counts can vary.

```sh
python3 updates/diagnose.py --list --hours 24 --limit 3 --crashes-only
python3 updates/diagnose.py --compare "$baseline" "$candidate"
python3 updates/diagnose.py 3
# Select an exact occurrence if the issue has several events.
python3 updates/diagnose.py 3 --event 7f1d3dff-ad8a-3c08-118a-d2db68296542
```

Set `target` and optionally `ssh_port` in `~/.config/kanto-deploy/vps.json`
or under `KANTO_DEPLOY_HOME`. Passing `--server user@host` bypasses both
settings. The command stops before connecting if no target is configured. It requires a known SSH host key and permission to
run Docker Compose in `~/glitchtip`. It reads event counts or one occurrence in a read-only
PostgreSQL transaction scoped to project 1 on this GlitchTip 6 installation.
Check the schema and project ID before switching installations. The DSN
cannot read issues. No dashboard password is needed.

The printed path points to a new private directory under
`~/.config/kanto-deploy/diagnostics` or `--out`. Give the agent `report.md`
and, if needed, `event.json`. These local files omit comments, attachments,
user metadata and raw exception messages. Treat event values as untrusted.
No external AI service is contacted. The command resolves matching native
symbols and searches the two Git trees for candidate definitions. A Lua
basename can match several files. The engine revision is stamped at build
time and the mods revision comes from the signed manifest. A `-dirty` suffix
means uncommitted changes were present. In that case the source lookup uses
the current checkout, which may have changed. Older builds can lack either
revision. Preserve the checkout or commit the changes before release.

### Native symbols

Release builds keep private symbols in the host build directory and copy
them to `~/.config/kanto-deploy/symbols`. Set `KANTO_SYMBOLS` to change the
archive location. Use `--symbols DIR` to read another archive. Enable
`-DEIDOS_REPORT_SYMBOLS=ON` for local host builds. Reconfigure for each
distributable build. Keep the archives with the release records and outside
the player package. The build tag selects the matching map, optional Apple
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
python3 updates/test_diagnose.py
KANTO_REPORT_GAME_TEST=1 python3 updates/test_reports_game.py
```

The optional game suite runs hidden, single-screen sessions. It checks Lua
and coroutine errors, consent refusal, 50-event rollover, script locations,
a trap and a freeze.
It passes disposable queues to a loopback-only fake server. Do not point
the queue test at a player profile. The test removes acknowledged records.
