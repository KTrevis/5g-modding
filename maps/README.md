# Kanto Kenon Project

Open [mods/kanto](../mods/kanto) in Kenon. In **Overworld map**, select **Kanto** and click a location. Use **Unova** to return to the original region. The map selector lets you switch between zones once the project contains more than one.

[FireRed Interior Inventory](docs/firered-interiors.md)

## Play Kanto

- Run `./scripts/game/play` from the repository root. The launcher builds Eidos when needed. Set `GAME` to use another compatible executable.
- The launcher keeps a separate profile in `profiles/play`. A new game flies over Pallet Town after the season screen and starts beside the bed in the player's room. **Continue** preserves the saved position.
- In single-screen mode, open **Map** on the top bar. Click a region or use L and R to switch. Use the up and down arrows to scroll. The Town Map in the Bag also supports region switching. Fly keeps its original destinations.
- Only completed areas are playable. Walk north from Pallet Town to the tall grass on Route 1. Oak leads you to the lab. Choose your first Pokémon from the case and battle Blue. Pick up Oak's Parcel at the shop counter inside the Viridian City Pokémon Center. Return to the lab, face Oak and press A to receive the Pokédex.

## Steps and texture scale

- Place a rectangle of `stairs` on an outdoor map or in a cave without plateaus. Each row has four stone steps and climbs half a tile northward. The plan sets the height of both the model and the walking surface. Use `relief.flights` to override the total rise by naming a cell in a flight. See [One Island](plans/sevii-island-1.json).
- Zones that connect share one solved ground, so a climb on Route 3 carries on to Route 4. Coordinates stay local to each plan. Water, trees, buildings, NPCs and cliffs follow the ground beside them. Ledges join two sides at the same level, as in the original games.
- Use `relief.slopes` where plain ground climbs, for a pass between two rocks or for the path that goes around a flight. Each slope names a rectangle `[x, z, width, depth]`, the uphill direction and the total rise. Walkable cells can climb half a tile or a full tile per row or column. The compiler rejects inconsistent loops and Surf landings more than one tile above the water.
- Ground that no walk joins to the rest starts at height 0. Name one of its level cells in `relief.levels` to raise it. An islet takes the height of its water.
- Every `exit` warp of a cave gets a beam of daylight on the floor. Leave its tile painted like the floor around it, without a mat.
- Scatter native decals over open ground with `details`, such as `{"texture": "ue_grass00", "density": 0.1}`. The density is the average share of open ground that starts the decal. Entries listed first take their place first. Use transparent textures of 16 or 32 texels. The compiler gathers them in patches, keeps the same layout at each build and leaves the walk unchanged. Add `"on"` with another cell of the plan, such as `"on": "km_cavesand"` or `"on": "cave_floor"`, to dress sand or a cave. Paint a tile yourself to keep decals off it. A block with too many textures takes a larger native template (43 or 50 instead of 3). If it still lacks room, it drops the last details listed. See [Pallet Town](plans/pallet-town.json).
- Set `"trees": "round"` to choose one tree for the whole zone, including its outer scenery. Do not scatter other types automatically. Reserve exceptions for isolated landmarks with a specific design purpose. Shrubs keep their existing appearance. Without this field, trees stay green. Bank 282 supports `green`, `round` and `fir`. Bank 283 adds `amber` and `blue`. Bank 284 also supports `floccesy`, the spring tree from Black 2. These palettes stay fixed through the seasons.
- Tall grass sways slowly on every map. The compiler adds its two leaf layers to a Kanto copy of the sea animation (`a/0/6/9/29`), which slides textures by fractions of a texel. Each patch of grass adds whole repeats of the picture to its texture coordinates, which set the moment of the breeze it follows. Set the reach and the rhythm in [wind.rs](../kenon/core/src/bin/kenon-map/wind.rs).
- Draw a `fence` as a single line. Use `blocked` behind it where the space is closed.
- Raise a wood or other scenery nobody walks on with `relief.banks`. Give its `bounds`, its `rise` in half tiles and the `fade` sides where it comes back down to the ground. A negative rise sinks it. See the wood behind the gate on [Route 8](plans/route-8.json).
- A line of `cliff` one tile thick between two levels becomes a terrace edge by itself, with the ground running to its rim. A band two or three tiles deep goes down in steps. Terrace edges block the walk both ways, so nobody can jump off. An edge runs on under the rock it meets and closes to a point where the ground beside it slopes, so end it against one or the other. Use `ledge` where a jump is wanted. Lines that only touch by a corner leave a gap, so join them through a full side. A thin `cliff` with the same level on both sides stays a rock wall, so give one side its own height or place boulders instead.
- Keep a landing until the ground really descends. Slope the grass at the foot of the climb, where it meets the path, never on the landing. Run `python3 maps/relief.py` to list flights that lead back down within eight steps. Add `--draw DIRECTORY` with Pillow for one height map per zone. Run `./scripts/maps/kenon-map heights maps/plans NEW_FILE.json` for the raw heights.
- Map wood and stone at 16 texels per tile along both axes. Repeat or crop a pattern at a joint. Run `./scripts/maps/kenon-map stretch mods/kanto/a/0/0/8` after publication. Add `--all` for the raw measurements. Each record identifies the block, material, local position and two principal texel densities.
- The regression test compares visible distortion area in tile units against [the existing limits](tests/uv-baseline.json) for each block and material. The limits include intentional atlas crops, murals, carpets and existing terrain irregularities. Inspect changes in Eidos before adjusting any limit. Unknown imported materials appear in the summary. A separate Rust test checks all bridge boards and stone steps without allowances.

## From Saffron City and Lavender Town to Fuchsia City

**Old saves** — Before the update, backup in a building if you are in Cerulean City, Lavender Town, on Route 4 East or on Routes 5, 8, 9, 10, 24 or 25. In matrix 281, these areas move from 64 tiles to the east. The local coordinates remain the same. For a test start, take the value `debug_warp` in [zones.json](zones.json).

Route 6 also moved 5 tiles west so that Vermilion's passage runs straight, as in FireRed. Save outside Route 6 before this update.

**Road against a fence** — A fence stands in the middle of its tile. Write `{"terrain": "fence", "verge": "hg_ve_ns", "outer": "hg_ve_sand"}` to give the half facing the road the road's ground, so the road ends at the foot of the fence without passing under it. `verge` is the road texture, or `michi01b` for a dirt path. Without `outer`, the other half is grass.

- From Saffron City, pass south via Route 6, Vermilion and [Route 11](docs/route-11.md). At Route 12, follow the pontoons south, then Route 13, 14 and 15 to Fuchsia City.
- From Lavender Town, cross the north post of Route 12 to reach the pontoons.
- From Saffron City, pass to the west via Route 7, [Celadon City](docs/celadon.md) and the south passage of the post of [Route 16](docs/route-16.md). Go down Route 17 and then cross the post of the [Route 18](docs/route-18.md).
- The exteriors share matrix 281. The posts of Routes 5 to 8 have one level. The posts of Routes 11, 12, 15, 16 and 18 have one floor.
- Undergrounds 5–6 (700–702) and 7–8 (704–706) avoid Saffron City. To get back from Route 5, bypasses the edges of Cerulean City.
- The Diglett's Cave (640 to 642) connects Routes 2 and 11. The Port of Vermilion provides access to the S.S. Anne (650 to 675) and the ferry to the Sevii Islands. The Fuchsia City Gate provides access to all four sectors, the four shelters and the secret house of the Safari Zone (680 to 688).
- The 18 Pokémon Centers share block 489 on the ground floor. Each has a communications room accessible by stairs. The countertops on the floor are decorative.

## Sea Routes and Cinnabar Island

- Exit from Fuchsia City to the south by [Route 19](plans/route-19.json) (740). With Surf, join [Route 20 East](plans/route-20-east.json) (741). The door in [10, 14] leads to the [Seafoam Islands](../mods/kanto/zones/seafoam/seafoam.lua) (742 to 746). Use Strength to stop currents. The second door leads to [Route 20 West](plans/route-20-west.json) (747) in [52, 14].
- Continues about [Cinnabar Island](plans/cinnabar-island.json) (726). The Centre (727), the shop (728) and the four rooms of the laboratory (729 to 732) border the south side. The house (772) is located to the north. Search for the Secret Key in [Manor](../mods/kanto/zones/cinnabar/mansion.lua) (735 to 738) to enter in [Gym](../mods/kanto/zones/cinnabar/blaine.lua) (739).
- [Route 21](plans/route-21.json) (725) connects north of Cinnabar Island to Pallet Town without transition. The map does not give the player the ability to surf.

## Sevii Islands

