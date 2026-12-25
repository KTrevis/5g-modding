# Vermilion City · Vermilion City

## Port and S.S. Anne

See [the playable version of the S.S. Anne](ss-anne.md) for access, duel, captain and departure.

- **Access** — Since [Route 6](passages.md), reach the port. In `scripts/VermilionCity.asm`, the sailor checks `EVENT_SS_ANNE_LEFT` and the presence of the `S_S_TICKET` handed over by [Bill](cerulean-cape.md). Without a ticket, the player recedes. Presenting the ticket does not consume it.
- **Rival** — In `scripts/SSAnne2F.asm`, `SSAnne2FDefaultScript` watches (36, 8) and (37, 8) in Gen I. The rival approaches according to the tile. The first three teams of `Rival2Data` in `data/trainers/parties.asm` share Pidgeotto 19, Raticate 16 and Kadabra 18. The last Pokémon is the starter of the advanced rival at level 20. A defeat resets the match. A victory triggers his exit.
- **Captain** — `scripts/SSAnneCaptainsRoom.asm` distinguishes `EVENT_RUBBED_CAPTAINS_BACK` and `EVENT_GOT_HM01`. The captain hands over Cut. If the Bag is full, the player can return for the HM.
- **Departure** — In `scripts/VermilionDock.asm`, the return to the dock from the ship with the HM triggers `VermilionDockSSAnneLeavesScript`. The scene sets `EVENT_SS_ANNE_LEFT`, then the player automatically leaves the dock. Cabins, their objects and their fights become inaccessible. Landing before the donation leaves the boat at dock.

