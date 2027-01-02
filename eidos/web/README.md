# Local Eidos browser experiment

Run these commands from the repository root with the usual Eidos build
dependencies and an existing local Black extraction. Use a separate build
directory for native targets. The browser build caches its Lua configuration.

```sh
./eidos/web/build.sh
python3 eidos/web/serve.py
```

Open http://127.0.0.1:8765/ in Chromium. Stop the server with Ctrl+C.
Use http://127.0.0.1:8765/?base to omit the mod list. The build script
runs `./scripts/assets/game-assets prepare` and uses the resolved extraction directory.
It fetches build dependencies, including the pinned Lua sources.

Keep this experiment on loopback. The server exposes the locally built
module, an in-memory file index, and read-only files from the local extraction
and Kanto dependencies, plus the optional Cinematics camera track. Local programs can read these endpoints. Never publish
the module, file index or assets. The game has no access to native saves.

## Wiki cartridge import

Use the [local Play build](../../wiki/README.md#local-play-tab) to exercise
the first-run installer. The developer harness on port 8765 deliberately
keeps its existing mounted extraction. The wiki on port 8766 excludes that
mount and the generated mod files from its file index.

The build uses the reference Japanese HeartGold cache to compile the native
conversion patches. It also needs the WASI SDK and the Rust target
`wasm32-unknown-unknown`. Import runs in a dedicated worker. The Black/White
extractor reads the selected file in blocks using C cookie streams. The
other two slots validate the cartridge header, NitroFS ranges and required
resources, then run the same Wasm generators as the launcher. Only the data
needed for Kanto is retained. The build stops if a published file holds
a PNG or a Nitro resource beyond the limits in
[rom_leaks.py](../../updates/rom_leaks.py). Never raise these limits. Build
the resource in the browser with a [generator](../../updates/README.md#generating-resources-on-the-client). The installer stores its recipe version and
commits a replacement with all dependent outputs in one transaction.

To test in an isolated browser profile, use the wiki test URL. Select a wrong
game, check that the slot remains empty, import one game and reload. Complete
the other slots and reopen Play. Verify that Start game is available without
another file selection. Attempt to replace a working cartridge with a damaged
file and check that the previous library still launches. Confirm that network
requests are local GETs and that the player reaches map 428 at (48, 268).

## Keyboard

In Options > Controls, select A and press Escape to cancel. Select A again
and press K. Leave Options, reload the same test profile and confirm with K.
Hold an arrow key, press Ctrl, then release the arrow before Ctrl. Movement
must stop. At the title menu, Right Shift and Backspace both open Style.

## Mouse and touch

Click or tap the menu and its entries. On the map, drag with the mouse
or slide a finger on the left half to walk. Pull farther to run. A short
tap interacts. Hold the right half for B. To use the native on-screen
buttons, open Menu and tap Show controller on the bottom bar. The profile
remembers this choice. A press on the map takes over from the walking script.

For a pointer smoke test in Pallet Town, drag along the horizontal path
and check that the reported cell changes and stops after release. Open
Menu, select Options, go back, toggle Show controller and use B to close
the menu. Move with the on-screen stick. Repeat at a reduced canvas width.
On the Play page, expand the game in both orientations. Tap SELECT and START.
Both must reach the canvas. The exit button and save status stay below it.

## Sound and saves

Press a game key or click the canvas to unlock Web Audio. SDL pushes
stereo PCM at 32768 Hz. Use Options > Sound > Master volume in the game.
Set it to zero to mute. Exit Options to store settings in IndexedDB.
A busy worker or background tab can interrupt playback.

Use Save in the field menu and wait for the browser save timestamp.
IndexedDB stores the save directory, including mod sidecars, for this
origin and browser profile. Use the same host and port to resume. Clearing
site data or ending a private session can remove saves. No cloud backup.
Use one tab per profile. A stale tab reports a conflict on its next write.
The base game and Kanto use separate profiles. Append `&test` to a scripted
URL to isolate test runs. Use `&test=intro` for a separate opening check.
With a save, both shortcuts try Continue and
leave movement to the player. Use the normal title menu for manual selection.

To test a conflict, load the same disposable profile in two tabs. Move and
save in the second tab. Once the browser confirms the save, try to save in
the first tab. Expect a failure in the game and a persistent warning on the
page, including in expanded view. Reload to recover the second tab's save.

### Interrupted save regression

Use a dedicated named test profile. Check the starting cell after Continue.
Move to another cell and save. Stop the worker on the "Saving…" message.
After reload, expect the old cell and no quest mismatch warning. Repeat,
stopping the worker immediately after the first IndexedDB profile revision
change. Expect the new cell, updated game and mod files in the same revision
and no quest mismatch warning. The in-game progress bar can outlast the
write. Use the database revision to identify the commit boundary.

The web linker wraps the native save start and completion callbacks in
`save.c`. While the engine is writing flash, individual WASI file changes
stay in memory. Publish them together only after the mod handoff succeeds.
A stale tab or failed save must leave the last committed profile untouched.

## Walk to Pallet Town

Open http://127.0.0.1:8765/?pallet in Chromium. Keep the tab active. The
test with an empty profile starts a new game, names the player Red and walks through the house.
Wait until the status changes from `Auto` to `field 428 (48, 268)`. Use the
arrow keys to move. The engine log shows each waypoint. To play from the
title yourself, open the URL without the query.

This route sends directional keys and reads `dev_walk_position`. It never
writes coordinates. It stops on the first unexpected delay
and logs the expected and observed cell. The normal game URL runs no script.

## Mods and profile defaults

Both local servers use the native release order in `updates/mods.txt` and
the same dependency checks. Restart the server after changing the list.
The engine reads each mod's `profile-defaults.ini` for unset preferences.
Quality of Life selects Plasma, toggle running and battle model mode 2.
Settings saved in the browser profile take precedence. To check this with
an isolated profile, open `http://127.0.0.1:8765/?test=defaults&pallet`
with a new test name. Check Plasma in the field menu, select Kosmos in
settings, apply and reload with the same test name. Expect Kosmos to persist.

## Opening camera

The campaign supplies the anchors in `new-game-flyover.txt`. Cinematics supplies
the four shots in `new-game-camera.txt`. Check the engine log after the name
entry for `new game flyover in zone 428`. Seeing Pallet Town alone does not
verify the camera track. Without the track, the engine can play the original
camera sequence over the modded scenery. The movie before the title is
separate. Run `python3 eidos/tests/test_new_game_camera.py` for the reader
and camera math tests.

## Browser check

1. Check the engine log for the active Kanto mod and Lua file count. The
   first frames can be black. Wait for the intro, then press X to skip it.
2. At the title, press X. In the menu press Down to highlight Multiplayer.
   Press Up to return to New Game and X to confirm.
3. In New Game check that Oak and the dialogue are visible. Press X through
   the questions. Type a player name on the keyboard and press Enter.
   Confirm with X. The Pallet Town flyover leads to the bedroom.
4. To run these steps automatically, use http://127.0.0.1:8765/?walkthrough
   and leave the keyboard alone until the bedroom appears. Eidos uses the
   opening steps from `eidos/tests/kanto_badge.txt` with the test name Red.
   Use an empty profile for the opening sequence.
5. The status line reports the scene and the last readable player cell.
   From the bedroom, walk right to (11, 7), up to (11, 3), then left onto
   the stairs. In the house, walk down to (11, 8), left to (5, 8), then
   down through the door. In Pallet Town, walk down from (44, 261) to
   (44, 263), right to (48, 263), then down to (48, 268). Press S to open
   the field menu and Z to cancel. No battle is needed.

## How it works

The build keeps the signature fixes and Binaryen function pointer adaptation.
A dedicated worker runs the resulting module directly. Lua 5.4 runs inside
the module using WASI exception support for protected calls. JSPI suspends
the Wasm call stack while the worker switches Eidos linear stack pointers.
The worker uses synchronous loopback reads on cache misses. The main thread
forwards both held keys and individual key events, and draws frames on a canvas.

## WebGL 2 and HD-2D

The default path runs the native OpenGL presenter, including the 2D and 3D
renderers, field lighting, post-processing and UI, in the same Wasm module.
`gl.js` maps its GL imports to a worker-owned 768 × 576 WebGL 2 canvas.
It adapts the GLSL version and precision declarations as the native ES host
does. All shader bodies and passes come from `engine/platform/plat_gl*.c`.
The web preset renders lighting at output resolution without supersampling.
The worker transfers each finished frame as an ImageBitmap.

Use Options > Display > Lighting to switch between Original and HD-2D.
The status shows HD-2D on frames that use the native final lighting program.
For a smoke test, open `/?test&pallet`, wait for field 428, move with the
arrow keys, and toggle Lighting both ways. Compare the shadows and bloom
at the same cell. Reload to check the saved preference. Append `&glcheck`
to check GL errors after each call. This slows down rendering considerably.

For a transition check, enter the player's house from Pallet Town and
return outside with HD-2D enabled. Expect an `HDR readback 256x192` log
and no GL errors or switch to software after GPU startup. WebGL reads the
floating-point color attachment as floats, then packs the clamped channels
into RGBA8 for the DS compositor. The initial software frame before the
first 3D snapshot is normal.

Without WebGL 2, EXT_color_buffer_float or OES_draw_buffers_indexed, the
worker falls back to the 512 × 384 software path. Append `&software` to
test it. The fallback blends the two Eidos canvases over the world and
approximates menu blur and tint without HD-2D. If WebGL loses its context,
the worker skips the lost frame and continues the same game in software.
Save before reloading to re-enable WebGL.

The multiplayer client opens a WebSocket to the K5 relay. Test with an
isolated local relay and disposable profiles. Copy and Paste ask the focused
page for clipboard access. If the browser denies access, enter the code by hand.

Unsupported optional SDL calls return zero and log their first use. Other
unsupported imports stop the worker when called. The counter measures worker
presentations, including repeated frames. It does not measure displayed frames
or game simulation speed.

Before a wiki or PWA trial, replace the server file mount with private local
imports and a browser filesystem. Verify JSPI, Wasm exceptions, peak memory
and background recovery on the target iPhones. Measure file stalls and
sustained frame times in the field. Test interrupted writes and provide export and restore before using real saves.
