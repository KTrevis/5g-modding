# Black Field Sprites

[General inventory](README.md) · [799 field codes](bw.csv) · [Assignments of mod](maps-bw.csv) · [HGSS equivalents](hgss.md)

**The 151 species of Kanto have a field representation in Black.** Human characters have different coverage. Trainer classes recognize many trades, but several characters share the same Gen I sprite. A combat class is not enough to identify a character on the map.

## Verified coverage

- Local extraction of English Pokémon Black, code `IRBO`. The White data was not checked.
- The 799 records are divided into 759 2D sprite codes, 10 3D model codes and 30 codes without direct drawing. Several codes share a single file. The 764 members of the resource archive are referenced.
- Codes 0 to 222 include humans, objects and certain Pokémon. Codes 4096 to 4661 cover the first 493 species and their variants. Codes 8192 to 8201 refer to six 3D models. The 16 codes 162 to 177 are event variables. Do not consider the 30 entries without a drawing as free.
- Black's 428 event files report 2,257 locations. Kanto's 397 compiled zones contain 223 placements across 58 zones. These accounts include objects and conditional characters. They exclude Lua's dynamic creations.
- The six modifications to the field table are Lt. Surge (145, member 764), Brock (146, member 765), Misty (194, member 766), the bike (196, member 767), Blue (202, member 768) and Oak (203, member 769). The six textures are present in the mod. The [compiler](../../kenon/core/src/bin/kenon-map/packs.rs) built them from the sprite sheets.

## Verification of codes already used

| Code | Kanto placements | Sprite identification | Check |
| ---: | ---: | --- | --- |
| 35 | 9 | Green hat breeder | Reused in the lab and arenas. |
| 48 | 37 | Backpacker with blue bag | Black's Hiker is 64. |
| 70 | 18 | Deliverer | Pokémon Center. |
| 73 | 5 | Scientist  | Check the role of the NPC before reusing this code. |
| 77 | 36 | Salesman with blue apron | Two counters per Centre. |
| 78 | 18 | Nurse of Centre | Distinct from trainer code 51. |
| 79, 81, 82 | 18 each | Hostess and staff of network services | Centers floors. |
| 147 | 11 | Mother of Black's hero | Placed in the player and reused elsewhere. |
| 145 | 1 | Lt. Surge (mod) | [Vermilion Gym](../../maps/plans/vermilion-gym.json). |
| 194 | 1 | Misty of mod | [Cerulean City Gym](../../maps/plans/cerulean-gym.json). |
| 196 | 10 | Mod bike | Animated object like an actor. |
| 200, 201 | 1 each | Red and blue frames | On the furniture of [laboratory](../../maps/plans/oaks-lab.json). |
| 202, 203 | 1, 2 | Blue and Oak of the mod | Oak is also created by the [Introduction script](../../mods/kanto/intro.lua). |

## Correspondence of the 66 sprites placed in Red and Blue

Read [Gen I placement](gen1.csv) before choosing an equivalent. For example, `SPRITE_HIKER` also refers to karatekas. Cases named Brock, Misty, Lt. Surge, Erika, Sabrina and Blaine require a decision per character. Their source sprite may also designate an extra.

- **mod** indicates a use already found. It does not guarantee resemblance.
- **class** indicates a profession or archetype intersected with Black coach data. **service** refers to a role or object in the field.
- **species** identifies visible Pokémon, with a reserve on posture and accessories.
- **analogy** indicates partial resemblance. **absent** indicates that no sufficiently precise equivalent was identified among Black's field sprites.
- The ranking is about the family of sprites. A candidate is not automatically suitable for all his placements.

