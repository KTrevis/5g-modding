# Red and Blue Field Sprites

The [918 investments](gen1.csv) uses **66 graphics** out of 208 of the [223 maps](../maps/README.md). The other 15 maps do not report `object_event`. The statement includes the liaison rooms, masked variants and the two actors of [unused copy of the underground](../maps/UndergroundPathRoute7Copy.md). It measures the statements, without assuming that all appear in a part.

| Field appearance | Graphics | Investments |
| --- | ---: | ---: |
| Human, including the two liaison opponents and the old man lying down | 54 | 719 |
| Pokémon (`MONSTER`, `BIRD`, `FAIRY`, `SEEL`, `SNORLAX`) | 5 | 36 |
| Object or element of the decoration | 7 | 163 |
| **Total**|**66**|**918** |

This ranking follows the appearance. Dolls have Pokémon graphics and several Pokémon look like Poké Balls.

## Read the statement

- The `map` + `object_id` pair locates an entry. The Gen I ordinal starts at 1. `actor` is its exported constant, unique in this revision. To identify a role in another generation, use the character and location. Local identifiers change.
- `sprite` and `sprite_id` give the Gen I constant and its decimal value. `graphic` gives the graphical pointer. For [HGSS correspondence](hgss.md), check the role exceptions before resuming a generic match.
- `x` and `y` are the local coordinates prior to compilation. `movement` and `facing` indicate the initial behavior or movement axis. The 820 entries `STAY` can move per script. The other 98 declare `WALK`.
- `toggle_initial` takes the [visibility table][toggle]. It contains 194 states `ON` and 32 states `OFF` associated with the placements. The 692 empty cells indicate an absence in the table. The symbol `SILPHCO7F_UNUSED` does not correspond to any placement and remains excluded.
- `text`, `argument1` and `argument2` take the parameters of [macro][macro]. The first optional argument may refer to an object, a class `OPP_*` or a species. The second may designate a team or a level. The script may also launch a fight without these arguments. See [combat portraits]](battles.md).
- `source_line` refers to the line in file `data/maps/objects/<map>.asm` in [reference revision][objects]. Card maps follow the same name, for example [OaksLab](../maps/OaksLab.md).

## Appearance inventory

The [constants][ids] reserve zero at `SPRITE_NONE`. Of the following 72 indices, six are unused aliases. The [table of graphics][gfx] reuses the pointers of `SCIENTIST`, `GUARD`, `GAMEBOY_KID`, `OLD_AMBER` and twice that of `GAMBLER_ASLEEP`. The other 66 indices each have at least one placement. From ID 61, the table describes a fixed image. However, a rock can change tile.

