---
name: kenon-maps
description: Recreate or fix indoor and outdoor maps with kenon-map, connect zones in Kenon and Eidos, or provide screenshots and before-and-after comparisons, including requests that require no edits. Use pokemaps-cli to explore the offline atlas, inventory interiors and extend an existing region from supplied plans.
---

# Recreate and connect Kenon maps

**Preserve the approved layout.** When connecting two maps, adjust the new map first. Keep distances, obstacles and passages on the reference map. A long path does not justify moving a fence or inventing a clearing.

Work from the repository root. The [plans](../../../maps/plans) feed a single [Kenon project](../../../mods/kanto). Read the [plan format](../../../maps/README.md) and inspect local changes first. Kenon edits do not automatically update the plans.

## Match the indoor and outdoor references

1. Inventory floors, buildings, furniture, trees, fences, low walls and other obstacles on each map and floor. Record positions, dimensions, orientation, joins and openings before drawing.
2. Preserve each element's type. A row of rocks cannot replace a continuous wall even if collisions match.
3. Look for an appropriate asset in the catalog. If none exists, extend the [mesh generator](../../../kenon/core/src/bin/kenon-map/mesh.rs) or plan format as needed. Test the new behavior. Keep the reference layout despite catalog or compiler limitations.
4. Check every inventory entry against the compiled render. Repeat the correction cycle in section 5 until all fixable differences are resolved. Report persistent technical blockers and leave the zone marked in progress.

Get explicit user approval for intentional deviations unless a documented convention already covers them, such as integrating shops into Pokémon Centers.

## Mountains, cliffs and plateaus

- Trace the base and crest of every wall. Count levels, measure shelf widths and record offsets and junctions. Distinguish low spurs from multi-level formations. On Route 3 a rocky shelf separates two cliffs north of the sandy path.
- Model each level at its own height. Use `cliff` for the first level and `upper_cliff` for the second. Set the upper level back horizontally to keep the shelf visible. Textures, rounded corners and minor height variations on a single plateau cannot reproduce successive cliffs. Extend the plan and mesh and add a test if necessary.
- Check the silhouette and number of walls from the path in the game. Check block boundaries, player visibility at cliff bases and passages between spurs. Use the overhead view for footprints. Verify heights from the ground.

## Explore or resume a region

- Compare [published zones](../../../maps/zones.json) with plans and local changes. Record reserved IDs, connections and the current playable boundary. Use `kenon-map` for plans and compilation. The [atlas CLI](../../../pokemaps/README.md) is read-only.
- Run `./scripts/maps/pokemaps-cli regions`, then `./scripts/maps/pokemaps-cli info REGION`. Check the edition. For an overview, run `./scripts/maps/pokemaps-cli screenshot REGION --overview`. Read the JSON and open the PNG specified by `image`. On each axis multiply the preview coordinate by the native dimension divided by the preview dimension.
- Run `./scripts/maps/pokemaps-cli screenshot REGION --bounds X0,Y0,X1,Y1 --grid STEP --with-interiors`. Right and bottom bounds are exclusive. Inspect `grid` and `interiors[].levels[]` as needed. Use `./scripts/maps/pokemaps-cli screenshot REGION --interior PLACE --floor FLOOR` for a specific floor. Markers may group buildings. Verify doors on the map before inferring connections. An empty list does not rule out buildings.
- For an original zone, record each location's purpose and movement constraints. For a supplied plan, work from its source image. Atlas `tile_px` describes file tiles. Determine spacing and origin on both axes before converting pixels to X/Z game tiles.
- For regional work, track inspected rectangles, project zones, shared landmarks, untested connections and remaining areas under `build-atlas/`. Choose an adjacent zone and include an overlapping strip for comparison. Record which zones you inspected, compiled and walked after each build. Interior previews do not create playable rooms or warps.

## Pokémon Centers and shops

- Follow Gen V conventions in every town. Combine healing and shopping in the Pokémon Center. Replace any standalone shop at its original location with an accessible house with its own door and interior. Account for this convention during comparisons.
- Use the [Viridian Center](../../../maps/plans/viridian-center.json) as a template with `pokemon_center: true`, shared block 489 and a three-tile exit at [6, 19]. Assign a separate zone for the town and adjust the return destination. Check both counters and confirm the exit returns to the correct building. Preserve the original zone.