- From [port of Vermilion](plans/ss-anne-harbor.json), take the bridge eastward, then descend at the end of the second wharf. From Cinnabar Island, take the pontoon south of the centre. The destinations of [ferry](plans/sevii-ferry.json) do not consume any tickets.
- The [purser](../mods/kanto/systems/travel/ferry.lua) offers the destinations available with your passes and tickets. Cancel to disembark at the departure pier.
- Areas 810 to 818 include the exteriors and their local roads. Each one includes its ferry pier, and [Cinnabar Island](plans/cinnabar-island.json) has its own. Areas 804 and 819 to 827 are the former separate wharfs, kept without exits for old saves. Houses, Centers, floors, playroom and board occupy areas 829 to 869. A non-passable prop over surfable water, such as the docked ferry, closes the tiles below it. The archipelago appears in the southwest of the regional map, on a small scale.
- Areas 870 to 890 cover Mt. Ember, Icefall Cave, Berry Forest, Pattern Bush, Ember Spa and the tunnel of Island 3. The tunnel connects the two accesses of the atlas. Part of the relief of Mt. Ember is flattened. The waterfall is traversable on the water. The slides remain to be programmed.
- Fields 905 to 946 and 948 to 955 cover the Lost Cave, the Altering Cave, the Dotted Hole, Navel Rock and the Tanoby ruins. In the Lost Cave, walk on the clear slab in front of an opening. Several errors can bring back to the same starting point. Six tiles between the rocks are isolated in rooms 2, 3, 6, 7 and 9. No passage depends on these tiles.
- The Trainer Tower (956 to 966) features an elevator, eight challenge floors and a roof. All eleven rooms use `km_tower`, which repeats the two gray stripes of the central Poké Ball (`km258_032`). Only the eight courts add the emblem as a single 5×5 region. Each landing uses a `wall_floor` panel on the first floor tile against the back wall. It displays the building floor (2–9) using the existing lift digits. All eight courts share the [2F layout](plans/sevii-tower-upper-floor-1.json) with low railings, two monitors and one crossing at z=11. The [tower script](../mods/kanto/zones/sevii/sevii_tower.lua) places the official at (13, 11) until the last opponent falls. The east stairs at (15, 7) lead to the next floor. In [Rocket Warehouse](plans/sevii-rocket-warehouse.json) (967), walls take over the grips of the groups of crates to avoid overloading the load. The [Tanoby Key](../mods/kanto/zones/sevii/sevii_ruins.lua) uses seven movable rocks.

## Viridian City

[city](plans/viridian.json), Zone 434, extends Route 1 northward. The south driveway runs along the Pokémon Center. To the west, you can go around the grove north of the square pond. The north road joins Route 2. The west road joins Highway 22.

The southern connection occupies columns 14 to 17. The northern connection occupies columns 10 to 13.

### Route 2

The [Route 2](plans/route-2.json), area 440, occupies blocks 661 to 663. From Viridian City, follow the path around the sign. Pass between the edges then turn right to reach the east passage. Follow the road north to reach [house](plans/route-2-house.json), zone 441. The trail continues north to the Diglett's Cave. The gate to the west leads to the Viridian Forest. The gallery leads to Route 11. The north road joins Pewter City.

### Pewter City

[Pewter City](plans/pewter.json), zone 443, extends Route 2. The museum has two independent entrances on the ground floor (444). Approach the east laboratory from the right and use Cut at [48, 31] to reach the door at [46, 30]. The stairs of the fossil room lead to the first floor (445). The [gym](plans/pewter-gym.json) (446) uses HeartGold land 318. The central path climbs two steps to Brock. A Hiker faces the path at [5, 22]. An optional Hiker at [8, 14] watches the central path from the curb. The east loop avoids him, and the guide stands at [9, 26]. Defeat Brock to earn the Boulder Badge. The Pokémon Center (447) consists of the care and shop. The houses north, east and south occupy areas 448 to 450. The eastern exit joins Route 3 on lines 46 and 47.

The common matrix places Pewter City in [0, 0], Route 2 in [32, 64], Viridian City in [32 , 160], Route 1 in [32 - 192] and Pallet Town in [32 – 256]. An external backup prior to Route 2 can place the player 32 tiles too west and 160 tiles too north. For a backup made between the addition of Route 2 and that of Pewter city, the offset is 32 tiles westward and 64 northward. Before the update, backup in a house whose inner card remains unchanged.

### From Viridian City to Indigo Plateau

- [Route 22](../mods/kanto/zones/viridian/route22.lua) (748) starts at [0, 160] in matrix 255. The League gate at [6, 11] leads to the Boulder Badge checkpoint (749) before [Route 23](../mods/kanto/zones/league/route23.lua) (750).
- On Route 23, pass the other seven controls and cross the river with Surf. Enter [Victory Road](../mods/kanto/zones/league/victory.lua) (751 to 753) at [9, 30]. The upper exit returns to Route 23 at [22, 30].
- To the north, [Indigo Plateau](../mods/kanto/zones/league/league.lua) (754) and Route 23 share the matrix 577. Their origins are [0, 0] and [0, 32]. Cross the pass on foot. The door in [16, 11] leads to the hall (755). The staircase gives access to the communication room (762).
- The [Indigo hall](plans/indigo-plateau-hall.json) uses HeartGold land 241 with its three landings and texture bank 26. The stairs climb three levels per flight. The upstairs door to Lorelei uses HeartGold’s sliding panels (53311). The four isolated areas in zone 755 are behind the counters. The two downstairs counters serve the player from row 21.
- The north gate of the hall leads to [Elite Four](../mods/kanto/zones/league/elite_four.lua) (756 to 759).After Lorelei, Bruno, Agatha and Lance, face [Master](../mods/kanto/zones/league/champion.lua) (760). Follow Oak at [Hall of Fame](../mods/kanto/zones/league/hall_of_fame.lua) (761).
- **Backup of the old map without scenario** — Route 1 and Pallet Town are 32 tiles further west. Several identifiers between 725 and 765 now designate different places. Before updating, backup in a house whose card and identifier remain unchanged.

#### Route 28 and Mt. Silver

Route 28 and Mt. Silver use HeartGold's own ground models, with their relief and banks. Texture banks 10, 80, 96 and 102 become new packs. Black provides the plants, the water and the Pokémon Center building.

- The west door of the [Route 22 Gate](plans/route-22-gate.json) (749) leads to [Route 28](plans/route-28.json) (969) and its [house](plans/route-28-house.json) (980). A guard blocks the door until the player is Champion. Route 28 and the [foot of the mountain](plans/mt-silver.json) (968) share matrix 795 without a fade.
- The [Pokémon Center](plans/mt-silver-center.json) (978) and its [upper floor](plans/mt-silver-center-upper-floor.json) (979) follow the Gen V layout.
- The caves are [1F](plans/mt-silver-1f.json) (970), [2F](plans/mt-silver-2f.json) (975), [3F](plans/mt-silver-3f.json) (976), the [East Chamber](plans/mt-silver-belt-chamber.json) (973) and the [North Chamber](plans/mt-silver-waterfall-chamber.json) (974). The [lower](plans/mt-silver-lower-mountainside.json) (972) and [upper](plans/mt-silver-upper-mountainside.json) (971) mountainsides link them outdoors.
- 3F opens on the [summit](plans/mt-silver-summit.json) (977). Tile [30, 11] at the top of the stairs is Red's place in HeartGold. After the Hall of Fame, [Red](../docs/mt-silver.md) waits there until the player defeats him.
- [mt_silver.lua](../mods/kanto/zones/mt_silver/mt_silver.lua) and its [field objects](../mods/kanto/campaign/fields/mt_silver_fields.lua) hold the guard, signs, items and rocks. Strength opens the rock walls that HeartGold climbs with Rock Climb, for the current visit.
- HeartGold archive `a/0/3/7` supplies the nine ground tables. Morning and day match. From 20:00 to 03:59, the Lua handler switches the differing slots to the night species. Eidos keeps the rolled index because identical daytime slots can diverge at night. Only Route 28, the foot and 1F have accessible water for Surf and the three rods.
- Cameron visits the foot on Wednesday and 1F on Thursday. The photo sequence does not save an album entry. The retired idol on Route 28 teaches Steel Wing once because Black uses TM47 for a different move. Moltres remains at Mt. Ember in this campaign.

`hgss_land` places original ground models under a plan. The rows then only describe collisions, grass and water.

| Field | Meaning |
| --- | --- |
| `bank` | HGSS texture bank |
| `indoor` | `true` for a building: same camera, lighting and field rules as `room` |
| `models` | One land member of `a/0/6/5` per block, in the order of `chunks` |
| `planes` | Walking heights in tiles: `bounds` `[x, z, width, depth]`, `height` and, for a flight, the side it climbs to in `up` |
| `plates` | Flat ground added past a block's edge |

