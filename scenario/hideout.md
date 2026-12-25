# Casino and hideout of Celadon City

The [Celedon City card](celadon.md#casino-and-roost-rocket) lists scripts and reference lines. The [Lua module](../mods/kanto/hideout.lua) uses the original mod and dialog designs in English. The Coin Case is optional for hideout progression.

## Game Corner floor

The supplied HGSS atlas (`gen4-johto`, `celadon-game-corner`, area, 512 × 512) shows a central green table, benches and patterned rugs. The [comparison](../build-atlas/casino/comparison.png) shows HGSS on the left and the expanded room on the right, both north up at different scales. Kenon draws the staircase in its open state. The live scene hides it until the switch is pressed.

The custom floor, reel cabinets, counters and playing cards use two 16-colour sheets. Each `room.arcade` entry starts at its northwestern tile. A table occupies 4 × 2 tiles. Slots and counters occupy 4 × 1. The 777 poster sits flush against the north wall. Its anchor is the blocked wall tile, so it leaves the whole aisle open. Two aisles connect the entrance with the guard. The door and staircase keep their original coordinates.

[Casino interactions](../mods/kanto/casino.lua) add seven people. The regular wears the black hat from Dragoon’s supplied HGSS sheet 79, assigned to Black code 129, unused by map placements. The original sprite texture is preserved. The other guests use Black sprites. The [slot screen](../mods/kanto/slot_screen.lua) combines the Japanese HeartGold cabinet, animated painter and reels on one screen. Eidos renders the native keycaps and labels. See the [asset inventory and rebuild instructions](casino/README.md).

Get the Coin Case at the restaurant. The [cashier](../build-atlas/slots/cashier/cashier.mp4) gives ten coins once and sells 50 or 500 coins at 20 each. At a [machine](../build-atlas/kanto-hgss-audio/slots/slots.mp4), press left or right to bet one, two or three coins. The center line opens first, then the outer rows, then both diagonals. A or down starts the spin. Press A separately for each moving reel, from left to right. X buys 50 coins after confirmation. B exits or cancels. Leaving a replay or bonus requires confirmation.

Three sevens start 15 bonus rounds. Three Poké Balls start eight. Each round costs one coin. Match the starter shown on the right. Some reels lock automatically in the early rounds. The [bonus demonstration](../build-atlas/kanto-hgss-audio/jackpot/jackpot.mp4) uses controlled starting positions and a fixed Chikorita target to show the jackpot, a successful match and the exit prompt. The normal demonstration uses random starting positions. Both use a disposable save with a Coin Case, 180 coins and 12,000 in cash.

The [Prize Exchange](../build-atlas/slots/exchange/exchange.mp4) next door offers six Pokémon and two TMs. It debits coins after successful delivery. The recordings use separate test saves with the Coin Case. See [Lua coverage](../mods/kanto/tests/casino.lua) for cancellation, payout and delivery failures.

## Access and progression

The second grunt of the SS1 (`hideoutRocket3`) looks eastward since (6,16). The tiles (7,16) and (8,16) are free. The furniture to the south blocked the two old detection tiles. The range of two tiles and the direction follow `RocketHideout1TrainerHeader1` and the second grunting of `data/maps/objects/RocketHideoutB1F.asm`. The [Lua test](../mods/kanto/tests/hideout.lua) has been in the axis since (8,15). The [single screen duel](../build-atlas/vague-dette/scenes/rocket.mp4) shows the signal, the step of the grunt and the victory at real speed, without sound. The demo copy has a Mewtwo level 90 and access to the prepared den.

1. At the [Game Corner](../maps/plans/celadon-casino.json), defeat the guard at (9, 4), then stand on his former tile and face north to examine the 777 poster at (9, 3). The button makes the hidden staircase slide out of the east wall. Declining leaves it hidden and both approaches blocked.
2. Cross the [B1F](../maps/plans/celadon-rocket-b1f.json) from west to east. At [B2F](../maps/plans/celadon-rocket-b2f.json), bypass the bulkheads from south to reach the second staircase in (22, 5). The carpets lead the arrow player to a golden square.
3. On [SS3](../maps/plans/celadon-rocket-b3f.json), pass to the west and then south. The second staircase in (16, 21) leads to the western sector of [SS4](../maps/plans/celadon-rocket-b4f.json). Win the mechanic in (12, 8), talk again and take the capsule he leaves. The script distinguishes the victory, the fall of the key and its reception.
4. Go back to SS2 and cross the carpets southeast. The Elevator Key (638) allows you to reach the cabin from SS1 or SS2. In [the cabin](../maps/plans/celadon-rocket-elevator.json), select B4F in the [floor menu](transports.md) and walk south through the central doorway to reach the east side of SS4.
5. The two guards in (18, 16) and (21, 15) each command a lock. To defeat them in any order frees the passage. To challenge Giovanni in (21, 11), then to collect the Silph Scope (639) for the [Pokémon Tower](lavender.md). A defeat keeps the guards already defeated.

## Poster switch

In `pokered/scripts/GameCorner.asm`, `GameCornerPosterText` plays the switch and entrance sounds, sets `EVENT_FOUND_ROCKET_HIDEOUT` and replaces the map block. The Gen V script keeps its confirmation prompt. It hides the stair model on entry until `hideoutOpen` is set. The guard battle rebuilds the scenery without a zone change. On victory, the script hides the model again and blocks both approaches before the guard speaks. The native warp stays at (18, 5).

On confirmation, the camera pans east. The stairs slide out from the back wall, then the script clears (17, 5) and (17, 4). After the message, the camera returns to the player. The switch still works if another mod owns the camera. Returning to the casino or checking the poster again does not replay the reveal.

## Choice of mod

- The [backup fields](../mods/kanto/hideout_fields.lua)s distinguish the twelve grunts, the chief, the accesses and the objects. A full bag leaves the capsule in place. The control of the elevator carries on the key actually present in the Bag.
- Native transport tiles have priority over collisions. The script blocks the approach tiles. The arrow grid on both floors follows the signposts of the planes. The movement keeps the Gen V march. As in the Viridian City Gym, the sprite of the player turns on itself during the journey and resumes its orientation at the stop.
- The SS1's fifth grunt is held in the reserve in (15, 28).Beyond the first block of 32 tiles, its creation remained pending upon arrival from the casino, which also prevented other interactions.
- The [casino teams](maps/GameCorner.md#teams) and [B1F](maps/RocketHideoutB1F.md#teams), [B2F](maps/RocketHideoutB2F.md#teams), [SS3](maps/RocketHideoutB3F.md#teams) and [SS4](maps/RocketHideoutB4F.md#teams) use documented species and levels, with mod capabilities. The twelve grunts alternate the two HGSS uniforms, with sprite/class 109/39 and 112/77 couples. Giovanni uses the [field sprite provided](../maps/plans/giovanni.png), code 185. Its headband and portrait at the foot of class 22 come from HGSS.
- This module deals with progress to Scope. Casino games and sub-basement secondary objects are not included.

## Verification

[The guard and wall poster in Eidos](../build-atlas/kanto-polish/stairs/stairs.mp4) shows the battle, refusal, switch activation, staircase and walk into B1F at normal speed on one screen. The test starts in front of the guard with a level 90 Mewtwo. The [short clip](../build-atlas/kanto-polish/stairs/switch.mp4) starts at the poster. Lua tests also cover the field reset after battle, cancellation, reloading and an unavailable camera.

From the root, launch `lua mods/kanto/tests/hideout.lua` and `lua mods/kanto/tests/parcel.lua`. The first control includes the rejection of the button, defeats, both switches, the full bag, backup covers and change of direction of the carpets.

The Eidos assembly is located in `build-atlas/vague5/repaire/Repaire.mp4`. It assembles independent sockets on temporary copies, with previous access prepared and Mewtwo level 75 for the duels. The fights are accelerated to 250 game images per second. The rest is read at 45 game images per seconds, with a slow down to 14 when the two capsules appear. The continuous course, defeats, bag full and reloads do not appear in the assembly.