## 1. Recover the screenshot grid

- Identify exits, cropped elements, playable limits and padding needed to fill a block.
- Estimate grid spacing over several repetitions. A tree covers 2 × 2 tiles. Four trunk intervals spanning 200 pixels imply about 25 pixels per tile.
- Count from a fixed landmark such as the center of the south exit. The first tile is (0, 0). X increases rightward and Z increases downward. In perspective, use object bases and cross-check at different depths.
- Record exits, turns, fence openings, ledge ends, facades, banks and the gaps between them. Flag inferred areas hidden in the reference.

## 2. Build the plan

- Run `./scripts/maps/kenon-map new maps/plans/village.json` with the desired name for a new zone. Keep existing `zone` and `chunks` IDs.
- Build `rows` in 32 × 32 blocks. List free IDs in `chunks` from left to right, then north to south. Each `north_approach` row must span the northern map. Keep the screenshot scale and put padding outside the playable area.
- Trace passages at their original widths with `grass`, `path` and `water`. Retain automatic borders at turns and block boundaries.
- Open `build-kenon-assets/`. If missing, run `./scripts/maps/kenon-map assets build-kenon-assets`. For a different ROM, generate a fresh directory using the same `DATA` as compilation. Keep exports out of Git.
- Inspect sheets such as `textures/ground-1.png`, `textures/vegetation-1.png` and `models/large-1.png`. Each page holds up to 100 previews. Check other categories as needed. For thumbnail N, look up entry N in the adjacent `index.json` and view `N.png` at native size. Copy the entry's `id` into the plan. Thumbnail numbers are for lookup only.
- Match `packs` in `zones.json` to `sources[].pack` to search by location. Filter `index.html` by zone, category, name or pack. A zone exposes the entire pack, including unused assets.
- Match pattern, scale and transparency. Use `"km086_087"` for open ground or `{"terrain":"blocked","texture":"km086_087"}` to keep collision. A global ID selects one variant year-round. For seasonal textures use names from `./scripts/maps/kenon-map textures`. Check joins and grass showing through transparent areas.
- Put one `tree` in the upper left of each 2 × 2 square. Leave the other three tiles as `grass`.
- Use `fence`, `tall_grass` and `flowers`. Both `ledge` and `path_ledge` allow southward jumps without raising terrain. Reserve `blocked` for invisible obstacles.
- End a column of `west_ledge` or `east_ledge` directly above the first or last horizontal ledge tile. Check the quarter-circle join for gaps and test one-way jumping in the game.
- Copy the numeric model ID from `models/index.json` into `props[].model`, such as `41248` for the café. Read `size` as width, depth and height in tiles. Legacy IDs from `./scripts/maps/kenon-map catalog` remain valid for the base pack. Distinguish the center `at` from collision `bounds` in `[x, z, width, depth]` format. Check roof overhangs in 3D. Put `spawn` on an open tile connected to the exits.
- Align landmarks in the overhead render and screenshot. Measure differences in tiles. Correct the origin for a uniform shift or grid spacing for a growing offset. Inspect the [mesh](../../../kenon/core/src/bin/kenon-map/mesh.rs) if positions match but textures break.

## 3. Connect zones seamlessly

1. Choose the fixed map. Record walkable columns, passage width and tree trunks on both edges. Measure the path between landmarks such as a junction and the first tall grass.
2. Set `north` in the southern plan to the northern zone ID. If the south already has a connection, set `south` in the northern plan. For east–west travel set `west` in the eastern plan and align southern edges. One declaration covers both directions. The [compiler](../../../kenon/core/src/bin/kenon-map/main.rs) builds a shared mode 1 matrix for walking across zones without warps.
3. Align open columns in the last northern row and first southern row. The CLI aligns eastern edges and requires at least one shared column. Check the full intended width and subsequent tiles for walls and one-way jumps.
4. Move terrain, props, collisions and spawn together on the adjustable map. Apply the same offset to `at` and the first two `bounds` values. Check block limits.
5. To absorb unused space at the bottom of the northern map, add `north_approach` to the southern plan. Its N rows replace the last N northern rows at compile time and remain in the northern block in the game. The original margin must be fully blocked and contain only `tree`, `grass` or `blocked`, without explicit textures, props or trees straddling the cut. Otherwise preserve the playable area and adjust the southern layout.
6. Count connecting rows once. When moving rows from the start of `rows` to `north_approach`, subtract their count from remaining local Z coordinates and pad the bottom. Check both joins.