| Sprite Gen I | Investments | Candidate field codes | Reason | Range |
| --- | ---: | --- | --- | --- |
| `SPRITE_RED` | 2 | 1 | analogy | Adversary of the Colosseum and the Troc Centre. Black's hero remains distinct from Red. |
| `SPRITE_BLUE` | 8 | 202 | mod | The loaded sprite comes from the mod. |
| `SPRITE_OAK` | 5 | 203 | mod | Professor of the laboratory and guide of the introduction. |
| `SPRITE_YOUNGSTER` | 51 | 11 | class | For a younger child, see 153. |
| `SPRITE_MONSTER` | 15 | 4126, 4129, 4130, 4149, 4151, 4159, 4163, 4164, 4176, 4177, 4201, 4212, 4247 | Species | Identify the Pokémon with the scene. Bill transformed and the copier's plush require a separate choice. |
| `SPRITE_COOLTRAINER_F` | 55 | 31, 15, 16 | class | 31 for Ace Trainer, 15 for Lass, 16 for a schoolgirl. Check the Jr. Trainers. |
| `SPRITE_COOLTRAINER_M` | 44 | 30, 12, 40 | class | 30 for Ace Trainer, 12 for a schoolboy, 40 for a swimmer in the water. Do not reveal the Rocket in disguise. |
| `SPRITE_LITTLE_GIRL` | 11 | 154, 9 | analogy | Child or girl with duvets. |
| `SPRITE_BIRD` | 10 | 4112, 4114, 4117, 4118, 4181, 4241, 4242, 4243 | Species | Distinguish birds by species and toys from the Copier. |
| `SPRITE_MIDDLE_AGED_MAN` | 12 | 24, 25 | analogy | Adult men, neither of them identifies Blaine. |
| `SPRITE_GAMBLER` | 20 | 44, 25 | analogy | Costume or ordinary man. Do not cover the lying pose. |
| `SPRITE_SUPER_NERD` | 50 | 12, 73 | analogy | Academic or scientific. Exclude Brock and Bill from default choice. |
| `SPRITE_GIRL` | 17 | 15, 14 | analogy | Young girl, treat Sabrina separately. |
| `SPRITE_HIKER` | 26 | 64, 46 | class | 64 for Hiker, 46 for Black Belt. 48 is Backpacker. |
| `SPRITE_BEAUTY` | 16 | 22, 17 | analogy | Young blonde woman or in a white dress. |
| `SPRITE_GENTLEMAN` | 24 | 44 | class | Gentleman in suit and hat. |
| `SPRITE_DAISY` | 2 | 17 | analogy | Don't confirm Daisy's identity. |
| `SPRITE_BIKER` | 23 | 62, 61 | class | 62 for the biker, 61 for the bald rogue. No visible motorcycle. |
| `SPRITE_SAILOR` | 16 | — | absent | No confirmed sailor. 57 is a baseball player. |
| `SPRITE_COOK` | 8 | 66, 65 | analogy | Baker or woman in apron. No confirmed male cook. |
| `SPRITE_BIKE_SHOP_CLERK` | 2 | 77 | service | The second placement is an employee of the Silph. |
| `SPRITE_MR_FUJI` | 2 | 28, 69 | analogy | Old man bald or graying. Keep a separate identity. |
| `SPRITE_GIOVANNI` | 3 | — | absent | No confirmed native identity. |
| `SPRITE_ROCKET` | 51 | — | absent | 98 and 99 are members of Team Plasma. |
| `SPRITE_CHANNELER` | 19 | 184 | analogy | Medium in purple, no ritual outfit. |
| `SPRITE_WAITER` | 2 | 42 | class | Server. |
| `SPRITE_SILPH_WORKER_F` | 9 | 53 | class | Office clerk, exclude Erika. |
| `SPRITE_MIDDLE_AGED_WOMAN` | 6 | 26 | analogy | Adult woman in purple. |
| `SPRITE_BRUNETTE_GIRL` | 9 | 14, 15 | analogy | Daughter with brown hair, excluding Misty. |
| `SPRITE_LANCE` | 1 | — | absent | No confirmed native identity. |
| `SPRITE_SCIENTIST` | 33 | 73, 74 | class | Scientist in blouse according to the character. |
| `SPRITE_ROCKER` | 13 | 205, 56 | analogy | Not covering Lt. Surge, not the juggler, not the tamer. |
| `SPRITE_SWIMMER` | 25 | 40, 41 | class | Submerged swimmers. Check the class for Beauty and Jr. Trainer. |
| `SPRITE_SAFARI_ZONE_WORKER` | 6 | 68, 36 | analogy | Green uniform or Ranger. |
| `SPRITE_GYM_GUIDE` | 10 | 24, 52 | analogy | Adult or employee in suit. No dedicated guide confirmed. |
| `SPRITE_GRAMPS` | 8 | 28, 69 | analogy | Old man bald or graying. |
| `SPRITE_CLERK` | 18 | 77 | service | Salesman of the integrated shop at the Centre. |
| `SPRITE_FISHING_GURU` | 10 | 63 | analogy | Fisherman for cane donors. Distinguish other jobs, including Mr. Psychic. |
| `SPRITE_GRANNY` | 3 | 29, 45 | analogy | Old woman in purple or elegant lady. |
| `SPRITE_NURSE` | 13 | 78 | service | Welcome to the Centre. 51 represents a traveling trainer. |
| `SPRITE_LINK_RECEPTIONIST` | 16 | 79, 82 | service | Centre's network services counters. |
| `SPRITE_SILPH_PRESIDENT` | 2 | 187, 44 | analogy | Old man in tie or gentleman. The Name Rater uses the same source appearance. |
| `SPRITE_SILPH_WORKER_M` | 13 | 52 | class | Office clerk. |
| `SPRITE_WARDEN` | 1 | 69 | analogy | Male aged in green. No specific outfit confirmed. |
| `SPRITE_CAPTAIN` | 1 | 71 | analogy | Uniform with cap. 71 is a pilot. |
| `SPRITE_FISHER` | 18 | 63 | class | Fisherman. |
| `SPRITE_KOGA` | 1 | — | absent | The 182 is a masked ninja of Gen V. |
| `SPRITE_GUARD` | 17 | 72, 68 | class | Policeman or guard in green uniform. |
| `SPRITE_MOM` | 1 | 147 | mod | Mother already placed in zone 430. Appearance of the character of Black. |
| `SPRITE_BALDING_GUY` | 4 | 25, 28 | analogy | Adult bald or elderly artist. |
| `SPRITE_LITTLE_BOY` | 4 | 8, 153 | analogy | Little boy. |
| `SPRITE_GAMEBOY_KID` | 4 | 10, 12 | analogy | Boy in blue or school. Console not confirmed. |
| `SPRITE_FAIRY` | 7 | 4121, 4132, 4136, 4137, 4210 | Species | Choose by species. The copier's plush remains to be checked. |
| `SPRITE_AGATHA` | 1 | — | absent | No confirmed native identity. |
| `SPRITE_BRUNO` | 1 | — | absent | 46 is a generic karateka. |
| `SPRITE_LORELEI` | 1 | — | absent | No confirmed native identity. |
| `SPRITE_SEEL` | 2 | 4183, 4228 | Species | Seel at the Fan Club, Lapras in Fuchsia City. |
| `SPRITE_POKE_BALL` | 119 | 110, 210, 4197, 4198 | service | 110 or 210 for a Ball on the ground. Keep the costume of the meetings. Distinguish the Voltorb exposed. |
| `SPRITE_FOSSIL` | 3 | — | absent | Model 8198 is a dragon bone, not a fossil identification. |
| `SPRITE_BOULDER` | 25 | 8195, 8197, 206 | analogy | Two 3D models and a 2D rock. Scale, grip and movement to check. |
| `SPRITE_PAPER` | 2 | 200, 201 | analogy | Rectangular frames with text. A single letter is different. |
| `SPRITE_POKEDEX` | 8 | 200, 201 | mod | The objects in the lab plan are frames. Neither the Pokédex nor the map nor the journal are graphically confirmed. |
| `SPRITE_CLIPBOARD` | 5 | 200, 201 | analogy | Frames for posters or reports. No clamps confirmed. |
| `SPRITE_SNORLAX` | 2 | 4240 | Species | No lying down confirmed to block the road. |
| `SPRITE_OLD_AMBER` | 1 | — | absent | No dedicated samples confirmed. |
| `SPRITE_GAMBLER_ASLEEP` | 1 | — | absent | There's no confirmed old man lying there. |

