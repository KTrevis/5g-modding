# Shared interactions between maps

[Back to the course](walkthrough.md) · [Sevii and return matches](sevii.md) · [Inventory by map](#inventory-by-map) · [Trade](#exchanges-with-npcs) · [Assistants](#professors-assistants) · [Centres and PCs](#centres-and-pcs) · [Procurement](#purchases-and-sales)

The same window can change text depending on the progress. Conversely, a tile without NPC can open a dialog. The identifiers below allow you to find English variants. All coordinates are Red and Blue maps.

## Common functions of the mod

- [Fixed trainers](../mods/kanto/trainer.lua) — give the position in the matrix and the clear range in front of the trainer. The zero range reserves the fight to the direct dialogue. The [shared trigger](../mods/trainer-kit/trainer.lua) filters the steps in the center of the trainer's axis. Eidos checks the height and obstacles for the native NPCs and the added NPCs. It displays the "!", waits for the end of the animation, pushes the trainer to the next tile and turns the player. The direct dialogue retains its own orientation.
- [Ground objects](../mods/kanto/pickup.lua) — use the same indicator for a visible Poké Ball or a hidden tile. A refusal of the Bag leaves the collection available. The script validates the donation before the dialog. A key already present does not create a second copy. The discovery text remains legible on two screens. In single screen mode, Eidos also displays the object card and its icon. The distribution calls the default jingle 1302 or 1303 for a key.
- [Strength](../mods/kanto/field_moves.lua) — check the HM04, Rainbow Badge and the presence of Strength in a Pokémon team out of egg. Each map retains the thrust direction and effects on the decor. See [Fly's capacity animations and destinations](field-moves.md).

The [captures of objects and strength](../build-atlas/audit/objets/objets-force.mp4)s use demo copies with HM04, badge and strength. Each extract begins with a test placement. The three puzzles and several different collection variants are filmed at normal speed.

## Départs des PNJ dans Kanto

[actors.leave](../mods/kanto/actors.lua) attend la fin de la marche avant de retirer le PNJ. Les trajets vers le bord de l’écran tiennent compte de la perspective. Par exemple, le guide d’Argenta longe la clôture puis remonte au nord avant de reprendre son poste. Pour un escalier ou un téléporteur, le personnage rejoint la dernière case accessible et disparaît pendant un fondu noir ou blanc. Un trajet interrompu déclenche un fondu noir de secours.

[Montage des départs](../build-atlas/kanto-audit/sorties/sorties.mp4) · [Test des transitions](../mods/kanto/tests/actors.lua)

Les captures Eidos utilisent un écran, des copies de sauvegarde et un Mewtwo niveau 100. Le test place le joueur près du PNJ et lance la scène Lua. Les combats se déroulent dans le moteur. Les conversations de reprise pour la clé et les adieux à Jadielle s’enchaînent automatiquement.

| Zone | Enregistrements complets |
| --- | --- |
| [Route 22](route-22.md) | [Premier duel](../build-atlas/kanto-audit/sorties/route22.mp4) · [Dernier duel](../build-atlas/kanto-audit/sorties/route22-final.mp4) |
| [Argenta](pewter.md) | [Guide](../build-atlas/kanto-audit/sorties/argenta.mp4) |
| [Azuria](cerulean.md) | [Blue](../build-atlas/kanto-audit/sorties/azuria-blue.mp4) · [Voleur de la CT28](../build-atlas/kanto-audit/sorties/azuria-vol.mp4) |
| [Océane](ss-anne.md) | [Blue](../build-atlas/kanto-audit/sorties/oceane.mp4) |
| [Repaire Rocket](hideout.md) | [Affiche du casino](../build-atlas/kanto-audit/sorties/casino.mp4) · [Clé](../build-atlas/kanto-audit/sorties/cle.mp4) · [Giovanni](../build-atlas/kanto-audit/sorties/repaire.mp4) |
| [Tour Pokémon](tower-fuji.md) | [Blue](../build-atlas/kanto-audit/sorties/tour-blue.mp4) · [Sbire 1](../build-atlas/kanto-audit/sorties/tour-1.mp4) · [Sbire 2](../build-atlas/kanto-audit/sorties/tour-2.mp4) · [Sbire 3](../build-atlas/kanto-audit/sorties/tour-3.mp4) |
| [Sylphe](silph.md) | [Blue](../build-atlas/kanto-audit/sorties/sylphe-blue.mp4) · [Deux sbires et Giovanni](../build-atlas/kanto-audit/sorties/sylphe.mp4) |
| [Arène de Jadielle](viridian-gym.md) | [Giovanni](../build-atlas/kanto-audit/sorties/jadielle.mp4) |

## Movements of characters

- [Kenon](../kenon/docs/lua-people.md) records a list of characters in [kenon_npcs.lua](../mods/kanto/kenon_npcs.lua). The [loading](../mods/kanto/editor_actors.lua) connects trainers to the duels system and residents to the management of dialogues. The characters whose presence depends on a quest remain in their scripts.
- [Self-moving](../mods/kanto/ambient.lua) offers the modes `still`, `turn`, `horizontal`, `vertical` and `wander`. The radius is one to four tiles on each axis. The engine checks each step. The character waits when the player is next or when a scene is running.
- For a scene, use `Q.walk(actor, steps, timeout)`. For a simultaneous walk, launch the character sequence, move the player and then call `Q.waitForWalk(actor, timeout)`. These functions block the directions while waiting and return the result, the cause of a possible failure and the last known position. An overrun of the delay suspends the journey. See [the SDK guide](../eidos/docs/lua-quests.md).
- The [load tests](../mods/kanto/tests/editor_actors.lua)s check the radius, the stop at contact, the recovery, the fourth capacity, the victory after reloading and the journeys interrupted.

## Checks in Eidos

- [chapitrated mounting](../build-atlas/vague-tech/kanto.mp4) shows the laboratory, Route 1, the forest, presentation of an object, two Route 3 duels, a coach created in Kenon, Bill's cabins and field capabilities.
- The [complete scenes of movement](../build-atlas/vague-tech/terrain/cinematiques.mp4) also include the distribution of the parcel, the rival's encounters, the choice of the fossil, the passage of Vermilion, the departure of the Rocket guard and the Master's escort. The captures use a copy of the demo backup. The placements and the quest stages are prepared separately. The fighting in this series uses a Mewtwo level 90. The Master's journey begins after his defeat.
- The catches are silent and at normal speed. [pick-up on two screens](../build-atlas/vague-tech/terrain/item.mp4) shows the top screen. [additional capacity controls](../build-atlas/vague-tech/cs/verifications.mp4) includes Fly's arrivals.

## Replies during fighting

The regular trainers receive a [temporary native record](../mods/trainer-kit/README.md) at the first duel. The name, class, team, AI and winning multiplier are available at the time of the introduction. Eidos adds in memory the data from archives `a/0/9/0` to `a/0/9/3` and the lines and names of banks 189 and 190. The number depends on the order of the meetings and remains local to the session. Only the Lua key stable of the trainer keeps his victory. Black provides 616 lines. Eido's accepts the new maps up to 1299.

- The team contains from one to six tables `{species, level, ability, move1, move2, move3, move4}`. The last three moves are optional. The [Trainer Kit](../mods/trainer-kit/trainer.lua) applies the exact talent by `battle.trainer_mon`.
- By default, the class determines the usual values of Black. Options `ai` (0 to 7) and `moneyRate` (0 to 255) make it possible to adjust them. The [base calculation](../aletheia/src/game/ov093/btl_calc.c) multiplies the rate and level of the last Pokémon by four. Calvin thus returns 224 for its Piafabec level 14.
- Replica `defeat` appears when the trainer is defeated, then `after` in the following interactions. In the absence of `defeat`, the engine uses `after`. Scenes that manage their own suite can only provide an identifier. They receive a neutral line in combat.
- The winning, champions and league-scened duels retain their dedicated introductions. The old versions of Eidos without `DefineTrainer` still use the six regular backup maps, selected by team size.

The [bank 189](../mods/kanto/a/0/0/2/189.msg) replaces defeat messages (type 1) and interventions during the fight (types 17, 19 and 20). The numbers on the left are the indices of the recordings in member 0 of `a/0/9/0`, according to [Kenon format](../kenon/core/src/trainer_text.rs). To add a native coach, check also [blue.lua](../mods/kanto/blue.lua) and [maitre.lua](../mods/kanto/champion.lua), then update [cover control](../eidos/tests/kanto_pilot.py).

## Read the interactions of the decor

In `engine/overworld/hidden_events.asm`, `CheckForHiddenEvent` looks for the map and then the **tile ahead of the player**. The `data/events/hidden_events.asm` macros read in the order x, y. Their fourth argument changes meaning according to the routine. A direction inscribed in the table is not enough to impose a direction.

| Interaction | Condition and variant | Gen I file |
| --- | --- | --- |
| Laboratory posters | Left, [`_PushStartText`](maps/text_2.md#pushstarttext). To the right, [`_SaveOptionText`](maps/text_2.md#saveoptiontext) for 0 or 1 species obtained, then [`_StrengthsAndWeaknessesText`](maps/text_2.md#strengthsandweaknessestext) From 2. | `engine/events/hidden_events/oaks_lab_posters.asm` |
| Laboratory email | The two tiles in the office refer to [`_OakLabEmailText`](maps/text_2.md#oaklabemailtext) looking up. | `engine/events/hidden_events/oaks_lab_email.asm` |
| Viridian City Book | The first three texts propose to continue via [`_TurnPageText`](maps/text_2.md#turnpagetext). If the player continues, texts 4 and 5 follow. In Celadon City, the notebook returns directly to [`TMNotebookText`](maps/text_2.md#tmnotebooktext). | `engine/events/hidden_events/school_notebooks.asm` |
| Table | `ViridianSchoolBlackboard` offers five status alterations. In Celedon City, the same entry routine receives `LinkCableHelp` and opens the connection help. | `engine/events/hidden_events/school_blackboard.asm` |
| Statues of the Gyms | Look up. `data/maps/badge_maps.asm` applied to `wBeatGymFlags` select [`_GymStatueText1`](maps/text_2.md#gymstatuetext1) prior to victory or [`_GymStatueText2`](maps/text_2.md#gymstatuetext2) Then. | `engine/events/hidden_events/gym_statues.asm` |
| Benches | `PrintBenchGuyText` search map and direction in `data/events/bench_guys.asm`. This second table awaits a look to the left. A wrong direction can unalign reading in Gen I. | `engine/events/hidden_events/bench_guys.asm` |
| Left twins, Route 15 | Look up. [`_Route15UpstairsBinocularsText`](maps/text_2.md#route15upstairsbinocularstext), the game emits the scream and displays the image of Articuno. | `engine/events/hidden_events/route_15_binoculars.asm` |
| Waste containers [Vermilion](vermilion.md) | The 15 indices range from 0 to 14. `EVENT_1ST_LOCK_OPENED` and `EVENT_2ND_LOCK_OPENED`. Check an error between the two successes. | `engine/events/hidden_events/vermilion_gym_trash.asm` |
| Quiz of [Cinnabar Island](cinnabar-island.md) | The top of the byte is the choice expected, the bottom is the question number. Yes is 0. An error will only schedule the fight if the trainer has not already lost. | `engine/events/hidden_events/cinnabar_gym_quiz.asm` |

### Interactions determined by tiles

`engine/events/hidden_events/bookshelves.asm` → `PrintBookshelfText` compares the tile game and the tile looked up to `data/tilesets/bookshelf_tile_ids.asm`These 17 associations are not fixed coordinates, including wall maps, shelves, books, statues and elevators.

- `engine/events/hidden_events/book_or_sculpture.asm` distinguishes Diglett's sculpture from books thanks to the `MANSION` tile set and the `$38` additional tile.
- `engine/events/hidden_events/indigo_plateau_statues.asm` presents [`_IndigoPlateauStatuesText1`](maps/text_2.md#indigoplateaustatuestext1), then text 2 if x is odd and text 3 if x is even.
- Without correspondence, `engine/events/card_key.asm` → `PrintCardKeyText` checks the maps of the [Silph](saffron.md). Doors use tiles `$18` and `$24`, `$5e` In addition to the 11F. Test the same door before and after the Card Key, then after a change of floor.

### Hidden objects and chips

`engine/events/hidden_items.asm` → `FindHiddenItemOrCoinsIndex` identify a find by the map and its coordinates. Two copies of the same object at different positions have independent states.

- **Objects** — `data/events/hidden_item_coords.asm` index `wObtainedHiddenItemsFlags`. After [`_FoundHiddenItemText`](maps/text_2.md#foundhiddenitemtext), a failure of the gift displays [`_HiddenItemBagFullText`](maps/text_2.md#hiddenitembagfulltext). The game sets the flag only if the gift succeeds.
- **Tokens** — `data/events/hidden_coins.asm` index `wObtainedHiddenCoinsFlags`. Without `COIN_CASE`, no recovery. The game validates the tile before testing the ceiling of 9,999. At this ceiling it chained [`_FoundHiddenCoins2Text`](maps/text_2.md#foundhiddencoins2text) and [`_DroppedHiddenCoinsText`](maps/text_2.md#droppedhiddencoinstext).
- **Quantity difference** — to (11, 7) at the casino, the table predicts 40 chips. The routine jumps to `.bcd20` and credits 20. The table retains the reference argument.
- **Casino machines** — `engine/slots/game_corner_slots.asm` → `StartSlotMachine` treats forgotten keys, lunch break and breakdown before the game access control. The three tiles concerned have a separate argument in the inventory.

## Exchanges with NPCs

`data/events/trades.asm` Associates the species ceded, the species received, the family of texts and the nickname. `engine/events/in_game_trades.asm` → `DoInGameTradeDialogue` consult `wCompletedInGameTradeFlags` The two offers in the same Cinnabar Island room have separate states.

| Map and script | Ceder | Receive | Surname | Series |
| --- | --- | --- | --- | --- |
| `scripts/Route2TradeHouse.asm` | Abra | Mr. Mime | MARCEL | 1 |
| `scripts/CeruleanTradeHouse.asm` | Poliwhirl | Jynx | LOLA | 2 |
| `scripts/UndergroundPathRoute5.asm` | Nidoran | Nidoran | SPOT | 3 |
| `scripts/VermilionTradeHouse.asm` | Speakow | Farfetch'd | DUX | 3 |
| `scripts/Route11Gate2F.asm` | Nidorino | Nidorina | TERRY | 1 |
| `scripts/Route18Gate2F.asm` | Slowbro | Lickitung | MARC | 1 |
| `scripts/CinnabarLabTradeRoom.asm` | Raichu | Electrode | DORIS | 2 |
| `scripts/CinnabarLabTradeRoom.asm` | Venonat | Tangela | CRINKLES | 3 |
| `scripts/CinnabarLabFossilRoom.asm` | Ponyta | Seel | SAILOR | 1 |

For each series, replace **n** with 1, 2 or 3 in the following identifiers.

1. `_WannaTrade{n}Text` proposes the exchange. A refusal or cancellation in the team refers to `_NoTrade{n}Text`.
2. An incorrect species triggers `_WrongMon{n}Text`. The player can try again.
3. If the species is suitable, the received Pokémon takes the level of the one that the player gives up. The game marks the exchange, displays [`_ConnectCableText`](maps/text_7.md#connectcabletext), launches the animation and displays [`_TradedForText`](maps/text_7.md#tradedfortext) and `_Thanks{n}Text`.
4. The following visits show `_AfterTrade{n}Text`. The mention of evolution in Series 2 comes from another edition. It does not change these two exchanges.

The tenth configuration, Butterfree vs. Beedrill nicknamed CHIKUCHIKU, is unused. Series 1 corresponds to `TRADE_DIALOGSET_CASUAL`, 2 to `TRADE_DIALOGSET_EVOLUTION` and 3 to `TRADE_DIALOGSET_HAPPY` in `constants/script_constants.asm`.

## Professor's assistants

In `engine/events/oaks_aide.asm`, `OaksAideScript` counts the bits of `wPokedexOwned`. A species seen alone does not count. Equality with the threshold is enough. The script of each post waits for `OAKS_AIDE_GOT_ITEM` to validate the distribution.

| Post | Minimum obtained | Reward | Post-donation status |
| --- | ---: | --- | --- |
| `scripts/Route2Gate.asm` | 10 | Flash | `EVENT_GOT_HM05` |
| `scripts/Route11Gate2F.asm` | 30 | Itemfinder | `EVENT_GOT_ITEMFINDER` |
| `scripts/Route15Gate2F.asm` | 50 | Exp. All | `EVENT_GOT_EXP_ALL` |

After [`_OaksAideHiText`](maps/text_1.md#oaksaidehitext), a refusal displays [`_OaksAideComeBackText`](maps/text_1.md#oaksaidecomebacktext). An insufficient total displays [`_OaksAideUhOhText`](maps/text_1.md#oaksaideuhohtext). If the threshold is reached, [`_OaksAideHereYouGoText`](maps/text_1.md#oaksaidehereyougotext) precedes [`_OaksAideNoRoomText`](maps/text_1.md#oaksaidenoroomtext) or [`_OaksAideGotItemText`](maps/text_1.md#oaksaidegotitemtext). After the donation, the position uses its own explanation.

## Centres and PCs

- **Care** — `engine/events/pokecenter.asm` → `DisplayPokemonCenterDialogue_` pose `BIT_USED_POKECENTER` before the choice. As soon as this bit is present, the game jumps [`_ShallWeHealYourPokemonText`](maps/text_4.md#shallwehealyourpokemontext) but retains the choice. The refusal leads to [`_PokemonCenterFarewellText`](maps/text_4.md#pokemoncenterfarewelltext). Acceptance calls for `SetLastBlackoutMap`, then `HealParty`, animation and [`_PokemonFightingFitText`](maps/text_4.md#pokemonfightingfittext) Before goodbye.
- **Chamber** — `engine/events/hidden_events/reds_room.asm` → `OpenRedsPC` directly opens the personal storage. The PC of the room allows to remove the Potion from the [prologue](rival.md).
- **Centre** — `engine/events/hidden_events/pokecenter_pc.asm` imposes a look up. `DisplayPCMainMenu` in `engine/pokemon/bills_pc.asm` assembles the menu. `PCMainMenu` in `engine/menus/pc.asm` directs to each service.
- **Club Link** — `engine/link/cable_club_npc.asm` → `CableClubNPC` display [`_CableClubNPCMakingPreparationsText`](maps/text_5.md#cableclubnpcmakingpreparationstext) After obtaining the Pokédex, distinguish between the attempted connection, the expired time, the invitation to save and the abandonment. These exchanges between players are independent of the nine offers of the NPCs.

| State | Change to the Centre's PC |
| --- | --- |
| Start | Storage of Pokémon, player's PC and output |
| `EVENT_GOT_POKEDEX` | Consultation of the evaluation via `engine/menus/oaks_pc.asm` |
| `EVENT_MET_BILL` | The name of the owner replaces anonymity, of [`_AccessedSomeonesPCText`](maps/text_2.md#accessedsomeonespctext) to [`_AccessedBillsPCText`](maps/text_2.md#accessedbillspctext) |
| Pokedex and `wNumHoFTeams` non-zero | Consultation of the Hall of Fame via `engine/menus/league_pc.asm` |

## Purchases and sales

- `data/items/marts.asm` defines the stock of each seller. At [Viridian City](viridian.md), the seller increases to `ViridianMartClerkText` after delivery. At [Celadon City](celadon.md), two sellers on the same floor can use different stocks.
- `engine/events/pokemart.asm` → `DisplayPokemartDialogue_` When purchased, distinguish cancellation, insufficient funds and full bag. The debit follows the successful addition. At sale, the game refuses key objects and CS. An empty bag displays [`_PokemartItemBagEmptyText`](maps/text_4.md#pokemartitembagemptytext)The resale price is reduced by half.
- `engine/events/vending_machine.asm` → `VendingMachineMenu` uses `data/items/vending_prices.asm`. Fresh Water, Soda Pop and Lemonade have 200, 300 and 350 tariffs. The initial check always compares the balance to 200 before charging the final price. Test the balances from 199 to 350, the refusal, the Bag full and the consumption of a drink at the [Saffron City posts](passages.md).

## Inventory by map

The 217 entries of `data/events/hidden_events.asm` are grouped by map, routine and argument. Each pair represents a tile (x, y). The last column indicates the lines of the source to [revision of the draft](walkthrough.md#local-references). The three entries annotated as inaccessible remain visible to distinguish the data from the playable content. The directions of this table are raw arguments.

| Gen I card | Box(s) | Routine | Argument | Lines |
| --- | --- | --- | --- | ---: |
| `TRADE_CENTER` | (5, 4) | `CableClubRightGameboy` | `ANY_FACING` | 127 |
| `TRADE_CENTER` | (4, 4) | `CableClubLeftGameboy` | `ANY_FACING` | 128 |
| `COLOSSEUM` | (5, 4) | `CableClubRightGameboy` | `ANY_FACING` | 132 |
| `COLOSSEUM` | (4, 4) | `CableClubLeftGameboy` | `ANY_FACING` | 133 |
| `REDS_HOUSE_2F` | (0, 1) | `OpenRedsPC` | `SPRITE_FACING_UP` | 137 |
| `REDS_HOUSE_2F` | (3, 5) | `PrintRedSNESText` | `ANY_FACING` | 138 |
| `BLUES_HOUSE` | (0, 1) · (1, 1) · (7, 1) | `PrintBookcaseText` | `SPRITE_FACING_UP` | 142–144 |
| `OAKS_LAB` | (4, 0) | `DisplayOakLabLeftPoster` | `SPRITE_FACING_UP` | 148 |
| `OAKS_LAB` | (5, 0) | `DisplayOakLabRightPoster` | `SPRITE_FACING_UP` | 149 |
| `OAKS_LAB` | (0, 1) · (1, 1) | `DisplayOakLabEmailText` | `SPRITE_FACING_UP` | 150–151 |
| `VIRIDIAN_POKECENTER` | (0, 4) | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` | 155 |
| `VIRIDIAN_POKECENTER` | (13, 3) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 156 |
| `VIRIDIAN_SCHOOL_HOUSE` | (3, 4) | `PrintNotebookText` | `ViridianSchoolNotebook` | 163 |
| `VIRIDIAN_SCHOOL_HOUSE` | (3, 0) | `PrintBlackboardLinkCableText` | `ViridianSchoolBlackboard` | 164 |
| `VIRIDIAN_GYM` | (15, 15) · (18, 15) | `GymStatues` | `SPRITE_FACING_UP` | 168–169 |
| `MUSEUM_1F` | (2, 3) | `AerodactylFossil` | `SPRITE_FACING_UP` | 173 |
| `MUSEUM_1F` | (2, 6) | `KabutopsFossil` | `SPRITE_FACING_UP` | 174 |
| `PEWTER_GYM` | (3, 10) · (6, 10) | `GymStatues` | `SPRITE_FACING_UP` | 178–179 |
| `PEWTER_POKECENTER` | (0, 4) | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` | 186 |
| `PEWTER_POKECENTER` | (13, 3) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 187 |
| `CERULEAN_POKECENTER` | (0, 4) | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` | 191 |
| `CERULEAN_POKECENTER` | (13, 3) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 192 |
| `CERULEAN_GYM` | (3, 11) · (6, 11) | `GymStatues` | `SPRITE_FACING_UP` | 196–197 |
| `LAVENDER_POKECENTER` | (0, 4) | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` | 204 |
| `LAVENDER_POKECENTER` | (13, 3) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 205 |
| `VERMILION_POKECENTER` | (13, 3) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 209 |
| `VERMILION_POKECENTER` | (0, 4) | `PrintBenchGuyText` | `SPRITE_FACING_UP` | 210 |
| `VERMILION_GYM` | (3, 14) · (6, 14) | `GymStatues` | `SPRITE_FACING_UP` | 214–215 |
| `VERMILION_GYM` | (6, 1) | `PrintTrashText` | `SPRITE_FACING_DOWN` | 216 |
| `VERMILION_GYM` | (1, 7) | `GymTrashScript` | Index 0 | 218 |
| `VERMILION_GYM` | (1, 9) | `GymTrashScript` | Index 1 | 219 |
| `VERMILION_GYM` | (1, 11) | `GymTrashScript` | Index 2 | 220 |
| `VERMILION_GYM` | (3, 7) | `GymTrashScript` | Index 3 | 221 |
| `VERMILION_GYM` | (3, 9) | `GymTrashScript` | Index 4 | 222 |
| `VERMILION_GYM` | (3, 11) | `GymTrashScript` | Index 5 | 223 |
| `VERMILION_GYM` | (5, 7) | `GymTrashScript` | Index 6 | 224 |
| `VERMILION_GYM` | (5, 9) | `GymTrashScript` | Index 7 | 225 |
| `VERMILION_GYM` | (5, 11) | `GymTrashScript` | Index 8 | 226 |
| `VERMILION_GYM` | (7, 7) | `GymTrashScript` | Index 9 | 227 |
| `VERMILION_GYM` | (7, 9) | `GymTrashScript` | Index 10 | 228 |
| `VERMILION_GYM` | (7, 11) | `GymTrashScript` | Index 11 | 229 |
| `VERMILION_GYM` | (9, 7) | `GymTrashScript` | Index 12 | 230 |
| `VERMILION_GYM` | (9, 9) | `GymTrashScript` | Index 13 | 231 |
| `VERMILION_GYM` | (9, 11) | `GymTrashScript` | Index 14 | 232 |
| `CELADON_MANSION_2F` | (0, 5) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 236 |
| `CELADON_POKECENTER` | (0, 4) | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` | 240 |
| `CELADON_POKECENTER` | (13, 3) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 241 |
| `CELADON_GYM` | (3, 15) · (6, 15) | `GymStatues` | `SPRITE_FACING_UP` | 245–246 |
| `GAME_CORNER` | (18, 15) · (18, 14) · (18, 13) · (18, 12) · (18, 11) · (13, 10) | `StartSlotMachine` | `ANY_FACING` | 250–254, 256 |
| `GAME_CORNER` | (13, 11) · (13, 13) · (13, 14) · (13, 15) · (12, 15) · (12, 14) | `StartSlotMachine` | `ANY_FACING` | 257, 259–263 |
| `GAME_CORNER` | (12, 13) · (12, 12) · (12, 11) · (12, 10) · (7, 10) · (7, 11) | `StartSlotMachine` | `ANY_FACING` | 264–269 |
| `GAME_CORNER` | (7, 12) · (7, 13) · (7, 14) · (7, 15) · (6, 15) · (6, 14) | `StartSlotMachine` | `ANY_FACING` | 270–275 |
| `GAME_CORNER` | (6, 13) · (6, 11) · (6, 10) · (1, 10) · (1, 11) · (1, 12) | `StartSlotMachine` | `ANY_FACING` | 276, 278–282 |
| `GAME_CORNER` | (1, 13) · (1, 14) · (1, 15) | `StartSlotMachine` | `ANY_FACING` | 283–285 |
| `GAME_CORNER` | (18, 10) | `StartSlotMachine` | `SLOTS_SOMEONESKEYS` | 255 |
| `GAME_CORNER` | (13, 12) | `StartSlotMachine` | `SLOTS_OUTTOLUNCH` | 258 |
| `GAME_CORNER` | (6, 12) | `StartSlotMachine` | `SLOTS_OUTOFORDER` | 277 |
| `GAME_CORNER` | (0, 8) · (1, 16) · (3, 14) · (4, 12) · (9, 15) · (16, 14) | `HiddenCoins` | `COIN + 10` | 287–288, 290–291, 293–294 |
| `GAME_CORNER` | (10, 16) · (12, 15) | `HiddenCoins` | `COIN + 10` | 295, 298 |
| `GAME_CORNER` | (3, 11) · (9, 12) | `HiddenCoins` | `COIN + 20` | 289, 292 |
| `GAME_CORNER` | (11, 7) | `HiddenCoins` | `COIN + 40` | 296 |
| `GAME_CORNER` | (15, 8) | `HiddenCoins` | `COIN + 100` | 297 |
| `CELADON_HOTEL` | (13, 3) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 302 |
| `CELADON_HOTEL` | (0, 4) | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` | 303 |
| `FUCHSIA_POKECENTER` | (13, 3) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 307 |
| `FUCHSIA_POKECENTER` | (0, 4) | `PrintBenchGuyText` | `SPRITE_FACING_UP` | 308 |
| `FUCHSIA_GYM` | (3, 15) · (6, 15) | `GymStatues` | `SPRITE_FACING_UP` | 312–313 |
| `CINNABAR_GYM` | (17, 13) | `GymStatues` | `SPRITE_FACING_UP` | 317 |
| `CINNABAR_GYM` | (15, 7) | `PrintCinnabarQuiz` | Question 1 · Yes | 319 |
| `CINNABAR_GYM` | (10, 1) | `PrintCinnabarQuiz` | Question 2 · No | 320 |
| `CINNABAR_GYM` | (9, 7) | `PrintCinnabarQuiz` | Question 3 · No | 321 |
| `CINNABAR_GYM` | (9, 13) | `PrintCinnabarQuiz` | Question 4 · No | 322 |
| `CINNABAR_GYM` | (1, 13) | `PrintCinnabarQuiz` | Question 5 · Yes | 323 |
| `CINNABAR_GYM` | (1, 7) | `PrintCinnabarQuiz` | Question 6 · No | 324 |
| `CINNABAR_POKECENTER` | (0, 4) | `PrintBenchGuyText` | `SPRITE_FACING_UP` | 328 |
| `CINNABAR_POKECENTER` | (13, 3) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 329 |
| `SAFFRON_GYM` | (9, 15) | `GymStatues` | `SPRITE_FACING_UP` | 333 |
| `MT_MOON_POKECENTER` | (0, 4) | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` | 337 |
| `MT_MOON_POKECENTER` | (13, 3) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 338 |
| `ROCK_TUNNEL_POKECENTER` | (0, 4) | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` | 342 |
| `ROCK_TUNNEL_POKECENTER` | (13, 3) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 343 |
| `VIRIDIAN_FOREST` | (1, 18) | `HiddenItems` | `POTION` | 347 |
| `VIRIDIAN_FOREST` | (16, 42) | `HiddenItems` | `ANTIDOTE` | 348 |
| `MT_MOON_B2F` | (18, 12) | `HiddenItems` | `MOON_STONE` | 352 |
| `MT_MOON_B2F` | (33, 9) | `HiddenItems` | `ETHER` | 353 |
| `INDIGO_PLATEAU` | (8, 13) | `PrintIndigoPlateauHQText` | `$ff` · inaccessible | 357 |
| `INDIGO_PLATEAU` | (11, 13) | `PrintIndigoPlateauHQText` | `SPRITE_FACING_DOWN` · inaccessible | 358 |
| `ROUTE_25` | (38, 3) | `HiddenItems` | `ETHER` | 362 |
| `ROUTE_25` | (10, 1) | `HiddenItems` | `ELIXER` | 363 |
| `ROUTE_9` | (14, 7) | `HiddenItems` | `ETHER` | 367 |
| `SS_ANNE_KITCHEN` | (13, 5) · (13, 7) | `PrintTrashText` | `SPRITE_FACING_DOWN` | 371–372 |
| `SS_ANNE_KITCHEN` | (13, 9) | `HiddenItems` | `GREAT_BALL` | 373 |
| `SS_ANNE_B1F_ROOMS` | (3, 1) | `HiddenItems` | `HYPER_POTION` | 377 |
| `ROUTE_10` | (9, 17) | `HiddenItems` | `SUPER_POTION` | 381 |
| `ROUTE_10` | (16, 53) | `HiddenItems` | `MAX_ETHER` | 382 |
| `ROCKET_HIDEOUT_B1F` | (21, 15) | `HiddenItems` | `PP_UP` | 386 |
| `ROCKET_HIDEOUT_B3F` | (27, 17) | `HiddenItems` | `NUGGET` | 390 |
| `ROCKET_HIDEOUT_B4F` | (25, 1) | `HiddenItems` | `SUPER_POTION` | 394 |
| `SAFFRON_POKECENTER` | (0, 4) | `PrintBenchGuyText` | `SPRITE_FACING_UP` | 398 |
| `SAFFRON_POKECENTER` | (13, 3) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 399 |
| `POKEMON_TOWER_5F` | (4, 12) | `HiddenItems` | `ELIXER` | 403 |
| `ROUTE_13` | (1, 14) | `HiddenItems` | `PP_UP` | 407 |
| `ROUTE_13` | (16, 13) | `HiddenItems` | `CALCIUM` | 408 |
| `SAFARI_ZONE_GATE` | (10, 1) | `HiddenItems` | `NUGGET` · inaccessible | 412 |
| `SAFARI_ZONE_WEST` | (6, 5) | `HiddenItems` | `REVIVE` | 416 |
| `SILPH_CO_5F` | (12, 3) | `HiddenItems` | `ELIXER` | 420 |
| `SILPH_CO_9F` | (2, 15) | `HiddenItems` | `MAX_POTION` | 424 |
| `COPYCATS_HOUSE_2F` | (1, 1) | `HiddenItems` | `NUGGET` | 428 |
| `CERULEAN_CAVE_1F` | (14, 11) | `HiddenItems` | `RARE_CANDY` | 432 |
| `CERULEAN_CAVE_B1F` | (27, 3) | `HiddenItems` | `ULTRA_BALL` | 436 |
| `POWER_PLANT` | (17, 16) | `HiddenItems` | `MAX_ELIXER` | 440 |
| `POWER_PLANT` | (12, 1) | `HiddenItems` | `PP_UP` | 441 |
| `SEAFOAM_ISLANDS_B2F` | (15, 15) | `HiddenItems` | `NUGGET` | 445 |
| `SEAFOAM_ISLANDS_B4F` | (25, 17) | `HiddenItems` | `ULTRA_BALL` | 449 |
| `POKEMON_MANSION_1F` | (8, 16) | `HiddenItems` | `MOON_STONE` | 453 |
| `POKEMON_MANSION_1F` | (2, 5) | `Mansion1Script_Switches` | `SPRITE_FACING_UP` | 454 |
| `POKEMON_MANSION_2F` | (2, 11) | `Mansion2Script_Switches` | `SPRITE_FACING_UP` | 458 |
| `POKEMON_MANSION_3F` | (1, 9) | `HiddenItems` | `MAX_REVIVE` | 462 |
| `POKEMON_MANSION_3F` | (10, 5) | `Mansion3Script_Switches` | `SPRITE_FACING_UP` | 463 |
| `POKEMON_MANSION_B1F` | (1, 9) | `HiddenItems` | `RARE_CANDY` | 467 |
| `POKEMON_MANSION_B1F` | (20, 3) · (18, 25) | `Mansion4Script_Switches` | `SPRITE_FACING_UP` | 468–469 |
| `ROUTE_23` | (9, 44) | `HiddenItems` | `FULL_RESTORE` | 473 |
| `ROUTE_23` | (19, 70) | `HiddenItems` | `ULTRA_BALL` | 474 |
| `ROUTE_23` | (8, 90) | `HiddenItems` | `MAX_ETHER` | 475 |
| `VICTORY_ROAD_2F` | (5, 2) | `HiddenItems` | `ULTRA_BALL` | 479 |
| `VICTORY_ROAD_2F` | (26, 7) | `HiddenItems` | `FULL_RESTORE` | 480 |
| `UNUSED_MAP_6F` | (14, 11) | `HiddenItems` | `MAX_ELIXER` | 484 |
| `BILLS_HOUSE` | (1, 4) | `BillsHousePC` | `SPRITE_FACING_UP` | 488 |
| `VIRIDIAN_CITY` | (14, 4) | `HiddenItems` | `POTION` | 492 |
| `SAFARI_ZONE_WEST_REST_HOUSE` | (0, 4) | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` | 496 |
| `SAFARI_ZONE_WEST_REST_HOUSE` | (13, 3) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 497 |
| `SAFARI_ZONE_EAST_REST_HOUSE` | (0, 4) | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` | 501 |
| `SAFARI_ZONE_EAST_REST_HOUSE` | (13, 3) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 502 |
| `SAFARI_ZONE_NORTH_REST_HOUSE` | (0, 4) | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` | 506 |
| `SAFARI_ZONE_NORTH_REST_HOUSE` | (13, 3) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 507 |
| `ROUTE_15_GATE_2F` | (1, 2) | `Route15GateLeftBinoculars` | `SPRITE_FACING_UP` | 511 |
| `MR_FUJIS_HOUSE` | (0, 1) · (1, 1) · (7, 1) | `PrintMagazinesText` | `SPRITE_FACING_DOWN` | 515–517 |
| `CELADON_MANSION_ROOF_HOUSE` | (3, 0) · (4, 0) | `PrintBlackboardLinkCableText` | `LinkCableHelp` | 521–522 |
| `CELADON_MANSION_ROOF_HOUSE` | (3, 4) | `PrintNotebookText` | `TMNotebook` | 523 |
| `FIGHTING_DOJO` | (3, 9) · (6, 9) | `PrintFightingDojoText` | `SPRITE_FACING_UP` | 527–528 |
| `FIGHTING_DOJO` | (4, 0) | `PrintFightingDojoText2` | `SPRITE_FACING_UP` | 529 |
| `FIGHTING_DOJO` | (5, 0) | `PrintFightingDojoText3` | `SPRITE_FACING_UP` | 530 |
| `INDIGO_PLATEAU_LOBBY` | (15, 7) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 534 |
| `CINNABAR_LAB_FOSSIL_ROOM` | (0, 4) · (2, 4) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 538–539 |
| `BIKE_SHOP` | (1, 0) · (2, 1) · (1, 2) · (3, 2) · (0, 4) · (1, 5) | `PrintNewBikeText` | `ANY_FACING` | 543–548 |
| `ROUTE_11` | (48, 5) | `HiddenItems` | `ESCAPE_ROPE` | 552 |
| `ROUTE_12` | (2, 63) | `HiddenItems` | `HYPER_POTION` | 556 |
| `SILPH_CO_11F` | (10, 12) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 560 |
| `ROUTE_17` | (15, 14) | `HiddenItems` | `RARE_CANDY` | 564 |
| `ROUTE_17` | (8, 45) | `HiddenItems` | `FULL_RESTORE` | 565 |
| `ROUTE_17` | (17, 72) | `HiddenItems` | `PP_UP` | 566 |
| `ROUTE_17` | (4, 91) | `HiddenItems` | `MAX_REVIVE` | 567 |
| `ROUTE_17` | (8, 121) | `HiddenItems` | `MAX_ELIXER` | 568 |
| `UNDERGROUND_PATH_NORTH_SOUTH` | (3, 4) | `HiddenItems` | `FULL_RESTORE` | 572 |
| `UNDERGROUND_PATH_NORTH_SOUTH` | (4, 34) | `HiddenItems` | `X_SPECIAL` | 573 |
| `UNDERGROUND_PATH_WEST_EAST` | (12, 2) | `HiddenItems` | `NUGGET` | 577 |
| `UNDERGROUND_PATH_WEST_EAST` | (21, 5) | `HiddenItems` | `ELIXER` | 578 |
| `CELADON_CITY` | (48, 15) | `HiddenItems` | `PP_UP` | 582 |
| `SEAFOAM_ISLANDS_B3F` | (9, 16) | `HiddenItems` | `MAX_ELIXER` | 586 |
| `VERMILION_CITY` | (14, 11) | `HiddenItems` | `MAX_ETHER` | 590 |
| `CERULEAN_CITY` | (15, 8) | `HiddenItems` | `RARE_CANDY` | 594 |
| `ROUTE_4` | (40, 3) | `HiddenItems` | `GREAT_BALL` | 598 |

## Gen I reference sheets

[Colosseum](maps/Colosseum.md) · [TradeCenter](maps/TradeCenter.md)
