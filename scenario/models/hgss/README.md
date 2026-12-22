# HeartGold 3D models

Source: the Japanese HeartGold archive supplied for this project. The export covers the supplied game only. No SoulSilver ROM was used.

[models.tsv](models.tsv) maps 2,226 source references to 1,641 distinct NSBMD files in [heartgold-jp.zip](heartgold-jp.zip). Search by internal name or by archive and member number. Identical files share one ZIP entry. The ZIP also contains the original separate Nitro textures and animations. Its index.json records the source, member and byte offset for each resource. A member can contain several resources.

| Folder | Source | Contents |
| --- | --- | --- |
| field | a/0/4/0 | Exterior buildings and props |
| room | a/1/4/8 | Interior props |
| land | a/0/6/5 | Map geometry |
| a, data | Other archives and files | Other models, animations and textures |

Models with an embedded TEX0 block carry their own textures. Separate texture sets and animations remain in their source groups. This archive is a reference library. Kenon only loads the working copies in [field](field) registered in the map compiler.

## Viridian City

HeartGold land member 118 places the four facades and seven streetlights. The Kenon plan uses 0xC000 plus the field member number. The compiler extracts the textures into the shared building pack and assigns local IDs to the models and doors.

| Member | Kenon ID | Role | Adaptation in the working copy |
| --- | --- | --- | --- |
| 315 | 49467 | East house | Facade with door 94 |
| 316 | 49468 | North house | Windows moved apart for a central door 94 |
| 317 | 49469 | Trainers’ School | 62.5% scale, rear flowers moved 64 source units toward the building |
| 318 | 49470 | Gym | 150% scale with door 16 |
| 329 | 49481 | Streetlight | Original model, placed three tiles above ground to match its high origin |
| 94 | 49246 | House door | Shared by both houses |
| 16 | 49168 | Gym door | 150% scale |

The seven streetlights follow the current street layout. Two pairs flank the west road. Three lights line the east side near the gym, the junction and the flower bed. Each pole blocks one grass tile. The original halo stays visible day and night.

The two houses and the school use the facade lighting for the `mado` material (light mask 1, ambient 0x7FFF). The original mask 4 with zero ambient rendered black panes in Black. The `h_mado` reflection texture and the archived models are unchanged.

The attached doors are static. The existing Black warps handle traversal. The Pokémon Center, interiors and building collision rectangles keep their original definitions. The former gym remains in the shared pack to preserve slot numbers and palette ordering elsewhere. Only the HeartGold gym appears on the map.

## Kanto towns

The following field members use original HeartGold placements from land members
126, 133–136, 141–144, 156, 170–173, 184–185, 192–194 and 201 as references.
Except in Saffron, the plans keep their Black collision rectangles and warp tiles. Each number in
the door column identifies an attached model. Offsets in map units are in
`Buildings::add_hgss`. Doors scale with the building. A dash means no child.

| Town | Facade members | Door members | Adaptation |
| --- | --- | --- | --- |
| Pallet | 313 houses, 314 lab | 310, 311 | Both houses use Red’s exterior as placed in land 201. Houses at 75%. |
| Pewter | 292 houses, 293 museum, 294 gym | 301, —, 220 | Museum annex front advanced 32 units, ridge advanced 16. The annex has its own 301 placement on the original collision rectangle. |
| Cerulean | 276 houses, 277 closed houses, 278 bikes, 284 gym | 286, —, 15, 220 | Native scale. |
| Vermilion | 215 houses, 216 closed houses, 217 fan club, 219 gym | 221, —, 225, 220 | Native scale. |
| Lavender | 87 Name Rater, 280 houses, 1280 east house | —, 288, 1288 | 1280 and 1288 are 75% copies of 280 and 288 to clear the cliff. |
| Celadon | 237 and 238 closed buildings, 240 prizes, 241 casino, 243 restaurant, 245 gym | —, —, 24, 1015, 133, 220 | Prizes at 62.5%, casino at 87.5%, restaurant at 75%. 1015 is the casino copy of 15. |
| Saffron | 250 gym, 251 houses, 252–254 towers, 255 dojo, 256 station, 257 Silph, 258 Copycat | 220, 259, —, —, 260, 261, 259 | Native scale. Land members 133–136 supply the new street grid. Signs use 29, 31 and 33. Lamps use 330. Only the south entrance to Silph has a visible door. |
| Fuchsia | 297 houses, 299 office and warden, 300 gym | 307, 306, 220 | Houses and offices at 75% to preserve rear access. |

Door 220 has the original gym door geometry. Viridian keeps its enlarged member
16. Working copies use light 1 for window materials authored for light 4
(`mado` variants, `nbc_mm01w` and `mt_okl02`). The source ZIP remains unchanged.
IDs 1015, 1280 and 1288 are local variants in the field namespace.

Keep the Pokémon Centers, shops, Celadon’s two-access mansion, Silph’s multiple
entrances, Pokémon Tower and Safari gate. The HGSS radio tower and Pal Park
serve different purposes. Cinnabar’s HGSS map has only the Pokémon Center.
Its gym moved to Seafoam, so there is no corresponding town facade to import.

## Cycling Road

[Route 17](../../../maps/docs/route-17.md) uses the original `cl_stbg` arch from field member 303 (Kenon ID 49455). Its [working copy](field/303.nsbmd) is byte-identical to `field/303_cl_stbg.nsbmd` in the supplied archive. Land members 177–179 place 26 arches three tiles apart. The plan keeps their spacing and draws each at ground level above a five-tile passage. The railing and supports supply the collision at either side.
