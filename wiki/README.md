# Kanto Wiki

Run `npm ci` in this directory, then `npm run dev` or `npm run build`.
Both commands regenerate the English location and Pokédex entries.
Run `npm run generate` after editing game data while the dev server is running.
Use `npm run preview` after a build to test search.

The generator reads `../maps/plans/*.json` and the Safari grass tables in
`../mods/kanto/zones/fuchsia/safari.lua`. Run it from a checkout containing those files.
Species names in `scripts/species.txt` follow National
Pokédex order starting at 1. Additional wild species use National IDs in
`scripts/johto.json`. Slot weights follow the Eidos Lua SDK.

Only locations with random encounters are listed. Percentages describe the
species distribution within each method. Scripted battles and gifts are
excluded. The generated index and Markdown files under
`src/content/docs/locations/` and `src/content/docs/pokedex/` are overwritten on each run.

## Pokémon sprites

Run `./scripts/assets/game-assets prepare` from the repository root before the first build.
Alternatively, set `DATA` to an extracted Black data directory containing
`a/0/0/4`. Generation uses Python 3 and Pillow. If Pillow is missing, the
script uses the shared Python environment managed by the asset tools.

`npm run generate` renders the normal front idle animation and a transparent
PNG of its first frame for each Pokédex ID. The wiki uses the PNG for search
and reduced motion. The generated images in `public/sprites/` are local build
outputs. Do not commit them. Delete `.sprites.sha256` to force a full render.

## Guide layout

Starlight owns routing and renders the English Markdown guides. Edit
`src/content/docs/navdex.md` and `src/content/docs/quality-of-life/index.md` directly.
The generator writes page metadata and a build-only `src/content/locations.json`.
Astro renders both directions of the encounter links from that file. Search uses
the generated location links and the same species list as the Pokédex.

The DS webfont, icon paths and Plasma styles come from the approved
Guide mockup. No demo encounter or guide data is bundled.

## Lua modding documentation

The Modding tab opens `/modding/`. Edit the first mod tutorial in
`../eidos/docs/lua-wiki/index.md`. The reference covers the built-in Lua
API. It excludes optional mod libraries and internal engine documentation.

Run `node scripts/modding.mjs` from this directory to regenerate just this
section. The generator reads the reference from the checked-in LuaLS definitions in `eidos/sdk/lua/types/`.
Each function, event, type and constant group gets a page under its category.
The category index keeps the old heading anchors for existing bookmarks.
Update the LuaLS definitions when changing the SDK. The generated Markdown and
search index are local build outputs. The Modding search covers headings,
functions, events, types, methods and constants.

Both development and production builds compile each fenced Lua example with
Lua 5.4 via Wasmoon. This checks syntax without running the examples. Use
the Eidos mod checker for SDK initialization and dependency validation.

## Downloads

The local Play tab at `/download/` links to the six native installers on
the latest stable GitHub release. Set `K5_DOWNLOAD_URL` to preview another host.
Linux uses the case-sensitive filenames `linux.AppImage` (x86_64) and `linux-aarch64.AppImage` (ARM64).
Keep installers outside `wiki/public/`. Every `npm run build` checks `dist/` for
local game files, links and symlinks. Run `npm run test:public` to test the guard.

## Player activity

Open `/dashboard/` directly. This static page uses the wiki styles and
reads the public statistics endpoints on `https://k5-dashboard.nikev.fr`.
The lobby list refreshes every three seconds from `/stats/lobbies`. Select a
row to see players grouped by regional marker. The build reads the Kanto
map and follows exits from unmarked rooms to the nearest mapped zone.
The relay allows the production wiki origin via CORS. Local and preview
origins need mock responses. The page has no authentication. Keep it out
of navigation, the sitemap and Pagefind. Its exact routes bypass the
launch worker, so it must never include links to draft pages.

## Browser beta

Run `npm run build:beta` to build the standalone wiki in `dist-beta/`.
The build requires the [web toolchain](../eidos/web/README.md) and local
cartridge data. It packages the native mod file list and conversion recipes.
Players import their own cartridges in the browser.

The beta includes the Play and Download drafts. The Pages worker checks
the launch time and shows the GitHub icon in the header when the source
repository is public. Run `npm run test:public` to check the time boundary,
the repository link and the guide-only build safeguards.

## Local browser game

Run `./eidos/web/build.sh` from the repository root, then `npm ci` and
`npm run play` in this directory. Open http://127.0.0.1:8766/play/ and
choose three local .nds files on first use. Select Black or White, Japanese
HeartGold or SoulSilver, and Black 2 or White 2. Both Unova games support
English, French, German, Italian and Spanish. Select Start game after import.
Use Game files to replace a cartridge. The game and browser saves are separate.
Clearing site data deletes both. A different installer recipe requires reimport. Guide, Modding and Play open in new tabs to keep the game alive.
Use the expand button for a larger view and Escape to leave it.

Keep `draft: true` in both `src/content/docs/download.mdx` and
`src/content/docs/play.mdx`. The Play tab follows the downloads draft.
The browser button follows the game draft.
`npm run build:play` uses development mode to include drafts and writes
`../build-web/wiki-local/`. The loopback server supplies the player,
worker, Wasm module, mod files and conversion recipes. Play never mounts
the host extraction. The browser runs the native Black/White installer and
the update generators in a worker. It keeps extracted files and generated
outputs in IndexedDB. A failed replacement leaves the previous import intact. Never expose this server or
publish this build. The guide-only build excludes both routes and their links.
Browser saves are scoped to this origin, separate from the test harness on
port 8765. For a disposable walking test, open
http://127.0.0.1:8766/play/?test=wiki&pallet and start the game. Check that
the player reaches Pallet Town and responds to keyboard or touch input.
