# 5g-modding

This repository contains [Eidos](eidos/README.md), [Aletheia](aletheia/README.md),
[Metaxy](metaxy/README.md) and the [Kanto mod](mods/kanto/). Each Git worktree has its own sources and
launcher. Create a branch with `git worktree add -b my-feature ../my-feature main`.
No submodule initialization is needed.

## Repository guide

| Area | Start here |
| --- | --- |
| Kanto | [Quests and entry points](mods/README.md) · [Lua tests](mods/kanto/tests/) |
| Story | [Progression](scenario/walkthrough.md) · [Dialogues](scenario/maps/) · [Sprites](scenario/sprites/) · [SDK audits](scenario/lua-audit/) |
| Wiki | [k5-wiki.pages.dev](https://k5-wiki.pages.dev/) · [Local setup and Cloudflare Pages deployment](wiki/README.md) |
| Maps | [Guide](maps/README.md) · [Plans](maps/plans/) · [Design notes](maps/docs/) · [Tests](maps/tests/) |
| Editors | [Kenon](kenon/) · [Pokemaps](pokemaps/) |
| Engine | [Eidos](eidos/) · [Lua SDK](eidos/sdk/lua/) · [Aletheia](aletheia/) |

## Deployment

Run `./deploy` from macOS or Linux. Choose the [game update channel](updates/README.md),
the [K5 relay](metaxy/DEPLOIEMENT.md) or an offline release build.
The two services use separate Compose projects.

## K5 relay

Run `./deploy relay` to deploy Metaxy over SSH. See the [deployment guide](metaxy/DEPLOIEMENT.md)
for requirements and TLS options.

### Local K5 relay

Run `./game-assets prepare` in a new worktree. With Rust and Cargo installed,
start the [relay](metaxy/README.md) from the repository root with:

```sh
(cd metaxy && cargo run --locked -- --bind 127.0.0.1 --port 4141 --world-store worlds)
```

In Eidos network settings, set the relay address to `127.0.0.1` and the port
to `4141`. This setup accepts local connections only. The fork uses
`k5-net/1` with or without Kanto. Run `(cd metaxy && cargo test --locked)`
to test the relay.

## Run locally

Run `./play` from the repository root on macOS. It loads Kanto, its shared libraries and the [optional mods](mods/README.md) with a local profile in `profiles/play`.
New games fly over Pallet Town and start in the player's bedroom. Continue keeps the saved position.
Set `SAVE` to run a disposable copy of a specific save. Use `GAME` and `DATA`
to override the local executable and extracted data paths.

Kanto also needs a Japanese HeartGold dump (IPKJ). The macOS launcher
asks for it on first use. Run `./game-assets prepare --rom /path/to/HeartGold.nds`
to prepare a headless checkout. Run `./game-assets catalog` for the
[offline catalogs and search](scenario/heartgold/README.md). Run prepare
before direct Cargo builds or tests in a fresh checkout.

The first launch builds Eidos with Lua support in `eidos/build-play/run`.
Install CMake, a C/C++ toolchain, pkg-config and SDL3 first. The launcher
fetches the WebAssembly toolchain if needed. Subsequent launches use CMake
to rebuild only outdated targets. Editing a mod alone needs no compilation.
Build output goes to `eidos/build-play/run/build.log`. Setting `GAME` skips
the build entirely.

Run build and SDK commands from `eidos/`. See the [Lua guide](eidos/engine/lua_ui/README.md).
Keep ROMs, extracted data, saves, local tools and build directories out of Git.

## Nintendo controllers

Pair first-generation Switch controllers in the system Bluetooth settings.
For USB, use a data cable or a grip that carries data. Original GameCube
pads need a Wii U / Switch USB adapter in console mode. They have no
Bluetooth radio.

For **Switch 2 Bluetooth**, press **F8** (Fn+F8 on some keyboards) on
desktop or tap with **three fingers** on mobile. Allow Bluetooth access,
then hold SYNC until the LEDs cycle. The scan lasts 45 seconds. Repeat to
reconnect. Use both Joy-Con 2 upright, a Pro 2, or a wireless GameCube
controller for Switch 2. Quit other bridges before scanning.

| Host | Switch 2 Bluetooth | Switch 2 USB and GameCube adapter |
| --- | --- | --- |
| macOS | CoreBluetooth | Switch 2 uses IOKit and IOHID directly. For the original GameCube USB adapter, install `brew install libusb` before building. |
| Windows x64 | WinRT | WinUSB access to the controller interfaces is required. Eidos does not change system drivers. |
| Linux | BlueZ over D-Bus | SDL with libusb. The user needs USB device access. |
| Android | Bluetooth LE. Android 8–11 requires location permission to scan. | USB Host, with the system permission prompt. |
| iOS | CoreBluetooth | Only controllers exposed by iOS. No direct USB driver. |
| Nintendo Switch | System controllers only | libnx supports the original GameCube adapter. |
| PS4 and Vita | System controllers only | System controllers only. |

The custom drivers handle input only. On macOS, Switch 2 Pro USB input and
reconnection have been tested with a physical controller. Other models
and transports still need hardware tests. Windows and
Linux builds need Cargo and Rust 1.91+ with the target matching the host.
Linux builds also need `libdbus-1-dev` and `libusb-1.0-0-dev`. The desktop
host CMake targets `test_switch2_input` and `test_nintendo_bridge` exercise
simulated reports and adapter hot-plug without a radio or physical controller.

Protocol references are [WaveBird](https://github.com/murphyjt/wavebird)
and [SDL](https://github.com/libsdl-org/SDL/blob/release-3.4.18/src/joystick/hidapi/SDL_hidapi_switch2.c).
The desktop transports use [btleplug](https://github.com/deviceplug/btleplug)
and [nusb](https://github.com/kevinmehall/nusb).

## Source history

The current upstream baselines are
[Project-Holon/eidos at 9a6364ebb](https://github.com/Project-Holon/eidos/commit/9a6364ebb90fc5f6f0681d077da28e2807ad47b2)
and its pinned dependency
[Project-Holon/aletheia at c020493bea](https://github.com/Project-Holon/aletheia/commit/c020493bea2ef3659bd181583a186bfb600e4a7d).
Each directory also contains local changes. For the next update, use these
upstream revisions as the bases for three-way merges of the respective
directories. Update the local Aletheia tree ID in
[eidos/cmake/aletheia_pin.cmake](eidos/cmake/aletheia_pin.cmake) after merging.

Both projects retain their own licenses in [eidos/LICENSE](eidos/LICENSE)
and [aletheia/LICENSE](aletheia/LICENSE).

## Kenon map editor

Run `./kenon.command` on macOS with Rust, Node.js and npm installed. The launcher
builds the desktop app and opens it. Open a zone in the world map to see the
3D view. Drag with the right mouse button to look around, middle-drag to pan and
scroll to zoom. Move with WASD or the arrow keys. Q raises the camera
and E lowers it. Press F to fit the map. Use Game for events and prop placement.

Run `./kenon-map dev` to open the editable Kenon project
in 3D. Save a plan in `maps/plans/` to update the shared project in `mods/kanto/`. Use
`./kenon-map watch` if Kenon is already open. See the [map CLI guide](maps/README.md)
for the asset catalogue, terrain, validation and export.

For live development, run `./kenon.command --dev` and use the **kenon · dev**
window. Vite updates the interface on port 1420. Tauri rebuilds and restarts
the app after Rust edits.

The local [Kenon fork](kenon/README.md) is based on
[Project-Holon/kenon at 85d2052](https://github.com/Project-Holon/kenon/tree/85d205280a18dbe7b26054ded7f9ecba7ff494b5)
and retains its [MIT license](kenon/LICENSE). The 3D view uses Kenon's scene
and the existing project. It does not change the terrain geometry.

## Automate mod development

Use `./play` for a visible development session, `./play --no-dev` to disable
agent access, or `./eidosctl start` for a hidden session on a disposable copy
of the demo save. Set `SAVE` to choose another save for that session. List games across
worktrees with `./eidosctl sessions`. See the [CLI guide](eidos/docs/dev-cli.md)
and the [extend-eidosctl skill](.agents/skills/extend-eidosctl/SKILL.md).
