# Celadon City · Celadon City

From Lavender Town, take the [Subterranean Routes 8 and 7](passages.md). The city gives access to three independent goals — the Gym, drinks for the guards and the search for Silph Scope.

## Casino and roost Rocket

1. **Casino** — In `scripts/GameCorner.asm`, defeating the guard releases the poster. Examining it triggers `GameCornerPosterText`, sets `EVENT_FOUND_ROCKET_HIDEOUT` and reveals the staircase. The token holder is used for the game. Opening the den does not test it.
2. **Stairs** — Descend from SS1 to SS2, cross the SS3 carpets and reach the west of the SS4. After the fight, speak again at the third grunt. In `scripts/RocketHideoutB4F.asm`, `RocketHideoutB4FRocket3AfterBattleText` sets `EVENT_ROCKET_DROPPED_LIFT_KEY` and shows the key to the ground. You still have to pick it up.
3. **Lift** — Return to SS2. `scripts/RocketHideoutElevator.asm` checks the presence of `LIFT_KEY` and serves SS1, SS2 and SS4. The East SS4 leads to both guards. The door opens when events `EVENT_BEAT_ROCKET_HIDEOUT_4_TRAINER_0` and `EVENT_BEAT_ROCKET_HIDEOUT_4_TRAINER_1` are both active.
4. **Giovanni** — First team of `GiovanniData` in `data/trainers/parties.asm` — Onix 25, Rhyhorn 24, Kangaskhan 29. In case of defeat of the player, the leader remains. After the victory, `RocketHideoutB4FBeatGiovanniScript` poses `EVENT_BEAT_ROCKET_HIDEOUT_GIOVANNI`, mask Giovanni and reveals the Scope.
5. **Return** — Pick up `SILPH_SCOPE` before leaving for [Pokémon Tower](lavender.md). The two SS4 objects each have their location in `data/maps/objects/RocketHideoutB4F.asm`.