- Every walkable tile needs one plane. Two planes cannot overlap. `mat_north`, `mat_south`, `mat_east` and `mat_west` warps start on contact, as at an HGSS cave mouth.
- [hgss_land.py](hgss_land.py) wrote these plans from a local extraction. Edit the plans afterward. A new place needs its entry in `PLACES` and its files in [models.tsv](../assets/heartgold/models.tsv).
- The compiler replaces HeartGold's flat trees, tall grass, flowers, fence, ponds and cave lakes with Black's on the same tiles (`PLANTS` in [land.rs](../kenon/core/src/bin/kenon-map/land.rs)). Banks 10 and 102 also take the green of Black's meadow. Bank 96 uses the snowy trees and grass of Icirrus City. Its flat rocks become solid ones in Black's grey rock, under a cap of snow. The waterfalls stay HeartGold's.
- HeartGold also starts wild encounters on 15 bare tiles beside the ponds of Route 28 and Mt. Silver. The plans make them plain ground.
- [Vermilion Gym](plans/vermilion-gym.json) uses HGSS land 313 and bank 49, with the bins, machines and poles in the ground model. Its bins stand on rows 13, 15 and 17, as [vermilion.lua](../mods/kanto/zones/vermilion/vermilion.lua) expects. Bank 282 keeps the textures and fences of the gym's former room because players already hold it.
- HGSS clears caves to black. The compiler closes bank 80 blocks with black faces so that Black's sky stays hidden.
- The summit repeats HeartGold's panorama on both sides because Eidos shows a wider view.

#### Elite Four decors

- The [HeartGold League models](../assets/models/hgss/README.md) provide the central marks and gates. Lorelei uses land 291 with ice spires. Bruno uses land 292 with the Saffron dojo floor, ropes and four punching bags. Agatha uses land 294 with tombstones and turquoise flames. Lance uses land 293 with the lava model 218 at [16, 16], ribs and a dragon skull.
- The trainer stands on the center of the original Poké Ball at [6, 10] or [6, 11] for Bruno. The south entrance is at [6, 20]. Rows 7 and 6 rise to the north landing. The campaign unlocks [6, 4] after victory.
- [Master's room](plans/champion.json) keeps the Elite Four walkway of land 291 in white marble and silver. The four pairs of columns come from HeartGold's Champion (land 295). The pool is Black's pond texture 101 of bank 98. The compiler value `"league_land": 295` selects this mix. The rival stands on the mark at [6, 10]. At [Hall of Fame](plans/hall-of-fame.json), six golden lanterns frame the mosaic of five tiles and the terminal. The pillars use the grips of the old statues.
- The `km254_056hof` identifier keeps the prefix of the old soil. The compiler sorts the groups by soil name before distributing the models between the lots. Keeping this prefix avoids renumbering the other interiors.

### Route 3

The [Route 3](plans/route-3.json), area 451, begins in [64, 32] in the common matrix. Blocks 681 to 683 extend Pewter City eastward. Passes north of the first two rocky spurs, then south of the third. The north-east fork joins the western section of Route 4.

Fields `cliff` and `upper_cliff` block the walk. Trace the first floor with `cliff`, then the second with `upper_cliff`. Leaves a band of `cliff` between the road and the second floor to form a landing. Adjusts its width to the reference. The generator calculates the relief of the peaks and exposed walls from the nearby tiles, including the edge of the blocks. Uses `ledge` for a crossing edge to the south.

### Route 4

- [western section](plans/route-4.json), area 452, occupies Block 684 in [128, 0] in the common matrix. From Route 3, climbs between the edges to the [Pokémon Center](plans/route-4-center.json), zone 453. The passage to the right of the Centre leads to the entrance of Mt. Moon.
- [East section](plans/route-4-east.json), area 454, occupies blocks 685 and 686 in the matrix shared with Cerulean City. Selects "Route 4 - East" from the exit of Mt. Moon. Follows the road, bypasses the grove south and then crosses the tall grasses towards Cerulean city.
- After the Hall of Fame, use Surf from Route 24 to access [Cerulean Cave](../mods/kanto/zones/cerulean/cerulean_cave.lua) (763 to 765) in [17, 11] in Cerulean City. Six ladders connect the ground floor to the floor and a ladder descends to the basement.

### Cerulean City

[Cerulean City](plans/cerulean.json), zone 458 begins in [128, 64]. Block 687 contains the end of Route 4 and the western quarter. Block 700 completes the city. The zone boundary precedes the houses of 24 tiles. Route 4 East begins in [64, 64].

- The garden house (459) and the burglary house (461) have a back door. The second one overlooks the road is towards Route 9.
- The houses north (460), west (462), south (466) and east (467) each have an entrance. The Pokémon Center (463) includes the treatments and the shop. The house is replaced by the independent shop.
- In [Gym](plans/cerulean-gym.json) (464), the rectangles of `room.pools` indicate the basins in [x, z, width, depth]. They block the walk. Water uses native material. `sea_mizu1` and its 3⁄8 tile area animation under the walkways. Fixed texture `km_pool` dress walls, walkways, edges and ladders. `room.pool_ladders` means a tile of water [x, z] against the north or south edge. The ladders are decorative. The seller of the [cycle store]](plans/cerulean-bikes.json) (465) swap the voucher of the Vermilion Fan Club for the bike. The [fighting and the Cascade Badge](../mods/kanto/zones/cerulean/cerulean.lua) are playable.
- The exterior plan follows the local atlas FireRed and LeafGreen, with a 16-pixel tile and an origin at [4016, 720] for block 687. The atlas also provides the gym and the cycle shop. The home furniture takes over the models of Pewter City and Viridian City.

### Route 5

- From the south of Cerulean City, take the central crossing of [Route 5](plans/route-5.json) (471). Franchis the first four edges to reach [Pension](plans/route-5-day-care.json) (472). Jump the last edge to reach the back alleys to Cerulean city.
- The plan follows FireRed and LeafGreen atlas from [4416, 1312], at a rate of 16 pixels per tile. The first two lines join the openings of the fence of Cerulean City. The Pension is visited. The [south post]](plans/route-5-gate.json) (795) to Saffron City. The underground leads to Route 6.

### Route 8

- From Saffron City, cross [East post](plans/route-8-gate.json) (796) to [Route 8](plans/route-8.json) (495). The passage is three wide tiles.
- The plan follows the atlas FireRed and LeafGreen since [4704, 2048], at a rate of 16 pixels per tile. The path bypasses the two edges and the high grass enclosure. The two openings of the enclosure are free.
- The station uses a model of Gen V. The underground leads to Route 7. The three tiles to the east join Lavender Town without transition. The road has been shifted from 16 tiles eastward into its blocks to keep the distances. An old backup on Route 8 may require repositioning.

### Route 9

- The [Route 9](plans/route-9.json) (514) extends Cerulean City eastward. Take the exit between the two fences, jump the ledge after the first turn, then bypass the cliffs to reach the Pokémon Center of Route 10. For the return, go through the tall grass to the northwest.
- The PokéMaps frame of FireRed and LeafGreen ranges from [5040, 720] to [6240, 1232], with 16 pixels per tile. Both blocks 786 and 787 bear the first 64 columns. The last 11 occupy the beginning of Block 771 of Route 10. Lines 17 and 18 join Cerulean City. Lines 18 and 19 cross the east connection on the trail.
- The area checks indicate 19 road 9 and 6 road 10 tiles accessible via the neighbouring area. Matrix 281 allows the crossing in both directions without changing the map.

### Route 10

- The [Route 10](plans/route-10.json) (509) occupies blocks 771 to 773. The tile [11, 8] corresponds to the pixel [6240, 848] of the FireRed and LeafGreen atlas. The southern edge joins Lavender Town without transition.
- From Lavender Town, climbs up the hole to the right of the edge. Turns the massif eastward to reach the exit of the Rock Tunnel. The Rock Tunnel reaches the northern stretch, near the Pokémon Center.
- From the [Pokémon Center](plans/route-10-center.json) (510), follow Route 9 west to Cerulean City. To reach the Power Plant, go north to the gap in the eastern fence. Use Surf at [26, 13], follow the river south and land on the west bank. The entrance is at [16, 50].
- The [Central](plans/power-plant.json) (511) uses blocks 774 to 777. The PokéMaps plan (`gen3-kanto`, `kanto-power-plant`, floor `area`) starts in [7, 10] at a rate of 16 pixels per tile. The door in [16, 50] leads to the southern carpet. The western carpet also allows to come out in front of this door. The machines and drums are decorative. Walls replace 40 drums to the south to avoid a crash at the loading without changing the collisions.
- From the connection to Route 9, Route 8, Lavender Town and Route 10 move from matrix 322 to matrix 281. The origins advance from 96 tiles eastward and from 64 tiles southward. In the plan of Route 10, the north sector moves from 11 tiles to the right and 13 tiles upwards. The rocky area between the two sections absorbs this gap. Before the update, save in a building if you are in one of these three areas.

### Rock Tunnel

