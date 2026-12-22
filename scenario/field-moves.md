# Field capacity in Kanto

[Back to the course](walkthrough.md) · [Authorizations and animation](../mods/kanto/field_moves.lua) · [Destinations for Fly](../mods/kanto/fly.lua)

## References and behaviour

In Red and Blue, `engine/menus/start_sub_menus.asm` → `.choseOutOfBattleMove` distributes the checks between `.cut`, `.strength`, `.flash`, `.surf` and `.fly`. `engine/items/town_map.asm` → `BuildFlyLocationsList` consult the cities visited. Kanto keeps the five badges of the [Progress table](walkthrough.md). The dialogues added in the mod are original texts in English.

In Black, [the team menu](../aletheia/src/game/ov091/pokelist.c) looks for the field capabilities learned. The [field inspections](../aletheia/src/game/ov010/move_pokemon.c) then select the script of the ability or travel. The name of some decompiled functions can be misleading. The menu command 15 corresponds to Fly, the index 4 of the controls and case 15 of `EVENT_FIELD_PROCLINK_ReturnPokeList` which normally opens the Unova card.

- Eidos consults `move.known` when searching in front of the player, in the scripts and in the team menu. In the latter, site 2 controls a capacity already known. The absence of the badge masks the command. This mechanism does not change any attack in combat.
- For Cut, Strength and Flash, Kanto interactions check the conditions, ignore the eggs and name the first competent teammate. After confirmation, `StartFieldMoveCutIn` launches [native animation](../aletheia/src/game/ov021/fld3d_ci.c) of this Pokémon. The animation finished, Cut releases the tile from the tree. Strength moves the rock with `Q.walk`. The game only activates a slab or a fall after having controlled the arrival of the rock.
- Flash passes through Black's TM70 and Boulder Badge. The dark mask is lifted from the beginning of the animation to let see the Pokémon. Both floors share the same state as long as the player stays in the Rock Tunnel.
- Surfing maintains the dialogue, animation and native movement on the navigable shores. Soul Badge and a Pokémon who knows Surf are necessary.
- Fly opens the same native card as in Unova from the team menu. Kanto provides [Kenon's background and landmarks](../maps/README.md), descriptions and arrivals. The game manages the cursor, selection, zoom, return, confirmation and start and finish animations. If regional resources are missing, the mod offers a backup list.

## Verification of capacity

- `moves.canUseFieldMove` checks the badge for each capacity managed by Kanto. The engine retains its decision in the areas without rule.
- `moves.user` applies this rule before looking for an eggless Pokémon that knows the ability. Fly's emergency menu checks the chosen member.
- The boundaries of the map are common to [Kenon and Eidos](../maps/region-limits.json). Field `native` refers to the map of the cartridge. Each region declares the areas of which it owns.

## Card Trainer and badges

- The [Kanto registry](../mods/kanto/region.lua) combines Kenon areas with Pokédex, badges, field clearances and Fly destinations.
- The Trainer card opens the player's area case. The champions' portraits pass in colour when they get their badge. Kanto uses the mod's VS busts. Unova reads the portraits of the box of the version of the loaded game.
- With several accessible areas, L and R scroll through the enclosures. The choice remains local to the Trainer Card. It does not change Fly's rights or the badges used in the field.
- The [Single screen test](../eidos/tests/kanto_card.py) compares the contents of the case before and after each change. Option `--second-region` adds Unova in a temporary copy. The standard test keeps Kanto alone.

## Inter-regional travel

- The scenario records only Kanto. No journey or zone change unlocks Unova. The L and R keys therefore do not change region.
- The engine retains [multi-region register](../eidos/docs/lua-quests.md). The pilot Eidos injects a second region into a temporary copy of the mod to check flights in both directions.
- The following videos illustrate the engine with test regions. They do not represent the progress of the scenario.
- When the change of region is allowed, the name of the region appears between L and R. The indicator uses the font of the map. It is located in the heading in [single screen](../build-atlas/carte/regions-lr/one.mp4) and near the zoom in [Double screen](../build-atlas/carte/regions-lr/cross.mp4). Both essays start from Pallet Town with Renouet already released on a copy of the demo.
- [Round trip to Eidos](../build-atlas/carte/regions/round.mp4) with test transfer from Pallet Town to Renouet, then two flights in the same part. [Locked departure](../build-atlas/carte/regions/locked.mp4), [consultation from the Bag](../build-atlas/carte/regions/bag.mp4), [temporary blocking](../build-atlas/carte/regions/policy.mp4) and [third test region](../build-atlas/carte/regions/third.mp4) complete the control. The third card reuses the Kanto background and a League marker. The catches are silent and at real speed on a copy of the demo with team, badge and HM prepared.

## Destinations for Fly

The `flyTowns` field keeps a stable bit per destination. Pallet Town is available from the start. Entering a city unlocks its destination. The current city remains searchable but cannot be used as a destination. The maps of the interiors, the Safari Zone, the caves and the Sevii Islands do not trigger this selector. The matrix coordinates place the player a tile south of the house, the Pokémon Center or the League. Check [Origins](../maps/zones.json) and the doors of the [plans](../maps/plans) before moving an arrival.

## Checks

- [The backup path](../eidos/tests/kanto_journey.py) uses two single screen launches on the same temporary profile. After the duel against Calvin, the test assigns the Thunder Badge and triggers the save of the Hall of Fame. Upon re-launching, he checks the duel, badge and visits, then uses Fly to the Indigo Plateau.

- The return to the field after the animation is limited to 600 controls. In case of failure, the script abandons the movement or modification of obstacle. [The Lua test](../mods/kanto/tests/field_moves.lua) voluntarily keeps the terrain unavailable. [Cut in front of Vermilion's Gym](../build-atlas/vague-dette/scenes/cut.mp4) shows the success on a single screen, without sound and at real speed. The Cascade Badge, the HM01 and the Pokémon knowing Cut are prepared on a copy of the demo.

- In a single screen, [Kanto alone](../build-atlas/vague-regions/audit/kanto.mp4) keeps the same case after R. The [Two-region test](../build-atlas/vague-regions/audit/carte.mp4) injects Unova into a copy of the mod and checks the return to the original case with L.
- The [Thunder Badge and Fly test](../build-atlas/vague-regions/audit/vol.mp4) asks twice for the same badge and then reloads the register. He checks that Roucarnage can use Fly, that Surf remains masked and that the player arrives at the Indigo Plateau. The demo copy contains the HM02 and the eleven destinations visited. The three captures are silent and at real speed.

- `lua mods/kanto/tests/field_moves.lua` checks the five authorizations on the three entry points, eggs, waiting for animation, refusal and cancellation of Fly, and then choosing the right teammate. The tests of the Rock Tunnel, Victory Road, Seafoam Islands, Safari and Vermilion cover the map-specific effects.
- [Eidos pilot](../eidos/tests/kanto_pilot.py) checks that Roucarnage can use Fly and does not see Surf without permission. From Pallet Town, he selects twice the Indigo Plateau in (62, 83) and checks the arrival in (16, 12) in area 754.
- [Card and Fly in Eidos](../build-atlas/carte/vol/kanto.mp4) shows the flight to the League, the zoom, the return, the refusal for an unvisited city, the flight to Viridian City and the map from the Bag. The tests use a copy of the demo with team, badge, HM and tour prepared. The video is silent, at real speed.

### Archive before integration of the native map

- [The five capabilities](../build-atlas/vague-tech/cs/capacites.mp4) were filmed in Eidos on a copy of the demo. The team, HMs and badges were prepared for each trial. The eleven destinations are declared visited for the Fly trial. The catches are silent and at real speed. [Surfing from the team menu](../build-atlas/vague-tech/cs/surfmenu.mp4) completes the shore test.
- [Complementary checks](../build-atlas/vague-tech/cs/verifications.mp4) with the last destination, cancellation, refusal without badge, the two other types of rock and the eleven tiles tested by direct arrival. The complete journeys from the menu were filmed for Viridian City and the Indigo Plateau. The other cities were subject to a position check. Not all the other trees and banks were filmed.