## Reading and catalogue limits

- In [bw.csv](bw.csv), the primary key `code_bw` is decimal. `index_table` is the internal index of the file. `member_bw` and `mod_member` identify native resources and mod additions. Dimensions, texture number and animation describe the native version. `objects_bw` and `objects_kanto` count static occurrences.
- Split `sprite_1g` on `|` to join the column `sprite` of [gen1.csv](gen1.csv). An empty tile indicates the absence of a proposal. Cases without a candidate remain in the table above. `zones_kanto` list the separate areas.
- `name_source` distinguishes work visual labels, coaching classes, model names and Pokédex. Visual names are derived from an inspection of local textures. They do not constitute an official nomenclature. Identifiers, files and meters have been read directly in the archives. No rendering tests have been performed in this inventory.
- For codes 4096 to 4661, `national` follows the order of the species visually identified. `variant` is the rank in the group from 1. It does not guarantee sex or engine shape index. For species 1 to 151, the first code is `4095 + n + (n > 3) + (n > 25)`, counting each condition true for 1. Venusaur and Pikachu each have a second variant. 111 also offers a separate Pikachu. Snorlax is 4240, Articuno 4241, Zapdos 4242, Moltres 4243 and Mewtwo 4247.
- The control covers field resources. The [combat portraits](battles.md), the decorations and the objects of the inventory follow separate tables.

## Reproducing measures on local data

1. Read member 0 of `a/0/4/8`. After the four bytes counter, browse the 28 bytes records. Check the indices with [FLDMMDL_ObjCodeToTableIndex](../../aletheia/src/game/arm9/fldmmdl_save.c). For types 1 and 2, read the member of `a/0/4/9` at offset 16. Distinguish the BTX0 textures from the BMD0 models.
2. Read the 36 bytes recordings from `8 + 20 × scenery count` in each `a/1/2/5` member. Count the code on offset 2. For regular trainers, cross the event with `a/0/9/2` as in [bmap_npc.c](../../eidos/engine/world/bmap_npc.c). `classe_observee` contains the classes and their frequencies for each code. This column does not include the manual assignments of this file.
3. Read the English names of species and classes in banks 70 and 191 of `a/0/0/2`. Control silhouettes and variants in native textures. Compare tables with [mod](../../mods/kanto/a/0/4/8/0) and its zone files. The catalog does not contain any image or binary data of the game.
