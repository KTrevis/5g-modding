# Saffron City · Saffron City

## Seventh wave in Eidos

- The [city and dojo](saffron-city.md), [11 levels](silph.md) and [gym](saffron-gym.md) each have their own plug. The [Lavender Town module](../mods/kanto/tower_scope.lua) controls the four entrances. The three secondary slabs are triggered before testing the slab collision. The mod also blocks their approach tiles. The drink of the posts and the rescue of Mr. Fuji remain independent.
- The [Office](../mods/kanto/silph_office.lua) uses line 91 for Blue, or 575 for a custom name. In 487 the rival watches the passage in (19, 5). His victory over the player leaves the slab closed. After his defeat, he joins the slab and disappears. The native employee in (17, 8) gives Lapras at level 15, including after liberation. A shipment to the PC counts as a successful donation.
- In 491, entering the office by the south triggers the duel. Line 13 of the mod takes back the graphics of line 24 with four opponents. The victory removes the grunts and opens the gym. The president in (14, 9) gives the Master Ball in a separate dialogue. The gift remains available if the Bag is full.
- The Card Key is the duplicate 645 of the map 475. The TM36, 46, 31, 09 and 03 match the 646 to 650 objects and the 108 to 112 machines. TM26 and 29, the Poké Doll and the Master Ball use native objects. The [office tests](../mods/kanto/tests/silph_office.lua) cover the three teams, defeats, reloads and unique gifts.
- A defeat refers to [last visited centre](mewtwo.md), even if this Center is in another city.
- The Eidos compilation uses temporary copies, separate departures and accelerated fighting. The duel against Giovanni and the distribution of the Master Ball are filmed continuously. The complete crossing of the eleven levels is not.

## Occupation and access to Silph

Passing the road guards 5 to 8 opens the city. Access to the Silph depends on another event. In `scripts/PokemonTower7F.asm`, the rescue of Mr. Fuji masks `TOGGLE_SAFFRON_CITY_E` and displays `TOGGLE_SAFFRON_CITY_F`. The grunt is now next to the door. Check both positions in `data/maps/objects/SaffronCity.asm`.

## Silph

Numbers 1F to 11F refer to source levels. The ground floor corresponds to 1F.

1. Take the Card Key in `data/maps/objects/SilphCo5F.asm` (`CARD_KEY`). Doors each have their own condition. See for example `EVENT_SILPH_CO_7_UNLOCKED_DOOR1` in `scripts/SilphCo7F.asm`.
2. The `data/maps/objects/SilphCo3F.asm` and `data/maps/objects/SilphCo7F.asm` pass data connect 3F to the 7F rival's room, then to 11F. On 7F, `SilphCo7FRivalStartBattleScript` chooses one of the three `Rival2Data` teams in `data/trainers/parties.asm` according to the rival's starter. His advanced starter is at level 40. A valid win `EVENT_BEAT_SILPH_CO_RIVAL`.
3. The 7F employee offers a Level Lapras 15. `BIT_GOT_LAPRAS` warns a second donation. The donation remains possible after release. Other useful detours, the 2F TM Destruction and 9F care.
4. At 11F, Giovanni uses Nidorino 37, Kangourex 35, Rhinocorn 37 and Nidoqueen 41 (`GiovanniData`). In `scripts/SilphCo11F.asm`, `SilphCo11FGiovanniAfterBattleScript` valid `EVENT_BEAT_SILPH_CO_GIOVANNI`. `SilphCo11FTeamRocketLeavesScript` replaces the occupants of the city and removes enemies from the floors. The Gym becomes accessible.
5. Talking to the president to get the Master Ball. `EVENT_GOT_MASTER_BALL` depends on the successful donation. The city's liberation does not depend on the place in the Bag.

English text in `text/SilphCo7F.asm` → [`_SilphCo7FRivalWaitedHereText`](maps/SilphCo7F.md#silphco7frivalwaitedheretext), then `text/SilphCo11F.asm` → [`_SilphCo11FGiovanniText`](maps/SilphCo11F.md#silphco11fgiovannitext) and [`_SilphCo11FSilphPresidentReceivedMasterBallText`](maps/SilphCo11F.md#silphco11fsilphpresidentreceivedmasterballtext).

## Dojo, gym and houses

- **Optional Dojo** — In `scripts/FightingDojo.asm`, distinguishing `EVENT_BEAT_KARATE_MASTER` and `EVENT_DEFEATED_FIGHTING_DOJO`. After the duel against Kicklee and Tygnon level 37, choose only one of the two at level 30. The refusal or failure of the donation leaves the choice open. `text/FightingDojo.asm` → [`_FightingDojoKarateMasterIWillGiveYouAPokemonText`](maps/FightingDojo.md#fightingdojokaratemasteriwillgiveyouapokemontext).
- **Gym** — Join Sabrina by the transporters. `SabrinaData` line Kadabra 38, M. Mime 37, Aeromite 38 and Alakazam 43. `scripts/SaffronGym.asm` separate `EVENT_BEAT_SABRINA` the gift of the TM46, `EVENT_GOT_TM46`. See `text/SaffronGym.asm` → [`_SaffronGymSabrinaReceivedMarshBadgeText`](maps/SaffronGym.md#saffrongymsabrinareceivedmarshbadgetext).
- **Houses** — Mr. Psy gives the TM29 in `scripts/MrPsychicsHouse.asm`. The Copier exchanges a Poké Doll for TM31 in `scripts/CopycatsHouse2F.asm`.

## Gen V checks

The [Saffron City map](../maps/README.md#saffron-city) points out four entrances to hall 481, open card doors and decorative NPCs. Check the four accesses before and after Fuji. Test the slabs, elevator and persistence of each door. Control a defeat against the rival or Giovanni, the return after backup, saturated storage at the dojo and a full bag at the president. Dojo 476 should not assign the badge of the gym 477.

## Gen I reference sheets

[CopycatsHouse1F](maps/CopycatsHouse1F.md) · [CopycatsHouse2F](maps/CopycatsHouse2F.md) · [FightingDojo](maps/FightingDojo.md) · [MrPsychicsHouse](maps/MrPsychicsHouse.md) · [SaffronCity](maps/SaffronCity.md) · [SaffronGym](maps/SaffronGym.md) · [SaffronMart](maps/SaffronMart.md) · [SaffronPidgeyHouse](maps/SaffronPidgeyHouse.md) · [SaffronPokecenter](maps/SaffronPokecenter.md) · [SilphCo1F](maps/SilphCo1F.md) · [SilphCo2F](maps/SilphCo2F.md) · [SilphCo3F](maps/SilphCo3F.md) · [SilphCo4F](maps/SilphCo4F.md) · [SilphCo5F](maps/SilphCo5F.md) · [SilphCo6F](maps/SilphCo6F.md) · [SilphCo7F](maps/SilphCo7F.md) · [SilphCo8F](maps/SilphCo8F.md) · [SilphCo9F](maps/SilphCo9F.md) · [SilphCo10F](maps/SilphCo10F.md) · [SilphCo11F](maps/SilphCo11F.md) · [SilphCoElevator](maps/SilphCoElevator.md)
