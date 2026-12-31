# HeartGold 3D models

This inventory describes the Japanese HeartGold export. Archive and model paths below refer to local files. See the [asset guide](../../heartgold/README.md) for setup.

[models.tsv](models.tsv) maps 2,226 source references to 1,641 distinct NSBMD files in `heartgold-jp.zip`. Search by internal name or by archive and member number. Identical files share one ZIP entry. The ZIP also contains the original separate Nitro textures and animations. Its index.json records the source, member and byte offset for each resource. A member can contain several resources.

| Folder | Source | Contents |
| --- | --- | --- |
| field | a/0/4/0 | Exterior buildings and props |
| room | a/1/4/8 | Interior props |
| land | a/0/6/5 | Map geometry |
| a, data | Other archives and files | Other models, animations and textures |

Models with an embedded TEX0 block carry their own textures. Separate texture sets and animations remain in their source groups. This archive is a reference library. Kenon reads the working copies in `field`, `room` and [cycling](cycling) registered in the map compiler.

## Viridian City

HeartGold land member 118 places the four facades and seven streetlights. The Kenon plan uses 0xC000 plus the field member number. The compiler extracts the textures into the shared building pack and assigns local IDs to the models and doors.

| Member | Kenon ID | Role | Adaptation in the working copy |
| --- | --- | --- | --- |
| 315 | 49467 | East and north houses | Side walls extended under the eaves, door 94 |
| 316 | 49468 | Unused, no doorway in HGSS | Walls extended under the roof, lower trim recessed and windows moved apart for a central door 94 flush with the facade (Z = 16) |
| 317 | 49469 | Trainers’ School | 62.5% scale with door 94, rear flowers moved 64 source units toward the building |
| 318 | 49470 | Gym | Native scale with door 16 |
| 329 | 49481 | Streetlight | Original model, placed three tiles above ground to match its high origin |
| 94 | 49246 | House door | Shared by both houses and the school |
| 16 | 49168 | Gym door | Native scale |

The seven streetlights follow the current street layout. Two pairs flank the west road. Three lights line the east side near the gym, the junction and the flower bed. Each pole blocks one grass tile. The original halo stays visible day and night.

The two houses and the school use the facade lighting for the `mado` material (light mask 1, ambient 0x7FFF). The original mask 4 with zero ambient rendered black panes in Black. The `h_mado` reflection texture and the archived models are unchanged.

The existing Black warps handle traversal. The Gym occupies seven by five tiles, with the door at (24, 8). The Pokémon Center and interiors keep their original definitions. The former gym remains in the shared pack to preserve slot numbers and palette ordering elsewhere. Only the HeartGold gym appears on the map.

## Route 28 and Mt. Silver