| ID | Sprite | Investments | Maps | Roles and uses to be distinguished |
| ---: | --- | ---: | ---: | --- |
| 1 | `SPRITE_RED` | 2 | 2 | Liaising opponent in Colosseum and TradeCenter. The player will load separately. |
| 2 | `SPRITE_BLUE` | 8 | 7 | Rival. Two placements on Route 22, one in each of the other six maps. |
| 3 | `SPRITE_OAK` | 5 | 4 | Professor Oak. Two positions in the lab, plus Pallet Town, Master's Hall and Hall of Fame. |
| 4 | `SPRITE_YOUNGSTER` | 51 | 27 | Boys, Scouts and Mediums. |
| 5 | `SPRITE_MONSTER` | 15 | 12 | Bill transformed, Mewtwo, various species and a doll at the Copier. |
| 6 | `SPRITE_COOLTRAINER_F` | 55 | 29 | Dressers of several classes and inhabitants. |
| 7 | `SPRITE_COOLTRAINER_M` | 44 | 26 | Includes Recruiter Rocket of Route 24. |
| 8 | `SPRITE_LITTLE_GIRL` | 11 | 11 | Girls. |
| 9 | `SPRITE_BIRD` | 10 | 9 | Birds, including the three legendary, and doll at the Copier's. |
| 10 | `SPRITE_MIDDLE_AGED_MAN` | 12 | 12 | Blaine on Cinnabar Island and various inhabitants. |
| 11 | `SPRITE_GAMBLER` | 20 | 14 | Bill's grandfather, old man from Viridian City standing and players. |
| 12 | `SPRITE_SUPER_NERD` | 50 | 32 | Brock in Pewter City, two positions by Human Game Freak Writer Bill and many trainers. |
| 13 | `SPRITE_GIRL` | 17 | 16 | Sabrina in Saffron City, girl in the lab and other residents. |
| 14 | `SPRITE_HIKER` | 26 | 11 | Master of the Dojo and his four students, mountain. |
| 15 | `SPRITE_BEAUTY` | 16 | 11 | Dressers and inhabitants. |
| 16 | `SPRITE_GENTLEMAN` | 24 | 18 | Pension manager, president of the Fan Club and other men. |
| 17 | `SPRITE_DAISY` | 2 | 1 | Sister of the rival sitting and moving in the same house. |
| 18 | `SPRITE_BIKER` | 23 | 5 | Motos and loons. |
| 19 | `SPRITE_SAILOR` | 16 | 9 | Marins. |
| 20 | `SPRITE_COOK` | 8 | 2 | Seven S.S. Anne cooks and one in Celadon City. |
| 21 | `SPRITE_BIKE_SHOP_CLERK` | 2 | 2 | Game Freak Cycle Seller and Programmer. |
| 22 | `SPRITE_MR_FUJI` | 2 | 2 | Mr. Fuji at home and in the Pokémon Tower. |
| 23 | `SPRITE_GIOVANNI` | 3 | 3 | Same character in the den, the Silph and Viridian City Gym. |
| 24 | `SPRITE_ROCKET` | 51 | 21 | Uniformed members, including uncombated guards. |
| 25 | `SPRITE_CHANNELER` | 19 | 7 | Exorcists. |
| 26 | `SPRITE_WAITER` | 2 | 2 | Staff on the first two floors of the SS Anne. |
| 27 | `SPRITE_SILPH_WORKER_F` | 9 | 8 | Erika, employees and other women. Includes SILPHCO7F_SILPH_WORKER_M4. |
| 28 | `SPRITE_MIDDLE_AGED_WOMAN` | 6 | 6 | Mother of the Copier and other inhabitants. |
| 29 | `SPRITE_BRUNETTE_GIRL` | 9 | 9 | Misty in Cerulean City, Copier and other residents. |
| 30 | `SPRITE_LANCE` | 1 | 1 | Lance. |
| 32 | `SPRITE_SCIENTIST` | 33 | 27 | Oak assistants, lab scientists and opponents. |
| 33 | `SPRITE_ROCKER` | 13 | 7 | Lt. Surge, jugglers and tampers. |
| 34 | `SPRITE_SWIMMER` | 25 | 5 | Swimmers, other aquatic trainers and two Route 23 badge controllers. |
| 35 | `SPRITE_SAFARI_ZONE_WORKER` | 6 | 3 | Staff of the Safari Zone. |
| 36 | `SPRITE_GYM_GUIDE` | 10 | 10 | Gym guides, casino, restaurant and League. |
| 37 | `SPRITE_GRAMPS` | 8 | 6 | Chief of Celadon City and other elderly men. |
| 38 | `SPRITE_CLERK` | 18 | 15 | Sellers, casino counters and Game Freak graphic designer. |
| 39 | `SPRITE_FISHING_GURU` | 10 | 10 | Cane givers, Mr.Psy and several other characters. |
| 40 | `SPRITE_GRANNY` | 3 | 3 | Older women. |
| 41 | `SPRITE_NURSE` | 13 | 13 | Care in the Centre, the League and Silph. |
| 42 | `SPRITE_LINK_RECEPTIONIST` | 16 | 16 | Liaison clubs, reception of the department store, Fan Club, Pokémon Tower and Silph. |
| 43 | `SPRITE_SILPH_PRESIDENT` | 2 | 2 | President of the Silph and nickname specialist. |
| 44 | `SPRITE_SILPH_WORKER_M` | 13 | 9 | Silph employees and game designer at Game Freak. |
| 45 | `SPRITE_WARDEN` | 1 | 1 | Guardian of the Safari Zone at home. |
| 46 | `SPRITE_CAPTAIN` | 1 | 1 | S.S. Anne Captain. |
| 47 | `SPRITE_FISHER` | 18 | 11 | Fishermen, Erik in Fuchsia City and admirer of Pikachu. |
| 48 | `SPRITE_KOGA` | 1 | 1 | Koga. |
| 49 | `SPRITE_GUARD` | 17 | 12 | Land badge controllers, post guards and police officers in Cerulean City. |
| 51 | `SPRITE_MOM` | 1 | 1 | The player's mother. |
| 52 | `SPRITE_BALDING_GUY` | 4 | 4 | Men are out of control. |
| 53 | `SPRITE_LITTLE_BOY` | 4 | 4 | Young boys. |
| 55 | `SPRITE_GAMEBOY_KID` | 4 | 2 | Children with console. |
| 56 | `SPRITE_FAIRY` | 7 | 7 | Six Pokémon including Pikachu and a doll at the Copier. |
| 57 | `SPRITE_AGATHA` | 1 | 1 | Agatha. |
| 58 | `SPRITE_BRUNO` | 1 | 1 | Bruno. |
| 59 | `SPRITE_LORELEI` | 1 | 1 | Lorelei. |
| 60 | `SPRITE_SEEL` | 2 | 2 | Otaria at the Fan Club and Lapras in Fuchsia City. Also used for Surfing. |
| 61 | `SPRITE_POKE_BALL` | 119 | 48 | Objects, gifts, initial selection and Pokémon resembling objects. |
| 62 | `SPRITE_FOSSIL` | 3 | 2 | Two fossils at Mt. Moon and one in Fuchsia City. |
| 63 | `SPRITE_BOULDER` | 25 | 9 | Rocks of the Seafoam Islands, Victory Road and the guard's house. |
| 64 | `SPRITE_PAPER` | 2 | 2 | Letter and paper from the owners of Pidgey. |
| 65 | `SPRITE_POKEDEX` | 8 | 6 | Two Pokédex, Map of the rival's sister, magazine at Mr. Fuji's and four newspapers at the Manoir. |
| 66 | `SPRITE_CLIPBOARD` | 5 | 3 | Silph reports, sign and document from Mt. Moon Centre. |
| 67 | `SPRITE_SNORLAX` | 2 | 2 | Snorlax on Routes 12 and 16. |
| 69 | `SPRITE_OLD_AMBER` | 1 | 1 | Old Amber from the museum. |
| 72 | `SPRITE_GAMBLER_ASLEEP` | 1 | 1 | Old man lying in Viridian City. |