- [ground floor](plans/rock-tunnel.json) (512, blocks 778 to 781) and [subsoil](plans/rock-tunnel-b1f.json) (513, blocks 782 to 785) follow the PokéMaps `gen3-kanto`, interior `rock-tunnel`, floors `1f` and `b1f`. The tile [8, 12] corresponds to the upper left corner of each image.
- From Route 10 north, enter in [17, 28]. Down to the northeast scale, go north of the basement, then down to the east of the second gallery. The northwest scale of the basement leads to the south gallery. Exit south of the sign to reach Route 10 in [6, 79].
- The [1F passages](https://github.com/pret/pokefirered/blob/master/data/maps/RockTunnel_1F/map.json)s and [subsoil](https://github.com/pret/pokefirered/blob/master/data/maps/RockTunnel_B1F/map.json)s give the four pairs of ladders. Five tiles of soil are enclaved behind rocks. They do not cut through.

### Lavender Town

- [Lavender Town](plans/lavender.json) (496) begins at [6240, 2048] in FireRed and LeafGreen atlases. The north passage reaches Route 10. The south passage reaches Route 12.
- The Pokémon Center (497) incorporates the shop. A house replaces its former building. [refuge](plans/lavender-rest-house.json) (498) takes over the plan of the Pokémon House. The [Name Rater’s House](plans/lavender-name-rater.json) (499) uses HeartGold land 280, the animated lamps and the original table and doormat. Houses 500 and 501 use interiors from the project.
- Enter the [Pokémon Tower](plans/lavender-tower-1.json) From the ground floor (502), take the stairs to the right, left, right, left and then to the south to reach the top (508). The spaces behind the counter and between some graves are closed. The [tower script](../mods/kanto/zones/lavender/tower_floors.lua) handles battles and healing. [Rescue Mr. Fuji](../mods/kanto/zones/lavender/tower_fuji.lua) at the top.
- `room.spiral_stairs` replaces the ascending side stair with 64 treads around the room. The original stair footprints and warp indices stay in place. Eidos uses the `SPRL` camera area to project the native step onto the flight. The `HEL2` directory groups each tread and its rail. Eidos fades the upper flight out over twelve treads and clears the view under the stairs. The upper floor keeps its normal stair opening.
- For the separate stairwell experiment, run `mods=$(python3 maps/tower_stairwell.py)` then `./scripts/game/play-test --mods "$mods" --window --layout one`. This compiles a separate copy of Kanto under `build-atlas/lavanville/escalier/cage`. Each `room.stairwell` uses the `STWL` camera area and a horizontal corridor from (5,16) to (27,16). Hold Right to ascend or Left to descend.

### HGSS street textures

Pewter, Cerulean, Vermilion, Lavender, Celadon, Fuchsia and Saffron use [indexed street textures](../kenon/core/src/bin/kenon-map/hgss/README.md) sampled from the offline atlas. Only Saffron uses a new collision grid.

### Saffron City

- [Saffron City](plans/saffron.json) (473) follows the rectangular streets of HeartGold and SoulSilver. In the offline atlas, tile (0, 0) begins at pixel (19968, 3040). Each tile measures 16 pixels. The camera faces north. In Eidos, the `tilt` rectangle uses tile boundaries (left, top, right, bottom). It raises the camera over the street behind Silph and blends back to the default pitch over four tiles. It leaves the controls unchanged. The four existing gatehouses lead to Routes 5, 8, 6 and 7.
- The [Silph lobby](plans/saffron-silph-1.json) (481) keeps its four connections. Enter from the south at (28, 37), the north at (28, 29), the west at (24, 33) or the east at (33, 33). The extra entrances preserve the existing shortcuts through the building. Only the main entrance has a visible door on the exterior HGSS model. The lobby uses the four cardinal directions, with a mat at each threshold. The two short staircases connect the sunken rotunda to the upper gallery.
- The [Trainers Club](plans/saffron-club.json) (478) is next to the Pokémon Center at (18, 50). Its door keeps warp 4 so that existing saves inside the club return to its new address. The dojo (476) and Gym (477) face south at the northeast plaza. The [Saffron City scenario](../mods/kanto/zones/saffron/saffron.lua) frees the Gym after victory over Giovanni.
- Copycat's house (474 and 475) is on the block north of Silph. The east house (479) keeps the former shop site, beside the northeast house (480). The Pokémon Center (492) provides healing and shopping. Mr. Psychic's house (493) stands at the southeast end of the same block.
- Enter [Saffron Station](plans/saffron-station.json) (981) at (10, 16). Walk north through the gates, then west to the stairs. The hall uses HeartGold land 301. The [platform](plans/saffron-platform.json) (982) uses the glazed Goldenrod platform (land 264) to match the reference. Visitors can see the parked train while the line is under construction.
- The platform camera takes the boarding tile as its focus. Approaching that tile turns the view along the tracks. Walking away returns the camera to its normal angle. The controls stay aligned with the map.
- Silph Co. (481 to 491) keeps eleven levels. The HeartGold lobby occupies block 733. Its former extension 747 remains sealed to preserve the archive indices. Floors 2 to 9 occupy two Gen V blocks each. The furniture and bearings are suitable for Gen V models. The twenty controls of the [Silph](../mods/kanto/zones/saffron/silph.lua) use safety cones. Each control remains open after use of the Card Key.
- At the bottom of each level, walk to the right to climb the stairs and to the left to descend. Face the [elevator doors](plans/saffron-silph-elevator.json) and walk north. Choose a floor when the menu opens. Leave through the central south doorway.
- The 17 pairs of teleporters connect the isolated rooms. Border the slabs on the free side. In the west wing of the 6th floor, walk down to reach the 10th floor. Walk up to return.

### Roads 24 and 25

- From Cerulean City, cross the bridge of [Route 24](plans/route-24.json) (468) northward. Turn right after the hedge. On [Route 25](plans/route-25.json) (469), bypass the bushes to reach [Bill's house](plans/route-25-house.json) (470). Land `shrub` represents an isolated bush. Tiles `hedge` form a continuous hedge, including at the junction of the roads. Both lands block the walk.
- Land `bridge` forms the floor of the north-south bridge. The `fence` tiles on each side serve as guardrails. The bridge retains three practical tiles between Route 24 and Cerulean City.
- The planes follow FireRed and LeafGreen atlas. Line 19 corresponds to the northern edge of the atlas. The starting columns correspond to pixels 4016 and 5040. The separation between the zones follows the limit of Kenon blocks. The machines of the house are decorative. Each entrance of `room.pipes` connects two machines in height without altering the collisions. Indicates the left and right columns, then the common line, as in `[5, 12, 5]`. The fighting and Bill's quest remain to be done.
- The addition of these roads moves Cerulean City and Route 4 East of 64 tiles south in matrix 281. Before updating an old save, backup into an interior to avoid resuming in the wrong place.

### Mt. Moon

- Walk south from [15, 30] or [33, 21] on 1F to reach [Mt. Moon Square](plans/mt-moon-square.json) (983). Both exits stay before the fossil choice. The [gift shop](plans/mt-moon-shop.json) (984) opens from 10:00 to 17:59.
- The [square script](../mods/kanto/zones/moon/moon_square.lua) uses local time. Approach the south stairs between Monday 20:00 and Tuesday 03:59 to see the Clefairy. Leaving the square removes the reflection and any unclaimed Moon Stone. A save on the square preserves them until the event ends.
- The flower beds on either side of the pond can trigger a wild Clefable after the League. The pond itself is decorative. The six tiles behind the shop counter are reserved for the clerk.

- From the Pokémon Center of Route 4, enters the cave on the right. At [ground floor](plans/mt-moon.json) (455), walk on the northwest scale from any free neighbouring tile. The other two descents lead to additional rooms.
- At [First basement](plans/mt-moon-b1f.json) (456), follow the gallery south and then east. At [second basement](plans/mt-moon-b2f.json) (457), bypass the central massif east and then south. Go north-west. The last gallery of the first basement leads to Route 4 East.
- The plans of FireRed and LeafGreen begin in [8, 12] in each matrix of 64 × 64 tiles. The seven inter-story links follow FireRed passing events ([1F](https://github.com/pret/pokefirered/blob/master/data/maps/MtMoon_1F/map.json), [B1F](https://github.com/pret/pokefirered/blob/master/data/maps/MtMoon_B1F/map.json), [B2F](https://github.com/pret/pokefirered/blob/master/data/maps/MtMoon_B2F/map.json)). The steps of the second basement remain at ground level.
- For a 32-line block that starts a level above the south neighbour, indicates the lines of `stairs_north` in `north_flights` in ascending order. The engine lifts the terrain and objects from one level by flight to the north. A `plateau` ground can receive a texture on its upper face.
- In one room, `full_carpet` stretches the entire texture on the carpet. This option excludes `tiled_carpet`. Option `partitions.pillars` doubles the height of the isolated pillars and keeps the continuous walls at their usual height.
- Set `cave_palette` to `slate`, `crystal` or `volcanic` to use Black’s cave textures for the floor, crest and walls. Examples include Mt. Moon, Cerulean Cave and Diglett’s Cave. The palette preserves the walk grid, stairs and scripted obstacles. Use `ice_cave` separately for frozen caves.
- Use `km_cavesand` for cave sand. The compiler blends it with the surrounding floor across block boundaries. The `slate` palette uses grey walls and gravel. Mount Moon uses `dark_slate` to shade the rock above the paths while preserving the original floor and sand. Outdoors, `km000_065` uses the seasonal border against grass.
- `km_cavesand` is also the beach and path sand outdoors, for example on Kindle Road. The compiler rounds its edges against grass, water and paving. Use `km_dirt_sand` beside the brown floor of volcanic caves.
- A cave platform uses `cave_plateau` at 16 units of height, `stairs_north` for stairs and `cave_ladder_up` or `cave_ladder_down` for a raised ladder. Active `ice_cave` to replace the rock with the ice materials. Use `cave_switch` for a walkable pressure plate with the Castelia City button (`km230_014`). Keep shafts and hidden switches separate. Use `cave_pit` for both scripted shafts and native falls. The rim follows the rock or ice palette. For a one-way fall, combine `fall` on `cave_pit` to `landing` on `cave_floor`. Both passages refer to themselves in the plan. The compiler disables the return journey.
- Use `cave_floor` for a cave floor, `cave_rock` for a blocker rock, `cave_wall` for one wall and `cave_rim` for a low edge. The walls and edges block the walk. `ladder_up` and `ladder_down` indicate the climb and descent. `warps`, uses `ladder` at both ends to trigger the change of floor by walking on the tile from any free side. Use `ladder_exit` instead for a rising ladder that leads to a `door` on a `cliff_entrance`, so the screen fades like a door. The compiler rejects any other type on a ladder tile. Keep `up` and `down` for staircases.

### Viridian Forest

The [forest](plans/viridian-forest.json), zone 442, connects the two sections of Route 2. From the south gate, go right and go up along the trees. Passes south of the northeast grove, then bypasses the central row by the north. Redescends towards the left panel and crosses the tall grasses towards the north gate. Both gates connect Route 2 directly to the forest in both directions. The six signs are decorative.

The map takes over the route of FireRed and LeafGreen. The 54 × 69 tiles in the reference start in [5, 12] in a matrix of 64 × 96 tiles. Margins remain inaccessible. Buildings use Gen V models. The roofs on the arrival side are shifted southward to leave the player visible.

### Interiors of Viridian City

The five doors take the same building back to the south.

- [house north](plans/viridian-house-north.json), zone 435, is to the left of the gym. [school](plans/viridian-school.json), area 436, occupies the building just south. The HGSS blackboard (53310) covers interaction tiles [6, 3] and [7, 3]. The open book (53336) sits on the desk at [5, 7].
- The [house is](plans/viridian-house-east.json), zone 437, replaces the independent shop. The sales counter is located in the Pokémon Center, as in Gen V.
- The [gym](plans/viridian-gym.json), zone 438, offers a walk between the walls up to the carpet to the northwest. The characters of the houses, school and Gym are decorative. The arrows and yellow slabs are visible on the ground. Automatic movement, fighting and badge are not implemented.
- The [Pokémon Center](plans/viridian-center.json), zone 439, re-uses Block 489 and the scripts of Zone 1 of Black and White. The compiler keeps the staff and redirects the exit to Viridian City. Only Viridian keeps the backpacker. [The regional Center module](../mods/regions/centers.lua) binds his free healing tip to object 7 in every registered Center so copies of the template cannot fall back to his White Forest dialogue. For another city, keep `"pokemon_center": true`, Block 489, and the exit of width 3 in [6, 19]. Change the area, name and two passing destinations. This block is shared with the original game.

## Interiors of Pallet Town

- The left door leads to [home of the player](plans/player-house.json), zone 430. Walk to the right against the staircase from the bottom to reach [Chamber](plans/player-bedroom.json), zone 431. Upstairs, place to the right of the staircase and walk to the left to go down. The row in front of the steps remains free on both floors.
- The right door leads to [home of the rival](plans/rival-house.json), zone 432. In both houses, walk south to the center of the red mat to exit.
- The orange roof building leads to [Prof. Oak's laboratory](plans/oaks-lab.json), zone 433. The central driveway connects the doormat to the table of the three Poké Balls. The characters and the material are decorative.

### Create an interior

- For a stairwell-bottomed room, activates `room.stepped_walls` to connect the wall panels between the north cuts of `room.cutouts`. Each entrance of `room.graves` places a stele on a blocked tile. Uses `{"at": [12, 5]}` for a violet stele or adds `"gold": true` for a golden stele.

- To display a slab in a room, add in `room.panels` an entry like `{"at": [11, 3], "kind": "right"}`. The available patterns are `up`, `down`, `left`, `right` and `stop`. These patterns leave the tile practical.
- To trace walls, add `partitions` in `room` as in [Gym](plans/viridian-gym.json). The rectangles of `bounds` use the local coordinates `[x, z, largeur, profondeur]`. The rectangles can overlap to form angles. The compiler blocks the covered tiles and only draws exposed faces. The textures `side`, `trim` and `cap` dress the facade, border and top. Set `partitions.inset` to `true` for low solid walls that need one eighth of a tile of clearance for sprites on the south side. The floor fills the gap. Set `partitions.tall` to `true` for two-tile walls with a half-tile setback on exposed south faces. The collision footprint stays unchanged. Use `partitions.railings` for single-column runs of low rails. Leave a gap in the bounds for each crossing.

- To create a piece, uses `room` in place of `rows` in a plane without external connection. The rooms can occupy one block, two blocks side by side or four blocks in square. Each pair [x, z] of `room.rubble` Place a blocker rock. `bounds` and `rug` give the rectangles of the floor and carpet in the format `[x, z, largeur, profondeur]`. The walls follow the north, west and east edges of the ground. The south side remains open for the camera. The back wall is located 0.625 tiles behind the first row to leave the character visible. The furniture in this row can occupy this space by keeping their collisions. `floor`, `wall` and `carpet` means the floor, wall and carpet. For a room without carpet, omit together `rug` and `carpet`.
- Place a north-facing room exit on the first floor row in its column. Kenon aligns the cabin door (39847), standard door (40985) and elevator (53311 for HeartGold, 33709 for Black) with the back wall. Keep the collision and warp of an elevator on the floor. For a door, Kenon moves both one tile back into the wall, as Black does, so the player reaches the leaf and can walk past it. The leaf opens on the way through, whatever the warp kind. Lua scripts must use the resulting tile. Kenon cuts a dark opening in the wall behind the leaf and puts the wooden frame of Black’s Royal Unova around cabin doors. For a cabin door on the west wall, use `"rotation": 90` on the first floor column with a `door_east` warp, as on the [S.S. Anne’s third floor](plans/ss-anne-3f.json). Use `stepped_walls` with `cutouts` to join recessed sections, as on the [Trainer Tower roof](plans/sevii-tower-roof.json).
- For a door in the near wall, which the camera never shows, place a `pad_down` warp just below the last floor tile. Kenon opens a notch there, as HeartGold does on the S.S. Aqua. In a room with framed cabin doors (39847), the notch gets the room's carpet and low posts of the same wood.
- Use `room.decor` for small objects on furniture. Each entry has a `kind` and an `at` tile in local coordinates. The furniture supplies collisions. Keep Lua interactions aligned with the visible object. For a two-tile [vending machine](plans/celadon-store-6.json), use the native model and register both tiles.
- Place `{"kind": "books", "at": [14, 7]}` on a standard partition or table 53342. The compiler sets the stack height from the support and uses Black’s two desk book textures, as in the [Pewter Museum](plans/pewter-museum.json).
- Use HGSS beds (53265) and televisions (53267). Leave the wall clear where there is no Black clock. Do not place 53264. Face a horizontal Black PC desk (32786) south with rotation 270. For stacked books, use `room.decor` with `{"kind": "books", "at": [x, z]}` on a table or counter. Use `floor_books` for a blocking stack on the floor. Keep open books separate.
- In `props`, `"passable": true` keeps the collisions of the ground under an object. The entries of `npcs` indicate the sprite number and the local tile of the immobile character. Optional `dir` sets the initial facing (0 north, 1 south by default, 2 west, 3 east). To place a sprite on a blocking cabinet, informs `elevation` in tiles. Set `"on_blocked": true` for a character who stands on other blocked scenery, such as the curb in Pewter Gym. The tile stays closed to the player. No dialogue is associated with these characters.
- Prof. Oak uses [plate provided](https://img.xooimage.com/files47/7/0/d/prof-chen-1dab414.png), kept in `plans/prof-oak.png`. Field `sheet` refers to a PNG placed next to the plane. For Oak, the transparent board measures 256 × 256 pixels. The four lines correspond to the front, left, right and back views. The compiler uses columns 1, 2 and 4 of each row and adds a texture to the game. Oak uses the added code 12549.
- For a character created by Lua, declare his board without static event with `"actor_sheets": {"12555": "erika.png"}` in the plan, then use the same code in the script. Use a new character code in the range 0x3000–0x3EFF. Check [the inventory](../assets/sprites/kanto.csv) and leave room for Followers at 0x3801 and above. See [the boards of Celadon City](../assets/sprites/compat-overworld.md#extracted-boards-for-celedon-city).
- For a sprite drawn by a [WebAssembly generator](../updates/generators), declare the native sprite whose layout it uses. [Route 12](plans/route-12.json) declares `"actor_sheets": {"12566": {"generated": 4450, "offset": [8, 6]}}` for the [sleeping Snorlax](../assets/sprites/compat-overworld.md#sleeping-snorlax), which has the 64 × 64 frame of Wailord. Its drawing is two tiles wide. It lies flat, without the round shadow of standing characters or the idle bounce of Pokémon. `offset` moves it east and south, in sixteenths of a tile. Place the actor on the left tile and manage the other collisions and interactions in the script.
- The laboratory rival uses Blue board extracted by ChrisX698 (`plans/rival-blue.png`), code 12548. The compiler reads the 12 poses on the top left of the 191 × 254 pixels PNG and makes the white background transparent. The source file keeps the battles illustrations and credit.
- For a bank accessible regardless of departure, `shore_landings` indicates the free tiles adjacent to the water from which to check the paths. This option does not give the player Surf.
- A secondary exit `exit_west` is located just to the left of the floor of the room. It targets the same door as the main exit `exit`. The player always enters through the main exit.
- In a room (`room`), the passages `up`, `down`, `stairs_north` and `stairs_south` automatically animate the player and his shadow, even with a new model. For standard side stairs, use a grip `bounds` 2 × 1 tiles. Center the model on the row of the passage. With rotation 180°, put `up` on the left tile of model `32771` and `down` on the right tile of model `32772`. Use `down` to open the floor above the steps. For the opposite orientation, set `mirrored_stair: true` and rotation 0°. Use `pad_left` on the right tile of model `32771` to climb west or `down_east` on the left tile of model `32772` to descend east. Kenon aligns the walking animation with the steps.
- In `warps`, `at` gives the local tile and `to` contains the area number and return pass index, counted from zero. Associates a blocked door (`door`) at a free exit (`exit`), or a climb (`up`) on a descent (`down`) For a multi-tile `door` or `exit`, set `at` to the leftmost tile and `width` to the number of tiles. Use three tiles for the front of gate 41639, centred on its opening. The two stairs occupy blocked tiles. `pad_right` approached from the left to a slab `pad_left` These passages keep the floor under the slabs. Checks both directions with `./scripts/maps/kenon-map check maps/plans`.

- Set `"dynamic_exit": true` on the single south exit of an `hgss_elevator` room. All floors must use the same door index. The script redirects the native exit by zone.
- Set `room.sea_backdrop` to draw the animated sea south of a single-block cabin. Keep the last playable row at Z 9 or earlier. The sea starts at Z 16 and does not change collisions. The [ferry](plans/sevii-ferry.json) uses the same ship as the ports, raised 0.55 tiles to expose its foam.
- Set `"arrival_only": true` on a ferry warp to preserve the incoming index and direction while disabling native departures. The cabin script chooses the destination when the player exits. See [the ferry script](../mods/kanto/systems/travel/ferry.lua).

## Change the region

- `mods/kanto/new-game.txt` contains the number of the starting area. Field `spawn` of its plan sets the coordinates. Deletes this file to find the original departure.
- `mods/kanto/new-game-professor.txt` makes Professor Oak open a new game, then introduce Red and Blue. See [its format](../eidos/docs/game-tables.md#new-game-professortxt). His speech is in [44.msg](../mods/kanto/a/0/0/2/44.msg).
- `mods/kanto/new-game-flyover.txt` gives the starting area, the exterior area and three X/Z pairs relative to the exterior spawn. Keep each offset between −31 and 31 tiles. The optional [Cinematics mod](../mods/cinematics/README.md) blends these anchors over several shots and controls the zoom, angles and fades. Without either file the game skips the flyover.
- `mods/kanto/kanto.txt` contains one line per marker, in format `zone x y name`. The coordinates are in pixels from the upper left corner of the bottom of 256 × 168 pixels.
- The native card reads the descriptions in [185.msg](../mods/kanto/a/0/0/2/185.msg). Use the zone number as the text identifier for Kanto. Entries 0 to 106 remain reserved for Unova.
### Edit Card in Kenon

- Lance `./scripts/maps/kenon-map dev`. Return to the map of the world then open **Edit region**. The button appears in the active work project if [region.json](region.json) is present. The exported mods remain searchable without giving access to the sources.
- In **Places**, select an area. Move its marker with the mouse or the X/Y fields. Click on the map to add an area without a marker. **Anchor** combines an interior with the landmark of its city. Move an associated marker the detachment.
- Check **Allow Fly outdoors** to allow the departure. **Add Fly destination** chooses the arrival building and the wording. Kenon uses the tile south of the door and the origin of the matrix. A destination automatically authorizes the departure. Change the building keeps the visit bit.
- In **Roads**, choose a road and a summit. Move, add or remove peaks. An anchor on a marker follows its movements. **New road** adds a line to two peaks.
- **Save region** validates the source, detects competing changes, then saves `region.json`. Synchronization also monitors the RGBA background and publishes the result after compilation. Validation errors preserve previous files.

### Sources and compilation

- `start_zone` identifies Fly's original destination. Kanto uses Pallet Town (428). Kenon forbids its deletion and mod reads its bit in the generated data.
- [region.json](region.json) contains markers, routes, arrivals and graphic elements. A position is either a couple of pixels `[x,y]` or a zone ID. The referenced identifiers must have a mark. The decorative layers `rings`, `landmarks` and `islands` are set directly in the file.
- The compiler checks [limits common to Eidos and Kenon](region-limits.json), references, positions, doors and visit bits. It draws the map on `<id>-terrain.rgba` and generates `<id>.rgba`, `<id>.txt` and `geography.lua`. Names come from the plans.
- `./scripts/maps/kenon-map check maps/plans`, `build` and `sync` use the same compiler as the preview. The `build` command also creates `kanto.png`. The starting files remain independent of the planes.
- `./scripts/maps/kenon-map geography maps --check` compares the three outputs with the sources without writing in mod. `node maps/kanto.mjs --check` remains available. After a change of matrix origins, uses `./scripts/maps/kenon-map sync` to also update `zones.json`.

## Regional badges

- `python3 maps/badges.py` converts the eight GLB V1 models from `maps/badges/kanto/` to `kanto.badges`. Triangles retain their relief and colours per apex. The converter checks that each side is of uniform color.
- FFmpeg decodes the V1 sprites for the DS case. Each badge uses the 15 opaque colours available in its palette. The game loads `kanto.badgecase` only in Kanto areas.
- The same script generates `kanto.leaders` from the eight VS busts already provided by the mod. The portraits follow the order of the badges. The Grey Trainer card the portrait as long as the corresponding badge is missing.

## Live work

From the root of the repository, run `./scripts/maps/kenon-map dev`. Kenon opens the editable project on the first area. File [mod-name](mod-name) designates the destination folder in `mods/`. The CLI monitors all JSON files from [plans](plans). The window closes the monitor. To directly open Route 1, launches `./scripts/maps/kenon-map dev maps/plans/route-1.json`. The Cli continues to monitor all the project maps.

- `./scripts/maps/kenon-map watch` follows plans when Kenon is already open. Ctrl+C stops ordering.
- `./scripts/maps/kenon-map sync` applies all plans once only.
- [zones.json](zones.json) lists areas, blocks, matrices and starting points. Keeps [kenon-map.json](../mods/kanto/kenon-map.json) with the project. Kenon uses this file to reload the scene after a full release. The camera remains in place and the map cancellation history is reset.

The CLI uses the data extracted by Eidos. To choose a precise ROM or extraction, set `DATA` with an absolute path before launch. The dev mode uses Rust, Node.js, npm, Python 3 and lsof on macOS.

## Add Card

```sh
./scripts/maps/kenon-map new maps/plans/village.json
./scripts/maps/kenon-map check maps/plans
./scripts/maps/kenon-map sync
```

- `new` assigns the next free zone number after the last field in the folder. Change field `name` and keep field `zone` stable. You can rename the file.
- `check` verifies identifiers, grids, models, rights-of-way and departures. Each group of off-track local tiles is identified by area, ground size and water, first tile and footprint of its coordinates. A neighbouring area can provide access to a locally isolated group, such as the north of Route 15 from Route 14.
- `./scripts/maps/kenon-map catalog` lists the models of Bourg Sketch with their tile dimensions.
- Synchronization goes from plans to the project. Manual changes to the mod do not go back to plans. If Kenon and the CLI change the same file, the CLI reports the conflict and suspends publication. An invalid plan, a duplicate area or the disappearance of an already published area also blocks the update.

## Connecting two areas on foot

In the Pallet Town Plan, `"north": 429` places Route 1 north. This statement alone allows passage in both directions. The compiler aligns the edges is planes. It requires at least one common column with a free tile on either side of the connection. The current path occupies columns 16 and 17, counting from scratch.

The [port of Vermilion](plans/ss-anne-harbor.json) joins the [city](plans/vermilion.json) on foot on matrix 281. With `north`, field `north_offset` moves the east edge of the south plane into blocks of 32 tiles. The value 1 moves it eastward of a block. The port thus keeps the ferry dock to the east. In `chunks`, the value 0 leaves a location to another area. The 32 × 32 tiles corresponding to this must be `blocked`. The southwest block of the port rectangle belongs to Fuchsia City.

In the [Seafoam Islands](plans/seafoam-islands.json)s, `ice_cave: true` gives a frosty appearance to the ground, walls and banks. The `cave_rock`s are blocked tiles with crystals in relief. The Strength's moving rocks keep their usual appearance. The ground remains practical without slipping and Surf retains its animation.

In Pallet Town, `forest_edges: true` extends the ground and trees to the west and east to mask the void in the camera field. This option requires an exterior of 32 × 32 tiles with the two side columns blocked and empty space on either side in the matrix. It does not alter collisions.

For an outdoor pass with transition, `pass_margin` accepts `"north"` or `"south"`. Kenon extends the last row of land of six tiles beyond the edge to mask the background of the camera. Keep this row without objects and leave the path open between the cliffs. This visual margin does not change the collisions or coordinates.

Pallet Town's optional field `north_approach` describes eight connecting lines. At compilation, they occupy the fully blocked southern margin of Route 1. The LTC refuses to replace an accessible tile, object or tree on the border. The source plane of Route 1 remains intact. These eight lines belong to the block of Route 1 in Kenon and in the game.

The LTC builds a common matrix and maintains the local coordinates for the objects and departure of each plan. `origin_x` and `origin_z` in [zones.json](zones.json). Use `./scripts/maps/kenon-map check maps/plans` to validate the links. For a horizontal connection, indicates `"west": 443` in the plane east of Pewter City. The compiler aligns the south edges if the right plane is shorter, and the north edges if it is higher. To change this alignment, `west_offset` indicates the offset of the north edge of the east plane in relation to the northern edge of the west plane, in blocks of 32 tiles. A negative value moves the east plane towards the north. In the east plane, `west_trees` gives the starting lines of the trees on horseback on the connection. The four tiles must already be blocked with `blocked`. To extend an area northward, indicates its number in `south` on the new plan. For example, Route 4 indicates `"south": 451`. A plan can combine `west` with `north` or `south`Cycles and overlaps remain prohibited.

## Overview and export

```sh
./scripts/maps/kenon-map render mods/kanto 428 pallet-town.png
./scripts/maps/kenon-map build maps/plans build-kanto
```

`render` produces a top view of the selected area in the existing project. `build` compiles the plans in a new folder with a single mod and a directory of previews per zone. Pallet Town views are in `build-kanto/428/`. To test an area in Eidos, load the mod with a test backup and use its field `debug_warp` as variable `EIDOS_DEBUG_WARP`.

## Plan Format

[Pallet Town](plans/pallet-town.json) occupies a block of 32 × 32 tiles. The [Route 1](plans/route-1.json) occupies two superimposed blocks of 32 ×32 tiles. The matrix accepts up to 30 × 30 blocks. Each plane remains limited to 30 blocks. List `chunks` lists the blocks from left to right, then from north to south. The Viridian Forest uses blocks 665 and 666 to the north, 667 and 668 to the center, 669 and 670 to the south. Keep these numbers stable. Each block corresponds to 32 lines of 32 tiles in `rows`. The coordinates start to zero to the northwest. X increases to the right and Z down.

In `rows` and `north_approach`, each line is a JSON table. Here is an extract of four tiles.

```json
["grass", "path", "michi_isi", {"terrain":"blocked","texture":"michi_isi"}]
```

- The names in the table below activate automatic behaviors and borders.
- A single texture ID covers a free tile. To keep a precise behavior, says `terrain` and `texture` together. The last two tiles in the example have the same stone floor. Only the last one blocks the player.
- The [HeartGold library](../assets/models/hgss/README.md) lists the Viridian facades and their model IDs.
- Use `{"pavement":"km218_020"}` for a paved path. Kenon trims opaque paving with seasonal grass on sides that do not touch another path or a path ledge.
- An explicit texture replaces the automatic drawing of the floor on this tile. It occupies the entire tile. The transparent areas show grass. The old lines of characters remain legible.

### ROM Catalogue

Launch `./scripts/maps/kenon-map assets build-kenon-assets` from the root in a new folder. Then opens `build-kenon-assets/index.html` offline. The search accepts a name, ID or lot. Filters display the resources available for an area and category. The ranking by pattern or size is approximate.

- `textures/` contains the floors of archive 14, including seasonal variations. The CLI splits images of the same size and pixels.
- `models/` brings together the decor models of archives 229 and 230 with their textures. Dimensions indicate the width, depth and height of tiles. Duplicating compares the model and textures it uses.
- In each file, the N number of a board corresponds to `N.png` and the N entry of `index.json`. Copy its field `id` to the plan. The other references of the same resource appear in `sources`. The `zones.json` file in the catalogue links the field numbers and names to the lots. The presence in a lot does not guarantee that the map uses the resource.
- The previews come from the local ROM. File `build-kenon-assets` is ignored by Git. Use the same ROM to generate the catalog and compile the maps.

Field line extract and object example placed using two different batches.

```json
["grass", "km086_087", {"terrain":"blocked","texture":"km098_104"}]
```

```json
{"model":41248, "at":[12.5, 6], "bounds":[10, 5, 5, 3]}
```

- Model 0 is the Pokémon Center. Its `bounds` cover the five tiles around the door, such as `[2, 7, 5, 5]` for `"at": [4.5, 9.75]`. The compiler also closes its side wings to walking and Surf, one tile on each side above the door row. On imported HeartGold land, close missing tiles with `closed_after_import` and [a generator recipe](../updates/README.md#generating-resources-on-the-client), as on [Mt. Silver](plans/mt-silver.json).
- Global texture references refer to a fixed variant. Local names like `michi_isi` keep their seasonal variants. The `./scripts/maps/kenon-map textures` command lists local names. With a new folder in argument, it exports their board. The `./scripts/maps/kenon-map catalog` command lists local models.
- The LTC builds the four lots of land and the table of models in the format of the game. The linked areas without transition share these lots. The models retain their sub-models, including doors. The model identifiers visible in the compiled project are local and can change to the compilation.
- The compiler appends four non-seasonal areas (282 to 285). Their building packs use members 72 to 75. Area 285 holds the Indigo hall and its own palettes. The batches are limited to 255 entries per dictionary and 127 models, including 96 import locations and their submodels. The materials remain limited per block of 32 × 32.
- Kanto and the Sevii Islands stay in spring. Each added area uses one spring texture pack and the Kanto region sets `seasons = false` for the weather, battles and season sign ([regions](../mods/regions/README.md#seasons)).
- The field loader reserves 110,600 bytes per land block. The compiler rejects a larger block because it would corrupt memory in the game. Simplify the block if you reach this limit.
- Launch `./scripts/maps/kenon-map check maps/plans` on the complete project before publishing. Checks the result in Kenon and in play. External PNGs are not supported.

### Automatic land

| Value | Overworld | Collision |
|---|---|---|
| `grass` | Herb | Free |
| `path` | Path with border | Free |
| `flowers` | Flowers | Free |
| `tall_grass` | High grasses | Free |
| `ledge` | Edge on the grass | Jump south |
| `west_ledge` / `east_ledge` | Vertical edge, angle rounded to connection with a horizontal edge to the south | Jump west or east |
| `cliff_entrance` | Opening on the south face of the first rocky floor. Keep `cliff` on its left and right, or it stands out from the wall | Blocked without passage |
| `path_ledge` | Border on a path | Jump south |
| `league_wall` | Covered wall of the checkpoint | Blocked |
| `league_arch` | West pillar of an arch. Leave three tiles free or water before the east wall | Blocked pillar |
| `stone_post` | Stone base | Blocked |
| `water` | Water with automatic banks | Blocked by default. Active Surf with `surfable` or `surfable_water` According to the plan. Keep the same option on both sides of a connection. |
| `fence` | Horizontal closure | Blocked |
| `cave` | Northwest corner of a cave of 8 × 6 tiles, south entrance | Whole block |
| `forest_tree` | Upper left corner of a tree of 3 × 2 tiles | Whole block |
| `tree` | Upper left corner of a tree of 2 × 2 tiles | Whole block |
| `blocked` | Herb with invisible obstacle | Blocked |

`spawn` contains the starting tile [x, z]. For each `props` object, indicate its model, its `at` tile centre and its `bounds` blocked rectangle in the form [x,z, width, depth]. The `rotation` optional field uses degrees. Loose rocks need none: the compiler turns every `cave_rock`, `sea_rock` and `room.rubble` by an angle drawn from its zone and tile, and shrinks it to stay on that tile. Black's flat rock models (32790, 32791, 40962, 40967, 40968, 40984) face the camera, so about half are mirrored instead, unless the plan writes their `rotation`. `elevation` adjusts the height of the model above the floor in tiles. The `static_pose` field disables the model animations for this instance, for example for the museum model. Adjusts the rectangle if you turn the model. Control is on the declared rectangles, without testing the roof volumes.

Surfable water uses movement flags `0x16` to prevent mirrored sprites below swimmers.

The `water` tiles form a continuous surface below the ground level. The CLI adds a rocky bank to the contact of the earth. To extend a canal to another block, trace the water to the edge of the grid. The Cli leaves this end open.

## Limits

The grid of the outside maps uses the material locations of the Gen V model block. The edges allow a jump without changing the height of the neighbouring terrain. The buildings without passage remain decorative.

### Wild encounters

Each plan can define `grass_encounters` and `surf_encounters` independently. Both use a base `rate` from 1 to 100 and `slots` of [national species ID, minimum level, maximum level], inclusive. The compiler writes one native table for all seasons. Tall grass uses the 12 ground slots. Set `floor_encounters: true` with a ground table for walkable dungeon floors. Surf uses five slots on navigable water. See [Route 21](plans/route-21.json) and [Mt. Moon](plans/mt-moon.json).

Black's phenomena read their own tables. They appear once the player holds the region's first badge.

- `spot_encounters` holds 12 ground slots for rustling grass. With `floor_encounters`, it also turns the floor into Black's cave ground, which raises dust clouds. Dust gives a Pokémon 40% of the time and otherwise a gem or an evolution stone.
- `nugget_bridge: true` draws the gold deck and rails on the three-lane bridge in Route 24 and Cerulean City. Enable it on both plans at the boundary. Bank 283 supplies the HeartGold textures. The existing `bridge` and `fence` cells still control movement.
- `bridge_shadows: true` lets the shadow of a flying Pokémon cross the plan's `bridge` tiles. It shares `spot_encounters` with the grass, so list flying species there. Shadows give a Pokémon 20% of the time and otherwise a feather.
- `ripple_encounters` holds five Surf slots for rippling water, and `ripple_fishing` the five Super Rod slots there. The Super Rod uses Black's 40/40/15/4/1 in ripples. Old and Good Rods keep their usual table with a certain bite.
- Every map where the ground or the water can raise a phenomenon needs its table. `maps/tests/test_encounters.py` checks both directions.

The [Red tables](https://github.com/pret/pokered/tree/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/data/wild) supply Kanto's new species and levels. Round rates to percentages. Map Red's ten slots to Black's twelve in order 1, 2, 3, 4, 5, 6, 3, 7, 8, 9, 8, 10. This approximates the original weights to the nearest percent. Routes 1 and 21 retain their existing land tables. Routes 2, 3, 4, 22 and 23, Victory Road and Cerulean Cave use the FireRed land tables. The Pokémon Mansion (Muk kept) and Seafoam Islands (Slowpoke, Slowbro and Staryu kept) merge them with LeafGreen species. Sea routes use Tentacool with level ranges for the common slots. The Tower and Safari Zone retain scripted encounters. Sevii uses [FireRed](https://github.com/pret/pokefirered/blob/master/src/data/wild_encounters.json) with combined habitats where routes share a map. Cerulean Cave and Sevii retain their Generation II encounters. Phenomena use only Kanto species.

Every Kanto species can be caught without trading. The starters, fossils, Porygon, Mew, Snorlax and evolutions missing from the source tables each hold a single 1% ground slot in one location, in place of a species that keeps another slot there. The legendary birds and Mewtwo remain scripted and return after a knockout. `maps/tests/test_encounters.py` checks the coverage and the slots.

Face water and select a rod in the Bag’s Key Items pocket. Choose Use, then press A when the bite indicator appears. Pressing A directly at the shore still uses Black’s Surf check.

`fishing_encounters` supplies the Super Rod (447), in rippling water too unless `ripple_fishing` replaces it. `rod_encounters` maps additional item IDs to five-slot tables. Kanto uses copies 665 and 666 for the Old and Good Rods. All three rods can be registered independently in Key Items. Y uses a single registered item directly or opens the native list when several are registered. The mod’s `fishing_shortcuts.txt` assigns stable save codes 26 and 27 to items 665 and 666. Keep those codes when editing plans. Black reserves codes 0–24 for its own shortcuts and 25 for empty slots. The native list holds 25 entries in total. Optional `weights` must sum to 100. Black defaults to 40/40/15/4/1. Kanto rounds the bite rates and the three-way split to whole percentages. Black handles the cast, timing, lead abilities and battle. The Safari Zone applies its own battle rules on a successful bite.

Run `./scripts/maps/kenon-map sync` after editing the plans. Kenon shares identical alternate rows in archive 126. [Kanto](../mods/kanto/systems/field/field_services.lua) passes the generated `fishing_rods.txt` and `fishing_weights.txt` tables to [Adventure](../mods/adventure/README.md#rods-and-shortcuts). Each key combines the item ID in the upper 16 bits and the zone in the lower 16 bits. Zone 65535 registers an alternate rod for the Bag. The weights table stores the first four percentages in successive seven-bit fields, starting at the low end.

### Door alignment

The centre of the passage tile [x, z] is [x + 0.5; z + 0.5]. The pivot of the building depends on the model. For houses 4 and 5, places the pivot at x + 1 and z - 0.75. The door is a half tile to the left of the pivoted. For a south-facing gate 41639, uses x - 0.5 and z - 2.5. Checks the threshold in play before and after the passage. Test `kanto_doors_match_the_visible_thresholds` controls the positions of the already calibrated models.

## Outdoor camera audit

Run `./scripts/assets/game-assets prepare` first. Use `python3 maps/audit_void.py` to list candidate viewpoints as JSON lines. The scan follows open tiles from spawns and warp points in each shared matrix. It checks adjacent empty chunks within 11 tiles horizontally, 7 north and 6 south. The default sample keeps a maximum exposure per chunk, direction and travel mode. Zones without a candidate get a northern control point with an empty `edges` object. Add `--all` for every candidate tile or repeat `--zone 429` with other IDs to limit the scan.

With Pillow installed, run `python3 maps/audit_void.py --zone 429 --capture build-atlas/edges`. It starts a hidden single-screen Eidos session, warps to each sample and writes PNGs and `results.jsonl`. A row includes local and matrix coordinates. The scan flags purple background connected to the screen edge covering at least 0.2% of the view below the HUD. Run `python3 maps/audit_void.py --image screenshot.png` on an existing capture. A null result indicates a possible transition mask.

The projection estimates a wide phone view. Trees and scenery beyond the map can hide a gap. Review captures for purple scenery. The scan excludes rooms, caves and retired ferry maps, ignores story requirements and does not simulate Surf activation or one-way movement.

The single-screen GPU renderer extends the outdoor scenery in `eidos/sdk/field_margins.inc`. For each new outdoor zone, select its terrain in [field_margins.txt](../mods/kanto/field_margins.txt). The renderer reads installed campaign textures and projects the scenery behind the loaded blocks. It adds no collision, warp or grid data. Keep the tree dimensions in sync with Kenon's `Mesh::tree`. Run `python3 -m unittest maps.tests.test_audit_void` to check coverage and the detector.

## Kanto Publishing Controls

- `python3 maps/audit_people.py` compares every person's sprite with the ground of their tile: swimmers on land or right below a bank, walkers in water, people in a blocked tile or outside the map. It also runs in the integrity tests. Actors that a scene spawns directly are not covered.
- Runs `python3 -m unittest discover -s maps` to recompile out of mod and compare the output, manifest and published files. Inspects each discrepancy before changing the manifest.
- The [reference of the islands](isolated.txt) lists off-track local groups. Orders `sync`, `watch` and `dev` refuse a new or modified group before publishing. Checks accesses from neighbouring maps, teleports and conditional passages and then updates only lines validated since the exit of `./scripts/maps/kenon-map check maps/plans`. A group disappearance is allowed.
- The [matrix control](tests/test_integrity.py) follows the connections, the edges oriented, the Surf tiles and the entrances to the passages. It checks the actors, the arrivals of Fly and the first tile of each line of view declared via `Trainer.watch`. It does not simulate the conditions of search or other characters in motion. The showcases and the counter of the League remain places of decoration or service.
- After a scene change, [updates NPC reservations](../kenon/docs/lua-people.md). Validation scripts report an outdated list.
- `neutral_grass` receives local coordinates of free grass tiles with two bytes of movement remaining at zero. Route 1 keeps the retouch published in (10, 17) without altering its collision.
- `surf_channel` defines an inner rectangle of water in the form `[x, z, largeur, profondeur]`. Only this rectangle receives the flags of Surf. It excludes map edges and global Surf options. Route 12 and the center of the Safari Zone keep their routes on foot and their barriers.
