# 5g-modding

Kanto is a Pokémon campaign built with [Eidos](eidos/README.md).
Start with [local setup](#run-locally) to play or edit the campaign.
For multiplayer, see [Local K5 relay](#local-k5-relay).

## Repository guide

| Area | Start here |
| --- | --- |
| Kanto | [Quests and entry points](mods/README.md) · [Lua tests](mods/kanto/tests/) |
| Kanto resources | [HeartGold](assets/heartgold/) · [Sprites](assets/sprites/) · [Sprite credits](CREDITS.md) |
| Wiki | [k5-wiki.pages.dev](https://k5-wiki.pages.dev/) · [Local setup](wiki/README.md) |
| Maps | [Guide](maps/README.md) · [Plans](maps/plans/) · [Design notes](maps/docs/) · [Tests](maps/tests/) |
| Editors | [Kenon](kenon/) · [Pokemaps](pokemaps/) |
| Engine | [Eidos](eidos/) · [Lua SDK](eidos/sdk/lua/) · [Aletheia](aletheia/) |
| Story notes | [Indigo Plateau](docs/plateau-indigo.md) · [Mt. Silver](docs/mt-silver.md) · [Suicune](docs/suicune.md) |
| Translation | [Offline editor](translator/README.md) · [Localization guide](mods/kanto/LOCALIZATION.md) |
| Controllers | [Pairing, drivers and platform support](docs/controllers.md) |
| Updates | [Publish a release](updates/DEPLOYMENT.md) · [Game updates](updates/README.md) · [Metaxy relay](metaxy/README.md) |

## Scripts

Run commands from the repository root. On macOS, you can also open the
`.command` files in Finder.

| Directory | Entry points |
| --- | --- |
| [Game](scripts/game/) | `play`, `play.command`, `play-test`, `check-kanto`, `play-trio`, `eidosctl` |
| [Map editors](scripts/maps/) | `kenon-map`, `kenon.command`, `pokemaps-cli`, `pokemaps.command` |
| [Local assets](scripts/assets/) | `game-assets` |

## Run locally

On macOS, install Python 3.10+, Rust with Cargo, CMake, a C/C++ toolchain,
pkg-config and SDL3 before preparing the game.

Kanto needs one game from each pair. Use Black or White and Black 2 or White 2
in English, French, German, Italian or Spanish. Use Japanese HeartGold or
SoulSilver. Start with the extracted Black or White data from Eidos. By default,
the tools look in `~/Library/Application Support/eidos/extract/data` on macOS.
Set `DATA` to the extracted directory if it is elsewhere.

Run this once before playing, building with Cargo or testing in a fresh checkout.

```sh
./scripts/assets/game-assets prepare --rom /path/to/HeartGold.nds --black2 /path/to/Black2.nds
```

Later checkouts can reuse the local cache with `./scripts/assets/game-assets prepare`.
The first import also accepts `HEARTGOLD_JP` and `KANTO_ROM_BLACK2` as file paths.
Run `./scripts/assets/game-assets catalog` for the [offline catalogs and search](assets/heartgold/README.md).

Run `./scripts/game/play` from the repository root on macOS. It loads Kanto, its shared libraries and the [optional mods](mods/README.md) with a local profile in `profiles/play`.
New games fly over Pallet Town and start in the player's bedroom. Continue keeps the saved position.
Set `SAVE` to run a disposable copy of a specific save. Use `GAME` and `DATA`
to override the local executable and extracted data paths.

The first launch builds Eidos with Lua support in `eidos/build-play/run`. The launcher
fetches the WebAssembly toolchain if needed. Subsequent launches use CMake
to rebuild only outdated targets. Editing a mod alone needs no compilation.
Build output goes to `eidos/build-play/run/build.log`. Setting `GAME` skips
the build entirely.

Run build and SDK commands from `eidos/`. See the [Lua guide](eidos/engine/lua_ui/README.md).
Keep ROMs, extracted data, saves, local tools and build directories out of Git.

## Kenon map editor

Run `./scripts/maps/kenon.command` on macOS with Rust, Node.js and npm installed. The launcher
builds the desktop app and opens it. Open a zone in the world map to see the
3D view. Drag with the right mouse button to look around, middle-drag to pan and
scroll to zoom. Move with WASD or the arrow keys. Q raises the camera
and E lowers it. Press F to fit the map. Use Game for events and prop placement.

Run `./scripts/maps/kenon-map dev` to open the editable Kenon project
in 3D. Save a plan in `maps/plans/` to update the shared project in `mods/kanto/`. Use
`./scripts/maps/kenon-map watch` if Kenon is already open. See the [map CLI guide](maps/README.md)
for the asset catalogue, terrain, validation and export.

For live development, run `./scripts/maps/kenon.command --dev` and use the **kenon · dev**
window. Vite updates the interface on port 1420. Tauri rebuilds and restarts
the app after Rust edits.

The local [Kenon fork](kenon/README.md) is based on
[Project-Holon/kenon at 85d2052](https://github.com/Project-Holon/kenon/tree/85d205280a18dbe7b26054ded7f9ecba7ff494b5)
and retains its [MIT license](kenon/LICENSE). The 3D view uses Kenon's scene
and the existing project. It does not change the terrain geometry.

## Automate mod development

Use `./scripts/game/play` for a visible development session, `./scripts/game/play --no-dev` to disable
agent access, or `./scripts/game/eidosctl start` for a hidden session on a disposable copy
of the demo save. Set `SAVE` to choose another save for that session. List games across
worktrees with `./scripts/game/eidosctl sessions`. See the [CLI guide](eidos/docs/dev-cli.md)
and the [extend-eidosctl skill](.agents/skills/extend-eidosctl/SKILL.md).

Run `./scripts/game/check-kanto` for the desktop regression suite. It needs
the local game assets, Lua 5.4, FFmpeg, uv and the empty-party demo save in zone 391.
Set `SAVE` if the demo save is elsewhere. The checks use hidden, single-screen
sessions with disposable profiles. They start a new game, follow both paths
out of Pallet Town and verify the first partner. They also cover field movement, regional menus,
Fly, shops, saves, mod reloads and [HD-2D lighting](eidos/docs/look.md#test-hd-2d-lighting).
They do not play through battles.

## Contributing

No submodules are required. To work in a separate directory, run
`git worktree add -b my-feature ../my-feature main`. Each worktree has its
own sources and launcher. See [project conventions](AGENTS.md).

The [offline checks](.github/workflows/checks.yml) run from the repository root with Python 3.10+ and no game data.

```sh
python3 -m unittest discover -s translator -p test_translate.py
python3 translator/translate.py --lang html
python3 -m unittest discover -s updates -p test_symbolize.py
```

## Local K5 relay

Run `./scripts/assets/game-assets prepare` in a new worktree. With Rust and Cargo installed,
start the [relay](metaxy/README.md) from the repository root with:

```sh
(cd metaxy && cargo run --locked -- --bind 127.0.0.1 --port 4141 --world-store worlds)
```

In Eidos network settings, set the relay address to `127.0.0.1` and the port
to `4141`. This setup accepts local connections only. The fork uses
`k5-net/1` with or without Kanto. Run `(cd metaxy && cargo test --locked)`
to test the relay.

## Source history

The current upstream baselines are
[Project-Holon/eidos 0.3.2 at ddb4853da](https://github.com/Project-Holon/eidos/commit/ddb4853dae6a71e3758a23beb8cbf58c75d1c9a9)
and its pinned dependency
[Project-Holon/aletheia at 59ea5f706d](https://github.com/Project-Holon/aletheia/commit/59ea5f706d1ffd03c8f3b027a09a344ad43175ee).
Each directory also contains local changes. For the next update, use these
upstream revisions as the bases for three-way merges of the respective
directories. Update the local Aletheia tree ID in
[eidos/cmake/aletheia_pin.cmake](eidos/cmake/aletheia_pin.cmake) after merging.

## Licenses and credits

The [MIT license](LICENSE) covers the original Kanto code and its documentation.
You can fork, modify and distribute the code, including commercially. Keep the
copyright and license notices in copies or substantial portions of the code.

The license does not cover game data, artwork, audio or other third-party
material. Each component with its own license keeps its terms.

[Eidos 0.3.2](eidos/LICENSE), including our modified engine and launcher,
is distributed under GPL version 3 with [additional permissions](eidos/LEGAL.md).
The [mod API](eidos/sdk/api/LICENSE) remains MIT. Mods using only that API
can keep their own licenses. The original Kanto campaign code remains MIT.
[Kenon](kenon/LICENSE) and [Metaxy](metaxy/LICENSE) retain their MIT licenses.
[Aletheia’s MIT license](aletheia/LICENSE)
covers original contributions as described in its [legal notice](aletheia/LEGAL.md).
That notice excludes the reverse-engineered game source.

See [sprite credits](CREDITS.md) and the [source inventory](assets/sprites/sources.md)
for third-party artwork and known usage terms.