**English** — `text/GameCorner.asm` → [`_GameCornerRocketImGuardingThisPosterText`](maps/GameCorner.md#gamecornerrocketimguardingthispostertext), [`_GameCornerPosterSwitchBehindPosterText`](maps/GameCorner.md#gamecornerposterswitchbehindpostertext). In `text/RocketHideoutB4F.asm` → [`_RocketHideoutB4FRocket3AfterBattleText`](maps/RocketHideoutB4F.md#rockethideoutb4frocket3afterbattletext), [`_RocketHideoutB4FGiovanniHopeWeMeetAgainText`](maps/RocketHideoutB4F.md#rockethideoutb4fgiovannihopewemeetagaintext).

## Gym and related awards

- **Gym** — Cross the tree with Cut. `ErikaData` Victreebel 29, Tangela 24 and Vileplume 29. `scripts/CeladonGym.asm`, `EVENT_BEAT_ERIKA` validates the victory and `EVENT_GOT_TM21` The badge allows Strength out of combat. English in `text/CeladonGym.asm` → [`_CeladonGymErikaReceivedRainbowBadgeText`](maps/CeladonGym.md#celadongymerikareceivedrainbowbadgetext).
- **Store** — `scripts/CeladonMart3F.asm` provides for TM18. On the roof, `scripts/CeladonMartRoof.asm` separately exchange water, soda and lemonade for TM13, TM48 and TM49. These gifts are independent of the payment of the guards.
- **Residence** — Enter from the back and reach the roof chamber. In `scripts/CeladonMansionRoofHouse.asm`, the capsule disappears after successful reception of Eevee at level 25.
- **Restaurant** — In `scripts/CeladonDiner.asm`, `EVENT_GOT_COIN_CASE` prevents a second donation of the token holder.

## Fifth Wave in Eidos

The [Routes 8 and 7](routes-8-7.md)s lead to the city. See also the routes of [Gym](celadon-gym.md) and [Spot](hideout.md).

The [city script](../mods/kanto/celadon.lua) uses existing plans and original dialogues in English. The coordinates are local inside.

| Area | Interaction | Result |
| --- | --- | --- |
| 580 · 2nd floor | Talk to the player in (9, 8) | TM18 Rift |
| 577 · Roof | Face either half of a machine at (9–14, 5) | Fresh Water, Soda Pop and Lemonade cost 200, 300 and 350 |
| 577 · Roof | Give the girl a drink in (10, 8) | Respectfully TM13 Laser Ice, TM48 Sliding and TM49 Tripl Attack, once each |
| 591 · Roof room | Examine capsule in (5, 6) | Level 25 in the team or PC if the team is complete |
| 597 · Restaurant | Talk to the client in (10, 7) | Token Holder, without condition for the casino poster |

Each exchange consumes only one drink. In case of a full bag, the distributor reimburses the player and the girl returns the drink. The capsule remains available if the transfer fails. The [City tests](../mods/kanto/tests/celadon.lua) check these cases and the save. Eidos take starts in each interior on a profile copy. For the control of the guards, the test buys another Fresh Water and then moves the player to the west post while keeping the Bag. The guard consumes the bottle and lets the player enter Saffron City.

The 638 and 639 objects duplicate the data of the SubSol Key and the Boat Pass (456). The Scope uses the Lentilscope icon (232). The TM21, 18, 48 and 49 use the new 640 to 643 objects and the internal machines 104 to 107. The TM13 and the Token Holder retain their native identifiers 340 and 444. The mod assigns the compatibility of Mega-Sangsue, Riposte and Scrambling from the TMs of Black Lance-Sun, Casse-Brique and Scramble. Triplattack uses a selection of 18 species including Porygon. These compatibility choices are specific to the mod.

**Gen V Controls** — The [Local plan](../maps/docs/celadon.md) identifies casino 584, basements 586–589 and elevator 590. Test the stairs before and after the poster, the journey on both sides of the SS4, the two combat orders of the guards and the [elevator panel](transports.md) without the Lift Key. Reload between appearance and collection of each object with a full bag and then a free space.

### Eidos reward presentation

The rooftop gift shows Eevee at level 25 and plays the partner fanfare before confirming its destination.

[Eevee](../build-atlas/kanto-rewards/eevee/eevee.mp4) (temporary save, scene prerequisites set, normal speed)

## Gen I reference sheets

[CeladonChiefHouse](maps/CeladonChiefHouse.md) · [CeladonCity](maps/CeladonCity.md) · [CeladonDiner](maps/CeladonDiner.md) · [CeladonGym](maps/CeladonGym.md) · [CeladonHotel](maps/CeladonHotel.md) · [CeladonMansion1F](maps/CeladonMansion1F.md) · [CeladonMansion2F](maps/CeladonMansion2F.md) · [CeladonMansion3F](maps/CeladonMansion3F.md) · [CeladonMansionRoof](maps/CeladonMansionRoof.md) · [CeladonMansionRoofHouse](maps/CeladonMansionRoofHouse.md) · [CeladonMart1F](maps/CeladonMart1F.md) · [CeladonMart2F](maps/CeladonMart2F.md) · [CeladonMart3F](maps/CeladonMart3F.md) · [CeladonMart4F](maps/CeladonMart4F.md) · [CeladonMart5F](maps/CeladonMart5F.md) · [CeladonMartElevator](maps/CeladonMartElevator.md) · [CeladonMartRoof](maps/CeladonMartRoof.md) · [CeladonPokecenter](maps/CeladonPokecenter.md) · [GameCorner](maps/GameCorner.md) · [GameCornerPrizeRoom](maps/GameCornerPrizeRoom.md) · [RocketHideoutB1F](maps/RocketHideoutB1F.md) · [RocketHideoutB2F](maps/RocketHideoutB2F.md) · [RocketHideoutB3F](maps/RocketHideoutB3F.md) · [RocketHideoutB4F](maps/RocketHideoutB4F.md) · [RocketHideoutElevator](maps/RocketHideoutElevator.md)