North–south chains support up to 30 blocks including gaps. Extend the compiler for unsupported connections. Preserve continuous travel without fades.

### Verified example

- [Pallet Town](../../../maps/plans/pallet-town.json), zone 428, declares `"north": 429`. Keep the [Route 1](../../../maps/plans/route-1.json) source plan intact.
- Eight `north_approach` rows occupy Route 1 rows 56–63. The first 56 rows stay intact. Trees flank the passage in columns 16 and 17.
- Moving the village two tiles east aligns the passage between the houses. The path is 10 tiles long instead of 18. These values apply to this connection only.

## 4. Verify and publish

- Run `./scripts/maps/kenon-map check maps/plans` on the complete directory. The CLI combines assets for zones in a shared matrix. Models and doors receive local IDs during compilation. Keep catalog IDs in plans. If a limit is exceeded, reduce distinct materials in the block or resources in the reported pack. Review unreachable tiles.
- Run `./scripts/maps/kenon-map build maps/plans build-verification` in a fresh output directory to compare before publishing. Inspect each zone's `map.png` and `camera.png`. A live session already publishes each save.
- Use `./scripts/maps/kenon-map sync` once, `./scripts/maps/kenon-map dev` to open live Kenon or `./scripts/maps/kenon-map watch` when Kenon is open. Reuse an existing watcher. Compare manual and compiled files before resolving conflicts. Preserve the manifest and edits.
- Inspect [zones.json](../../../maps/zones.json). Connected zones share a matrix and retain their IDs. Convert local coordinates with `origin_x` and `origin_z`. Older saves can retain previous positions.
- Run `./scripts/game/play`. Walk both ways without teleporting. Check access from spawn, collisions on both sides, ground and camera continuity and the active regional map marker.
- Compare the protected plan with its original and inspect compiled tiles outside the join. For CLI changes run `cargo test --locked --manifest-path kenon/Cargo.toml -p kenon-core --bin kenon-map` and `python3 -m unittest discover -s maps`. Report verified results and uncertainties.

## 5. Compare every exterior, interior and floor

**Apply these steps when delivering a town and for later screenshot requests**, including interior-only requests. Honor explicit requests for one version. For screenshots alone, use current renders and report differences without editing the map.

- Inventory requested locations using plans, doors and stairs. For a whole town include the exterior, all accessible buildings, floors and independently entered wings. For a narrower request stay within scope.
- Cross-check with `--with-interiors` and verify floors with `--interior PLACE --floor FLOOR` as needed. Label rooms sharing a plan or show separate crops. The atlas alone cannot establish the complete inventory.
- Before drawing, save the supplied reference or use `./scripts/maps/pokemaps-cli screenshot REGION --bounds X0,Y0,X1,Y1`. Record edition and bounds. Report missing originals.
- Before publishing, compare each compiled render with its reference. Check relative building positions, doors, paths, fences, banks, trees and exits. Identify additions and omissions. Walk detours and loops around obstacles.
- Correct the plan or generator. Preserve approved adaptations and documented conventions. Remove unsupported additions. Repeat `check`, `build` and visual inspection after each correction until all fixable differences are resolved. Document remaining differences, causes, movement effects and ambiguities.
- Rebuild after the final change. Keep the overhead `ZONE/map.png` and, for perspective references, an in-game screenshot from the corresponding viewpoint.
- Save distinct PNGs under `build-atlas/<zone>/`. Keep north up, use shared landmarks and comparable framing, preserve proportions and report scale differences.
- Show the original on the left and Kenon on the right, side by side. Link full-resolution PNGs and identify visible differences.
- Name each building and floor. Compare doors, stairs, partitions, furniture, exhibits and passages. Crop empty margins. Include in-game views for obscured elements and for every requested location when the user asks for in-game screenshots.
- If a reference is missing, show the Kenon view labeled “Reference unavailable” and identify the source checked. Never substitute another building. Include documented adaptations.
- Before sending, check every listed location for a visible pair or a Kenon view with the specific reason the reference is missing. Verify images and links. An exterior pair alone, Kenon gallery alone or ZIP alone is insufficient.