## Relationships that require context

- [Bill](../maps/BillsHouse.md) has three placements. `BILLSHOUSE_BILL_POKEMON` uses `MONSTER`. `BILLSHOUSE_BILL1` and `BILLSHOUSE_BILL2` use `SUPER_NERD`, as [Brock](../maps/PewterGym.md). Two forms and two human positions correspond to the same character.
- [Misty](../maps/CeruleanGym.md) and [Copier](../maps/CopycatsHouse2F.md) use `BRUNETTE_GIRL`. In the Copier, distinguish Doduo from the three dolls. The only symbols `BIRD`, `MONSTER` and `FAIRY` are not enough to identify a species.
- On [Route 24](../maps/Route24.md), `ROUTE24_COOLTRAINER_M1` uses `COOLTRAINER_M` and confronts the player as `OPP_ROCKET` with Team 6. It is added to the 51 placements of the graphics `ROCKET`.
- The 119 appearances `POKE_BALL` include 104 objects, three laboratory choices, two donations to the Dojo, Eevee to Celadon City, Voltorbe to Fuchsia City and eight encounters to the [Central](../maps/PowerPlant.md). The initial appearance masks six Voltorbe and two Electrode.
- [Viridian City](../maps/ViridianCity.md) distinguishes `VIRIDIANCITY_OLD_MAN_SLEEPY` and `VIRIDIANCITY_OLD_MAN`. The old man goes from `GAMBLER_ASLEEP` to `GAMBLER`. His back in the capture tutorial is the [combat engine][back].

## Graphs and graphs

- The mod retains the native Gen V sprites of the player. The references of the Gen I player below are documentary.
- [Movement of player][player] — walks with `RedSprite`, bike with `RedBikeSprite`, Surf with `SeelSprite`. The [graphic list][list] thus contains 67 separate pointers. Only the bike is added to the 66 graphics in the table. Both placements `SPRITE_RED` concern connecting opponents.
- [Fly][fly] — animation reuses `BirdSprite`, also present in [regional map][town]. No additional NPC entries.
- [Prologue][intro] — the player's portraits and two reduction images precede his field representation. The [Hall of Fame][hall] re-uses player views. These images, coach portraits, Pokémon in combat, effects and elements of the decor remain out of the 918 placement count.

[toggle]: https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/data/maps/toggleable_objects.asm
[macro]: https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/macros/scripts/maps.asm#L16-L39
[objects]: https://github.com/pret/pokered/tree/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/data/maps/objects
[ids]: https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/constants/sprite_constants.asm
[gfx]: https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/data/sprites/sprites.asm
[back]: https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/engine/battle/core.asm#L6205-L6210
[player]: https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/home/overworld.asm#L1972-L1985
[list]: https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/gfx/sprites.asm
[fly]: https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/engine/overworld/player_animations.asm
[town]: https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/engine/items/town_map.asm
[intro]: https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/engine/movie/oak_speech/oak_speech.asm
[hall]: https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/engine/movie/hall_of_fame.asm