| English text | Label |
| --- | --- |
| `text/VermilionCity.asm` | [`_VermilionCitySailor1FlashedTicketText`](maps/VermilionCity.md#vermilioncitysailor1flashedtickettext), [`_VermilionCitySailor1ShipSetSailText`](maps/VermilionCity.md#vermilioncitysailor1shipsetsailtext) |
| `text/SSAnne2F.asm` | [`_SSAnne2FRivalText`](maps/SSAnne2F.md#ssanne2frivaltext), [`_SSAnne2FRivalCutMasterText`](maps/SSAnne2F.md#ssanne2frivalcutmastertext) |
| `text/SSAnneCaptainsRoom.asm` | [`_SSAnneCaptainsRoomCaptainHM01NoRoomText`](maps/SSAnneCaptainsRoom.md#ssannecaptainsroomcaptainhm01noroomtext), [`_SSAnneCaptainsRoomCaptainReceivedHM01Text`](maps/SSAnneCaptainsRoom.md#ssannecaptainsroomcaptainreceivedhm01text) |

## Gym and detours

- Cut requires the cerulean city badge out of combat. The [two hidden switches](jeux-et-enigmes.md#arène-de-carmin) occupy adjacent bins. A wrong second choice resets both switches and randomizes their locations. See `engine/events/hidden_events/vermilion_gym_trash.asm` and `EVENT_2ND_LOCK_OPENED`.
- `scripts/VermilionGym.asm` separate `EVENT_BEAT_LT_SURGE` of the gift `EVENT_GOT_TM24`After the win, the badge allows Fly out of combat. If the Bag is full, talk to the champion again to recover the CT. Team `LtSurgeData` — Voltorb 21, Pikachu 18, Raichu 24. English in `text/VermilionGym.asm` → [`_VermilionGymLTSurgePreBattleText`](maps/VermilionGym.md#vermiliongymltsurgeprebattletext).
- At the Fan Club, listening to the president gives the right to exchange in Cerulean City. `scripts/PokemonFanClub.asm` → `EVENT_GOT_BIKE_VOUCHER` and `scripts/BikeShop.asm` → `EVENT_GOT_BICYCLE`. English in `text/PokemonFanClub.asm` → [`_PokemonFanClubReceivedBikeVoucherText`](maps/PokemonFanClub.md#pokemonfanclubreceivedbikevouchertext).
- The fisherman offers the first cane in `scripts/VermilionOldRodHouse.asm`. The [Route 11](rock-tunnel.md) remains accessible without the Vermilion badge.

**Controls Gen V** — Check both tracks of [corridor](../maps/plans/ss-anne-2f-corridor.json), [master's cabin](../maps/plans/ss-anne-captains-office.json) and [wharf](../maps/plans/ss-anne-harbor.json). Test an exit before and after the donation, a defeat of the player, the three starters and a reload after the start. In [Gym](../maps/plans/vermilion-gym.json), check the door after each lock and then after the victory.

### City and access to the Gym

- The [Vermilion script](../mods/kanto/harbor.lua) places a shrub in front of the door in 129, 286) on matrix 281. It uses the native sprite 108 of Black, as on Routes 2 and 9. To cut it, it takes the Cascade Badge and a Pokémon out of egg that knows Cut. Field `clearedGymDoor` keeps the passage clear.
- At the Fan Club (548), the president gives the right 636 after his story. If the Bag is full, `heardFanClubStory` allows to take back the gift. At [Cerulean City store](../maps/plans/cerulean-bikes.json), talk to the seller or examine the counter in (11, 5) exchanges the right one for the bike 450. If the distribution fails, the player recovers the right one.
- At the fisherman (546), accepting the proposal gives cane 445 only once. The catch shows the distribution. It does not check the fishing or the driving of the bike.
- The [tests](../mods/kanto/tests/harbor.lua) covers refusals, the Bag full, unique donations, Cut conditions and the case where the shrub does not disappear. Eidos catches show discounts and entry into zone 551 from the street.

### Gym playable in Eidos

- [gym script](../mods/kanto/vermilion.lua) uses [Vermilion's plan](../maps/plans/vermilion-gym.json) tiles, field 551. English dialogues and indices are specific to the mod.
- Press A to inspect any of the 15 trash cans. The first switch can be in any can. The second is one tile away in the grid, horizontally or vertically. A wrong second pick rewires both locks. The [save](../mods/kanto/vermilion_fields.lua) keeps both positions and the number of open locks.
- The technicians occupy the side tiles of the passage. At the opening, the camera joins the guard who leaves (6, 8) on foot and joins (9, 7). The central lane remains clear after reloading.
- Finn, Kit and Hugh have their own sights and win indicators. Finn uses the port worker's outfit. Teams follow [Gym file](maps/VermilionGym.md#teams). Lt. Surge occupies the tile (6, 4) with sprite 145. He uses a [personalized VS banner and its HGSS portrait](sprites/compat-battle.md) in class 20.
- Victory over Lt. Surge validates `beatSurge` and stops the challenges of his three trainers. The dialogue resumes the distribution of the Thunder Badge (index 2) and the TM24 native Tonnerre (object 351) if necessary. `gotTM24` prevents a second donation. Fly's use outside is a further progression.
- The [Lua tests](../mods/kanto/tests/vermilion.lua)s simulate lock errors, reloads, a move of the guard refused, defeats, the refusal of the badge and the full bag. Eidos captures cover the guide, the three trainers, the closed passage, an error, the continuous journey from the first switch to the champion and the duel with distribution of the badges and the CT. Trials use separate departures in the gym.

### Eidos switch sounds

The first switch, a wrong second pick and the final unlock each have a distinct sound. The recording starts without menu sounds. Comparison with a control run confirmed all four cues, including the repeated first switch after the reset.

[Switches and reset](../build-atlas/kanto-rewards/vermilion/vermilion.mp4) (temporary save, scene prerequisites set, normal speed)

## Gen I reference sheets

[PokemonFanClub](maps/PokemonFanClub.md) · [SSAnne1F](maps/SSAnne1F.md) · [SSAnne1FRooms](maps/SSAnne1FRooms.md) · [SSAnne2F](maps/SSAnne2F.md) · [SSAnne2FRooms](maps/SSAnne2FRooms.md) · [SSAnne3F](maps/SSAnne3F.md) · [SSAnneB1F](maps/SSAnneB1F.md) · [SSAnneB1FRooms](maps/SSAnneB1FRooms.md) · [SSAnneBow](maps/SSAnneBow.md) · [SSAnneCaptainsRoom](maps/SSAnneCaptainsRoom.md) · [SSAnneKitchen](maps/SSAnneKitchen.md) · [VermilionCity](maps/VermilionCity.md) · [VermilionDock](maps/VermilionDock.md) · [VermilionGym](maps/VermilionGym.md) · [VermilionMart](maps/VermilionMart.md) · [VermilionOldRodHouse](maps/VermilionOldRodHouse.md) · [VermilionPidgeyHouse](maps/VermilionPidgeyHouse.md) · [VermilionPokecenter](maps/VermilionPokecenter.md) · [VermilionTradeHouse](maps/VermilionTradeHouse.md)
