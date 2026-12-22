# Safari Zone and Fuchsia City Guardian

The [Fuchsia City route](fuchsia.md) allows you to win Surf and Strength before or after the fight against Koga. Both rewards can be obtained in different visits.

## Portal and route

- The gatekeeper 623 offers an entrance for 500. He renders his hand south of the counter in case of refusal or insufficient balance. The tile in front of the oriental gate blocked. The transfer fee leads to the center in (79, 100). A transfer refused returns the price of the ticket.
- The reference script initializes 502 not before the automatic move. Here, the transfer does not consume any steps. The player arrives with 500 steps and 30 Safari Balls. The saved fields `safariSteps` and `safariBalls` represent the current visit. The trips in the four shelters and the Secret House are free.
- Follow centre 680, east 681, north 682 and west 683. The guides to shelters 684 to 687 explain the route and recall the two meters.
- Returning to the door allows you to finish or continue without repaying. The last step or the last Ball ends the visit. The last catch is processed before the return. Objects and catches remain acquired.
- If the return to the park fails, the keeper keeps the visit and allows to try again for free. If the end transfer fails, the exhausted meter remains at zero and the other keeps its value. After 30 tests, each step or entry into a park room restarts the transfer. The backup keeps this state. Pickups, encounters and the gift of Surf remain unavailable during this wait.

## Encounters and items

The [card synchronization](../maps/live.py) generates the [High grass intervals](../mods/kanto/safari_grass.lua) from tiles `tall_grass` of the four [plans](../maps/plans/) and from the origins compiled in [zones.json](../maps/zones.json). To regenerate them alone, launch `python3 maps/safari.py` after compilation. Test `python3 -m unittest maps.test_integration` checks the match.

The four outdoor areas replace regular wild encounters with a 30/256 roll on each tall-grass step. Each area uses Red’s ten encounter slots and levels. Black runs a single wild battle with the trainer on the field. No party member is sent out. Safari Ball, Bait, Rock and Run use the regular battle commands. The native capture sequence keeps the actual wild Pokémon and records its Safari Ball. Throws use the park allowance and leave the bag untouched. If both the team and the PC are full, the player receives a warning before battle.

The trainer stays visible as in FireRed and LeafGreen. See `SafariHandleDrawTrainerPic`, `SafariHandleIntroTrainerBallThrow` and `HandleInputChooseAction` in the local `pokefirered` reference at `ce6406d`, `src/battle_controller_safari.c`. Eidos places Black’s animated trainer in the near-side trainer slot (MCSS position 8). The camera moves independently. The capture close-up hides the trainer as the camera crosses that slot, then restores the idle pose. Bait and rocks travel from the projected trainer sprite to the wild opponent. In the single-screen view the command prompt also shows the remaining balls. The bait and rock use Black’s Oran Berry and Hard Stone icons.

Capture and escape follow Red’s full-health rules using Black’s species data. Two random DV bytes approximate Red’s HP and Speed. Bait halves the catch rate and quarters the escape threshold. Rocks double both. Each throw adds 1–5 turns and cancels the opposite mood. The timer ticks before the escape roll. Expiring anger resets the catch rate, while expiring bait leaves the penalty in place. See `engine/battle/safari_zone.asm`, `engine/battle/core.asm` and `engine/items/item_effects.asm` in the local Red reference.


| Sector | Finding |
| --- | --- |
| Centre | Plant on the island |
| East | Healing, Max Potion, Carbon, TM37 |
| North | Protein, TM40 |
| West | Max Potion, TM32, Max Reminder, Gold Tooth |

Each pick-up has its own indicator. A full bag leaves the Ball in place.

## Rewards

- The Dent of Or is in (46, 73) to the west. Its collection is active `gotGoldTeeth`. The Secret House has a separate entrance in (31, 69). The host of room 688 gives the HM03 and activates `gotHM03`. Surf requires the Soul Badge and a Pokémon who knows the ability.
- In house 622, the keeper proposes to take over the Gold Teeth. The withdrawal activates `gaveGoldTeeth`. The distribution of the HM04 activates separately `gotHM04`. If the Bag is full, talk to the keeper enough.
- To clear the Super Bonbon, place in (3, 9) and push the rock northward. It takes the Badge Prism and a Pokémon out of egg that knows Strength. The rock returns to its initial position. The Super Bonbon remains acquired.

## Sources and verification

- In the local reference `pokered`, see `scripts/SafariZoneGate.asm` (routines `SafariZoneGateWouldYouLikeToJoinScript` and `SafariZoneGateLeavingSafariScript`), `scripts/SafariZoneSecretHouse.asm` (`SafariZoneSecretHouseFishingGuruText`) and `scripts/WardensHouse.asm` (`WardensHouseWardenText`) See also the four sectors `data/wild/maps/SafariZone*.asm` and `data/maps/objects/SafariZone*.asm`.
- The [Safari tests](../mods/kanto/tests/safari.lua) cover tickets, failed transfers, the four encounter tables, full storage, visit limits and rewards. The [rule tests](../mods/kanto/tests/safari_rules.lua) cover the capture and flight thresholds, stacking and mood expiry.
- [Native battle recording](../build-atlas/safari/capture/capture.mp4). A disposable save starts with a ticket and one party member. Fixed draws select Chansey and exercise bait, a rock, a successful catch, the Pokédex and the return to the park.
- Wave 8 Eidos captures use independent departures. They check the three passages between sectors, guides, the four actions, the captures in the team and the PC, the two limits, the pick-ups, the HMs and the rock. They do not cover swimming to the island, the continuous journey in one visit or the recovery after backup. The reception text remains visible in the capture even when the engine without window omits the object animation.

## Access to the island by Surf

In the centre of the Safari Zone, the southern channel connects (78, 90) to the shore (78, 87). As the Peptic rises from a tile, it is to the right of the player. The lateral banks remain closed.

[Single screen crossover and pickup](../build-atlas/vague-dette/cartes/safari.mp4). Real-speed silent capture on a copy of the demo, with Tortank, HM03 and Soul Badge prepared. The Safari visit counter is initialized for the test.
