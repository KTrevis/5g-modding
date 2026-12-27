# Kanto Wiki

Run `npm ci` in this directory, then `npm run dev` or `npm run build`.
Both commands regenerate the English location and Pokédex entries.
Run `npm run generate` after editing game data while the dev server is running.
Use `npm run preview` after a build to test search.

The generator reads `../maps/plans/*.json` and the Safari grass tables in
`../mods/kanto/safari.lua`. Run it from a checkout containing those files.
No ROM is required. Species names in `scripts/species.txt` follow National
Pokédex order starting at 1. Slot weights follow the Eidos Lua SDK.

Only locations with random encounters are listed. Percentages describe the
species distribution within each method. Scripted battles and gifts are
excluded. The generated index and Markdown files under
`src/content/docs/locations/` and `src/content/docs/pokedex/` are overwritten on each run.

## Pokémon sprites

The [Black and White front sprites](https://github.com/PokeAPI/sprites/tree/d7b009d97244ac1454f6ef44ed808ad5b9f8edab/sprites/pokemon/versions/generation-v/black-white)
come from PokeAPI/sprites. The wiki serves the 151 Kanto PNGs locally from
`public/sprites/`, keyed by National Pokédex number. Pokémon artwork belongs
to its respective rights holders.

Optional GIFs use the same number as the PNG in `public/sprites/`.
Regenerate after adding files. The PNG remains the fallback for visitors
who prefer reduced motion.

## Field Guide layout

Starlight owns routing and renders the English Markdown guides. Edit
`src/content/docs/navdex.md` and `src/content/docs/quality-of-life/index.md` directly.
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
