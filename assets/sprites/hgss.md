# Field equivalents in HeartGold and SoulSilver

**The eight Gen I Gym Leaders each have a field identity in HGSS.** The same applies to Red, Blue, Oak, Daisy, Red's mother, Human Bill, Bruno and Lance. I did not identify an individual model for Lorelei or Agatha.

The [placement table](hgss.csv) covers all 918 rows of the [Gen I inventory](gen1.csv). The join uses `map` and `object_id` from 1. The 223 maps include 208 maps with at least one placement. The controlled player and his special poses come out of this count.

| Status | Placements | What the match establishes |
| --- | ---: | --- |
| `identity` | 30 | Same named character, sometimes older or in another role. |
| `class` | 582 | Same trade, trainer class or character category. |
| `species` | 33 | Same species. Follower poses and static poses may differ. |
| `object` | 143 | Same field function, Ball or rock. |
| `analogy` | 91 | Proposed replacement. Visual and narrative verification is still required. |
| `no_candidate` | 39 | There is no precise match. The two HGSS columns remain empty. |

The 879 proposals use 92 separate HGSS codes. For 868 placements, field `zone_event` indicates an example of using the code in one of 491 files [HGSS events](https://github.com/pret/pokeheartgold/tree/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/). For the other 11 proposals, only the constant is checked. The witness confirms the use of the code, without ensuring that the holding is suitable for each scene. No graphics were extracted or tested in Gen V.

## Named persons

The HGSS column omits the prefix `SPRITE_`. The decimal number designates a field identifier in the [HGSS constants](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/include/constants/sprites.h). Combat class numbers, positions in the graphic archives and Gen V codes each have their own numbering.

| Character | Sprite Gen I | HGSS | Example HGSS |
| --- | --- | --- | --- |
| Red | `RED` | 211 · `RED` | [419_D41R0108](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/419_D41R0108.json) |
| Blue | `BLUE` | 375 · `GSLEADER16` | [448_T02GYM0101](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/448_T02GYM0101.json) |
| Prof. Oak | `OAK` | 366 · `OOKIDO` | [457_T01R0301](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/457_T01R0301.json) |
| Daisy | `DAISY` | 392 · `NANAMI` | [456_T01R0201](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/456_T01R0201.json) |
| Red's mother | `MOM` | 393 · `REDMAMA` | [455_T01R0101](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/455_T01R0101.json) |
| Human Bill | `SUPER_NERD` | 235 · `MASAKI` | [196_T25R0401](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/196_T25R0401.json) |
| Brock | `SUPER_NERD` | 373 · `GSLEADER14` | [426_T03GYM0101](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/426_T03GYM0101.json) |
| Misty | `BRUNETTE_GIRL` | 370 · `GSLEADER11` | [382_T04GYM0101](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/382_T04GYM0101.json) |
| Lt. Surge | `ROCKER` | 368 · `GSLEADER9` | [322_T06GYM0101](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/322_T06GYM0101.json) |
| Erika | `SILPH_WORKER_F` | 371 · `GSLEADER12` | [352_T07GYM0101](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/352_T07GYM0101.json) |
| Koga | `KOGA` | 361 · `GSBIGFOUR2` | [273_T10R0301](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/273_T10R0301.json) |
| Sabrina | `GIRL` | 369 · `GSLEADER10` | [366_T11GYM0101](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/366_T11GYM0101.json) |
| Blaine | `MIDDLE_AGED_MAN` | 374 · `GSLEADER15` | [412_D11R0106](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/412_D11R0106.json) |
| Giovanni | `GIOVANNI` | 385 · `SAKAKI` | [269_D45R0102](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/269_D45R0102.json) |
| Bruno | `BRUNO` | 362 · `GSBIGFOUR3` | [274_T10R0401](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/274_T10R0401.json) |
| Lance | `LANCE` | 364 · `WATARU` | [276_T10R0601](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/276_T10R0601.json) |

- Red appears in the CSV as the appearance of the connecting opponents. The controlled player retains his Gen V sprites, including on bike and water.
- Blue leads Viridian City's Gym in HGSS. Johto's rival is another character. In Fuchsia City, [Jeannine](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/433_T08GYM0101.json) replaced Koga. [map directory](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/include/constants/maps.h) distinguishes his room from Koga's in the League.
- Giovanni appears in particular in the events of [Route 22](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/024_R22.json) and [Tohjo Falls](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/269_D45R0102.json). The sprite of [grunts](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/170_D26R0102.json) bears code 222. The 51 placements Gen I in uniform remain distinct from the disguised recruiter of [Route 24](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/data/maps/objects/Route24.asm).
- The Copier, the name specialist and Mr. Psy have witnesses in the corresponding places, they use shared silhouettes. Mr. Fuji remains an analogy with the old man of the [House of Remembrance](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/eventdata/zone_event/393_T05R0601.json).
- In [Home of the Copier](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/scripts/CopycatsHouse2F.asm), three dolls use Pokémon silhouettes. At [Central](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/data/maps/objects/PowerPlant.asm), the appearance of Ball deliberately hides encounters. The [Pewter City Nidoran](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/scripts/PewterNidoranHouse.asm) is male.

## Source sprite index

This table groups the lines of the CSV by [Gen I terrain constant](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/constants/sprite_constants.asm). The six unused constants remain visible. The null code `SPRITE_NONE` refers to the absence of sprite. For each family, the HGSS numbers gather all the proposals, including analogies. See the CSV for a choice of role and map.

| ID 1G | Constant without prefix | Placements | Proposed HGSS Codes | No candidate |
| ---: | --- | ---: | --- | ---: |
| 1 | `RED` | 2 | 211 | 0 |
| 2 | `BLUE` | 8 | 375 | 0 |
| 3 | `OAK` | 5 | 366 | 0 |
| 4 | `YOUNGSTER` | 51 | 317, 318, 351 | 0 |
| 5 | `MONSTER` | 15 | 533, 1000, 1001, 1002, 1008, 1010, 1011, 1013, 1014, 1015, 1016, 1022, 1029 | 2 |
| 6 | `COOLTRAINER_F` | 55 | 319, 327, 346 | 0 |
| 7 | `COOLTRAINER_M` | 44 | 323, 324, 342, 345 | 1 |
| 8 | `LITTLE_GIRL` | 11 | 316 | 0 |
| 9 | `BIRD` | 10 | 446, 513, 995, 997, 998, 1024, 1025, 1026 | 1 |
| 10 | `MIDDLE_AGED_MAN` | 12 | 328, 374 | 0 |
| 11 | `GAMBLER` | 20 | 330, 341 | 0 |
| 12 | `SUPER_NERD` | 50 | 40, 218, 235, 322, 323, 338, 373, 377, 378 | 0 |
| 13 | `GIRL` | 17 | 319, 369 | 0 |
| 14 | `HIKER` | 26 | 333, 344 | 0 |
| 15 | `BEAUTY` | 16 | 326 | 0 |
| 16 | `GENTLEMAN` | 24 | 341 | 0 |
| 17 | `DAISY` | 2 | 392 | 0 |
| 18 | `BIKER` | 23 | 229 | 0 |
| 19 | `SAILOR` | 16 | 348 | 0 |
| 20 | `COOK` | 8 | — | 8 |
| 21 | `BIKE_SHOP_CLERK` | 2 | 322, 328 | 0 |
| 22 | `MR_FUJI` | 2 | 330 | 0 |
| 23 | `GIOVANNI` | 3 | 385 | 0 |
| 24 | `ROCKET` | 51 | 222 | 0 |
| 25 | `CHANNELER` | 19 | 219 | 0 |
| 26 | `WAITER` | 2 | 59 | 0 |
| 27 | `SILPH_WORKER_F` | 9 | 371, 427 | 0 |
| 28 | `MIDDLE_AGED_WOMAN` | 6 | 329 | 0 |
| 29 | `BRUNETTE_GIRL` | 9 | 319, 370 | 0 |
| 30 | `LANCE` | 1 | 364 | 0 |
| 31 | `UNUSED_SCIENTIST` | 0 | — | 0 |
| 32 | `SCIENTIST` | 33 | 29 | 0 |
| 33 | `ROCKER` | 13 | 323, 368, 378 | 4 |
| 34 | `SWIMMER` | 25 | 342, 343 | 0 |
| 35 | `SAFARI_ZONE_WORKER` | 6 | 394 | 0 |
| 36 | `GYM_GUIDE` | 10 | 168 | 0 |
| 37 | `GRAMPS` | 8 | 330 | 0 |
| 38 | `CLERK` | 18 | 322, 334 | 0 |
| 39 | `FISHING_GURU` | 10 | 347 | 0 |
| 40 | `GRANNY` | 3 | 331 | 0 |
| 41 | `NURSE` | 13 | 335 | 0 |
| 42 | `LINK_RECEPTIONIST` | 16 | 336, 427 | 0 |
| 43 | `SILPH_PRESIDENT` | 2 | 330, 386 | 0 |
| 44 | `SILPH_WORKER_M` | 13 | 322, 386 | 0 |
| 45 | `WARDEN` | 1 | 330 | 0 |
| 46 | `CAPTAIN` | 1 | 236 | 0 |
| 47 | `FISHER` | 18 | 347 | 0 |
| 48 | `KOGA` | 1 | 361 | 0 |
| 49 | `GUARD` | 17 | 34 | 0 |
| 50 | `UNUSED_GUARD` | 0 | — | 0 |
| 51 | `MOM` | 1 | 393 | 0 |
| 52 | `BALDING_GUY` | 4 | 328 | 0 |
| 53 | `LITTLE_BOY` | 4 | 315 | 0 |
| 54 | `UNUSED_GAMEBOY_KID` | 0 | — | 0 |
| 55 | `GAMEBOY_KID` | 4 | 367 | 0 |
| 56 | `FAIRY` | 7 | 469, 999, 1003, 1004, 1021 | 1 |
| 57 | `AGATHA` | 1 | — | 1 |
| 58 | `BRUNO` | 1 | 362 | 0 |
| 59 | `LORELEI` | 1 | — | 1 |
| 60 | `SEEL` | 2 | 515, 1023 | 0 |
| 61 | `POKE_BALL` | 119 | 87, 529 | 0 |
| 62 | `FOSSIL` | 3 | — | 3 |
| 63 | `BOULDER` | 25 | 84 | 0 |
| 64 | `PAPER` | 2 | — | 2 |
| 65 | `POKEDEX` | 8 | — | 8 |
| 66 | `CLIPBOARD` | 5 | — | 5 |
| 67 | `SNORLAX` | 2 | 395 | 0 |
| 68 | `UNUSED_OLD_AMBER` | 0 | — | 0 |
| 69 | `OLD_AMBER` | 1 | — | 1 |
| 70 | `UNUSED_GAMBLER_ASLEEP_1` | 0 | — | 0 |
| 71 | `UNUSED_GAMBLER_ASLEEP_2` | 0 | — | 0 |
| 72 | `GAMBLER_ASLEEP` | 1 | — | 1 |
