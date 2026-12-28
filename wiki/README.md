# Kanto Wiki

Run `npm ci` in this directory, then `npm run dev` or `npm run build`.
Both commands regenerate the English location and Pokédex entries.
Run `npm run generate` after editing game data while the dev server is running.
Use `npm run preview` after a build to test search.

The generator reads `../maps/plans/*.json` and the Safari grass tables in
`../mods/kanto/safari.lua`. Run it from a checkout containing those files.
Species names in `scripts/species.txt` follow National
Pokédex order starting at 1. Additional wild species use National IDs in
`scripts/johto.json`. Slot weights follow the Eidos Lua SDK.

Only locations with random encounters are listed. Percentages describe the
species distribution within each method. Scripted battles and gifts are
excluded. The generated index and Markdown files under
`src/content/docs/locations/` and `src/content/docs/pokedex/` are overwritten on each run.

## Pokémon sprites

Run `./game-assets prepare` from the repository root before the first build.
Alternatively, set `DATA` to an extracted Black data directory containing
`a/0/0/4`. Generation uses Python 3 and Pillow. If Pillow is missing, the
script uses the shared Python environment managed by the asset tools.

`npm run generate` renders the normal front idle animation and a transparent
PNG of its first frame for each Pokédex ID. The wiki uses the PNG for search
and reduced motion. The generated images in `public/sprites/` are local build
outputs. Do not commit them. Delete `.sprites.sha256` to force a full render.

## Field Guide layout

Starlight owns routing and renders the English Markdown guides. Edit
`src/content/docs/navdex.md`, `src/content/docs/legendary-pokemon.md` and `src/content/docs/quality-of-life/index.md` directly.
The generator writes page metadata and a build-only `src/content/locations.json`.
Astro renders both directions of the encounter links from that file. Search uses
the generated location links and the same species list as the Pokédex.

The DS webfont, icon paths and Plasma styles come from the approved
Field Guide mockup. No demo encounter or guide data is bundled.

## Cloudflare Pages

The production site is https://k5-wiki.pages.dev/. Run `npm ci` in
`wiki/` and sign in with `npx wrangler login --scopes account:read user:read pages:write`.
Run `npm run deploy` to rebuild and publish the current checkout to production.
Only `dist/` is uploaded. Local changes are included, even on a feature branch.
Git pushes do not trigger a deployment.