The `mt-silver` folder holds unmodified copies of 29 land models (123–125 and 568–593), texture banks 10, 80, 96 and 102 and two texture animations (84 and 85 of `a/1/0/6`). [models.tsv](../../heartgold/models.tsv) lists each source. The map plans refer to the land member numbers. The compiler draws Black's plants, water and snowy rocks in place of HeartGold's. See [the map notes](../../../maps/README.md#route-28-and-mt-silver).

## Kanto towns

The following field members use original HeartGold placements from land members
126, 133–136, 141–144, 156, 170–173, 184–185, 192–194 and 201 as references.
The plans keep their warp tiles. Each number in
the door column identifies an attached model. Offsets in map units are in
`Buildings::add_hgss`. Doors scale with the building. A dash means no child.

| Town | Facade members | Door members | Adaptation |
| --- | --- | --- | --- |
| Pallet | 313 houses, 314 lab | 310, 311 | Both houses use Red’s exterior as placed in land 201. Houses at 75%. |
| Pewter | 292 houses, 293 museum, 294 gym | 301, 301, 220 | Museum annex front advanced 32 units, ridge advanced 16. The [museum generator](pewter_museum.py) replaces the middle east window with a stone arch. A separate 301 door sits behind the arch at local X=112, Z=17. |
| Cerulean | 276 houses, 277 closed houses, 278 bikes, 284 gym | 286, —, 15, 220 | Native scale. |
| Vermilion | 215 houses, 216 closed houses, 217 fan club, 219 gym | 221, —, 225, 220 | Native scale. |
| Lavender | 87 Name Rater, 280 houses, 1280 east house | 15, 288, 1288 | 1280 and 1288 are 75% copies of 280 and 288 to clear the cliff. |
| Celadon | 237 and 238 closed buildings, 240 prizes, 241 casino, 243 restaurant, 245 gym | —, —, 24, 1015, 133, 220 | Prizes at 62.5%, casino at 87.5%, restaurant at 75%. 1015 is the casino copy of 15. |
| Saffron | 250 gym, 251 houses, 252–254 towers, 255 dojo, 256 station, 257 Silph, 258 Copycat | 220, 259, —, 94, 260, 261, 259 | Native scale. Land members 133–136 supply the new street grid. Signs use 29, 31 and 33. Lamps use 330. Only the south entrance to Silph has a visible door. |
| Fuchsia | 297 houses, 299 office and warden, 300 gym | 307, 306, 220 | Houses and offices at 75% to preserve rear access. |

Black plays the opening and closing groups on each door instance. The
HGSS clips (`field/`) come from `a/1/0/6` in the supplied archive.
Members 1 and 2 rotate a right-hinged leaf. Members 35 and 36 retract
a single panel, including the recessed panel behind the Name Rater’s tent.
Members 110 and 111 slide the two Silph leaves apart. The annex door
uses the same groups as an attached door. Rear and side warps without a
visible leaf keep their original transitions.

Collision bounds follow the walls near the ground, excluding roof overhangs
and shadows. The lab covers columns 19–25 and rows 9–12. The museum’s
last two rows block only the three columns of its projecting entrance.
The Name Rater’s tent sits one tile farther south to meet the existing warp.

[gym_doors.py](gym_doors.py) splits the original quad strips of doors 16
(Viridian) and 220 (the other six gym facades) into separate shapes.
They retain their textures and scale. Field member 269 supplies the
two independent nodes. Both leaves rotate around a vertical axis 8 units
behind the original model origin. The attachment moves from Z 23 to 15
to keep the closed door in place. Kenon reads the opening and closing
animations directly from Black’s Pokémon Center door (archive `a/2/2/9`,
member 32, local ID 93) when compiling the maps.
Working copies use light 1 for window materials authored for light 4
(`mado` variants, `nbc_mm01w` and `mt_okl02`). The source ZIP remains unchanged.
IDs 1015, 1280 and 1288 are local variants in the field namespace.

Keep the Pokémon Centers, shops, Celadon’s two-access mansion, Silph’s multiple
entrances, Pokémon Tower and Safari gate. The HGSS radio tower and Pal Park
serve different purposes. Cinnabar’s HGSS map has only the Pokémon Center.
Its gym moved to Seafoam, so there is no corresponding town facade to import.

## Pewter Gym

[Zone 446](../../../maps/plans/pewter-gym.json) uses land 318 (`pewter/318.nsbmd`)
from `a/0/6/5` and texture bank 54 (`pewter/54.nsbtx`) from `a/0/4/4`.
Both files match the supplied archive. During compilation, Kenon adds a
black plane beneath the building to hide the sky beyond the walls.
The entrance and upper platform use levels 1 and 3. The stairs at column 7
on rows 8 and 9 join those levels. The statues, exit mat, guide, trainer and
Brock are separate placements.

## Saffron Gym

[Zone 477](../../../maps/plans/saffron-gym.json) combines land 314 (`saffron/314.nsbmd`),
texture bank 50 (`saffron/50.nsbtx`) and room model 204 (`room/204.nsbmd`).
The model contains the platform, stairs and all 31 pads. Clip 206 (`saffron/206.nsbta`)
from `a/1/0/6` loops over 81 frames on materials `yuka2`, `maruk`, `lambert3` and
`hikari2`. Black loads this clip from the model definition, with one active slot.
All four source files match the supplied archive. At build time Kenon hides
the overhead cables and entrance lintel for Black's camera and adds a black backdrop.

## Elevators

The [four Kanto cabins](../../../mods/kanto/systems/field/elevators.lua) share the HeartGold elevator scene.
All eight elevator headers in HeartGold point to matrix 262, land 372 and
area 44. The source files below come from the supplied Japanese archive.

| Source | Copy | Use |
| --- | --- | --- |
| `a/0/6/5`, 372 | Cabin (`elevator/372.nsbmd`) | Five columns and four rows, south exit at (3, 6) |
| `a/0/4/4`, 44 and 27 | Cabin textures (`elevator/44.nsbtx`), surround (`name-rater/27.nsbtx`) | Floor, walls, glass and rail |
| `a/1/4/8`, 208 | Moving light (`room/208.nsbmd`) | Window and floor reflection, anchored to the map origin |
| `a/1/0/6`, 224 and 225 | Up (`elevator/224.nsbta`), down (`elevator/225.nsbta`) | Two directions of the same texture animation |
| `a/1/4/8`, 63 | Door (`room/63.nsbmd`) | Animated leaves, Kenon ID 53311 |
| `a/1/0/6`, 200 and 201 | Open (`elevator/200.nsbtp`), close (`elevator/201.nsbtp`) | Native door animation groups |

The landing frame uses the `ele_ent` triangles of land 303 (`silph/303.nsbmd`)
and bank 39 (`silph/39.nsbtx`). The Silph lobby already includes the frame.
Kenon binds both directions to room 208. ID 53456 carries the ascent clip
and variant 57345 carries the descent clip. Eidos runs the two clips in
loops offscreen. The script brings the selected surface into view for the
duration of the ride. Its initial phase can differ from HeartGold.

## Silph Co.

[The lobby](../../../maps/plans/saffron-silph-1.json) uses land 303 (`silph/303.nsbmd`)
and the lobby textures from bank 39 (`silph/39.nsbtx`). The two flights span
columns 4 and 18 on rows 11 and 12. The compiler continues the rear wall
textures beneath the side caps for Black's wider camera. Three additional
doors connect to the north, west and east streets. Room 63 (`room/63.nsbmd`)
closes the elevator. Room 177 (`room/177.nsbmd`) carries the rotating emblem
with animation 181 (`silph/181.nsbca`) from `a/1/0/6`. The six chairs use Black model 32774.

## Name Rater’s House

[Zone 499](../../../maps/plans/lavender-name-rater.json) uses land 280 (`name-rater/280.nsbmd`).
The fixed geometry contains the book, both stools, the circular floor motif,
the drapes and the lamp pedestals. Bank 42 (`name-rater/42.nsbtx`) supplies the
room textures and bank 27 (`name-rater/27.nsbtx`) the black surround. The
floor uses palette `bike_02`. Room 150 (`room/150.nsbmd`) carries both lamps
and the shadows with the nine-frame clip 88 (`name-rater/88.nsbta`).
Room 91 (`room/91.nsbmd`) supports the book and room 1 (`room/1.nsbmd`)
marks the exit.

## Cycling Road

[Route 17](../../../maps/docs/route-17.md) uses the original `cl_stbg` arch from field member 303 (Kenon ID 49455). Its working copy (`field/303.nsbmd`) is byte-identical to `field/303_cl_stbg.nsbmd` in the supplied archive. Land members 177–179 place 26 arches three tiles apart. The plan keeps their spacing and draws each at ground level above a five-tile passage. The railing and supports supply the collision at either side.

## Interiors

Room models use 0xD000 plus the member number of a/1/4/8. The working
copies are unchanged NSBMD files with embedded textures. The compiler
moves their textures to the shared field bank and pairs bare palette names
with their texture names. It reserves the published local IDs of Link Room
models. A new chair in a house must not renumber the stairs upstairs in a
Pokémon Center.

The [indoor sheets](../../../kenon/core/src/bin/kenon-map/hgss/room/README.md)
supply floors, walls and rugs. HGSS motifs follow the existing collision
grid. The League keeps its emblem floors. Cerulean retains its animated
pool. Black models still provide chairs, interactive stairs, doors, some counters
and supports for scripted objects. Pokémon Center ground floors and their
communication rooms retain Black assets.

Run `python3 -m unittest maps.tests.test_hgss_rooms` to verify the working
models against the source archive and check the Center connections.

## Celadon Gym

[Zone 576](../../../maps/plans/celadon-gym.json) stacks HeartGold lands
316 (`celadon/316.nsbmd`) and 374 (`celadon/374.nsbmd`) from north to south.
Both use bank 52 (`celadon/52.nsbtx`). Room model 202 (`room/202.nsbmd`)
spans both blocks and uses clip 199 (`celadon/199.nsbta`) from `a/1/0/6`.
The walkable floor is at level 1. The central steps rise to level 2.

## Route 22

The League checkpoint uses field 42 (`kn_gate`, Kenon 49194) and its
two-panel door 151 (`kn_door2`). Both files are unchanged copies from
`a/0/4/0`. The door attaches at [0, 2, 65] in model units, just in front
of the recessed entrance. Clips 100 and 101 from `a/1/0/6` animate both panels. The warp to zone 749 handles the transition.

## Vermilion Gym

HeartGold matrix 255 uses land member 313. The two electric fences sit at
(6.5, 1, 10.25) and (6.5, 1, 8.25). The [gym plan](../../../maps/plans/vermilion-gym.json)
retains those pivots and the three collision tiles of each row. The
[switch script](../../../mods/kanto/zones/vermilion/vermilion.lua) hides a disconnected fence
and restores it on a reset. The original archive supplies each 120-frame
texture transform, pattern and joint animation from `a/1/0/6`.

| Room member | Kenon ID | Animation members | Gate |
| --- | --- | --- | --- |
| 199 (`room/199.nsbmd`) | 53447 | 192 (`vermilion/192.nsbta`), 193 (`vermilion/193.nsbtp`), 194 (`vermilion/194.nsbca`) | South |
| 200 (`room/200.nsbmd`) | 53448 | 195 (`vermilion/195.nsbta`), 196 (`vermilion/196.nsbtp`), 197 (`vermilion/197.nsbca`) | North |

## Security doors

The [sliding gate controller](../../../mods/kanto/systems/field/sliding_gate.lua) moves the original room models from HeartGold archive `a/1/4/8`. At Silph Co., member 108 (`door_pc01`) provides the blue panels and 135 (`card_key01`) the reader. Cinnabar Gym uses 109 (`door_wi01`) for the yellow panel and 136 (`pc03`) for the quiz terminal. Each side corridor uses one front-facing shutter that slides north into the wall. Its reader is on the wall one tile east of the shutter. The plans leave the tiles passable so the saved lock state can control collisions. Victory Road uses the same controller with Black’s steel door 40985.
