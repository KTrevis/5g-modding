# Kanto Progression

[Ascenseurs et ferry](transports.md)

[Inventory of field and combat sprites](sprites/README.md) · [HGSS correspondence per placement](sprites/hgss.csv)

Follow Red and Blue from the opening scene to Cerulean Cave. The middle badges and side trips can be completed in a different order. Each guide separates Gen I events from checks in Gen V. The [223 map guides](maps/README.md) link script IDs to English dialogue and its variants. See also [shared interactions](shared-interactions.md) and [dialogue choices](maps/choices.md).

## Red and Blue Fidelity Check

- [Eidos video, 3 min 36 s](../build-atlas/fidelite/Kanto.mp4). The footage is silent and plays at normal speed. The edit cuts battle turns and repeated interactions. The links below open the full local recordings.
- [PC](../build-atlas/fidelite/pc/pc.mp4), [Oak](../build-atlas/fidelite/chen/chen.mp4) and [Weedle](../build-atlas/fidelite/aspicot/aspicot.mp4). The PC memorizes the Potions deposited and removed. The first Potion remains available on the old saves that did not remove it. The old man shows the capture on the map with his own resources.
- [First cabin on the S.S. Anne](../build-atlas/fidelite/cabine/cabine.mp4), [Cut](../build-atlas/fidelite/coupe/coupe.mp4), [Ghost without the Silph Scope](../build-atlas/fidelite/fantome/fantome.mp4) and [Strength](../build-atlas/fidelite/force/force.mp4). The other fifteen battles of the ship were simulated in Lua. The sixteen placements were checked in Eidos.
- Pokémon Mansion journals from [5 July](../build-atlas/fidelite/journal/journal.mp4), [10 July](../build-atlas/fidelite/journal2/journal2.mp4), [6 February](../build-atlas/fidelite/journal3/journal3.mp4) and [1 September](../build-atlas/fidelite/journal4/journal4.mp4). They link the discovery of Mew in Guyana to the loss of control of Mewtwo.
- [Giovanni](../build-atlas/fidelite/boss/boss.mp4) explains his project to rebuild Team Rocket. After the TM, talk to him again to see his dissolution and departure. [Blue and Oak](../build-atlas/fidelite/champion/champion.mp4) restore the role of trust and affection towards the Pokémon. The English dialogues remain adapted.
- Only capture retires [Zapdos](../build-atlas/kanto-polish/rematches/zapdos.mp4), [Articuno](../build-atlas/kanto-polish/rematches/articuno-ko.mp4) or [Mewtwo](../build-atlas/kanto-polish/rematches/mewtwo-capture.mp4). Interact again immediately after fleeing or knocking out the opponent. After a loss, return from the Pokémon Center.
- Each catch uses a copy of the demonstration backup and a teleportation start. The test partner is Mewtwo level 100. The starter choice is Bulbasaur. The badges, the optional victory of Route 22, stage 5 of the League and the title are prepared according to the scene. The shots do not constitute a continuous part.

## Reading path

| Step | Guides | What to track |
| --- | --- | --- |
| 1 · Start | [Prologue and rival](rival.md) → [Pallet Town](pallet-town.md) | Record the player and rival names. Choose a starter, watch Blue and Red take the other two, then battle Blue. Keep the choice for later encounters. |
| 2 · Parcel | [Route 1](route-1.md) → [Viridian City](viridian.md) → [Laboratory](pallet-town.md#delivery) | Receiving the Pokédex opens the northern exit. The Town Map is optional. |
| 3 · First badge | [Route 22 optional](route-22-early.md) → [Route 2, Viridian Forest and Pewter City](pewter.md) | Before Brock, you can challenge Blue on Route 22 and Red at the north gate of Viridian Forest. |
| 4 · Fossil | [Routes 3 and 4, Mt. Moon](mt-moon.md) | The chosen fossil determines which Pokémon the Cinnabar Lab can revive. |
| 5 · Ticket | [Cerulean City](cerulean.md) ↔ [Routes 24 and 25, Bill](cerulean-cape.md) | Collect the ticket to move the guard. Misty's Gym is independent of this scene. |
| 6 · Cut | [Routes 5 and 6](passages.md) → [Vermilion and S.S. Anne](vermilion.md) | Board with the ticket. [Battle Red on the bow or Blue upstairs](ss-anne.md#choix-du-rival), then get Cut. |
| 7 · East | [Route 11, Diglett's Cave, Routes 9 and 10](rock-tunnel.md) | Take the optional detour for Flash. Cross Rock Tunnel to Lavender Town. Return with Surf to reach the Power Plant. |
| 8 · Hideout | [Routes 8 and 7](passages.md) → [Celadon City](celadon.md) | Bypass Saffron City via the Underground Path. Defeat Team Rocket in the hideout to get the Silph Scope. |
| 9 · Tower | [Lavender Town and Mr. Fuji](lavender.md) | Rescue Mr. Fuji to move the guard at Silph Co. Collect the Poké Flute separately. |
| 10 · Occupation | [Guards](passages.md) → [Saffron City, dojo and Silph](saffron.md) | Give the guards a drink to enter the city. Free Silph Co. to open the Gym. The dojo is optional. |
| 11 · South | [Routes 12 to 18](routes-12-18.md) → [Fuchsia City and Safari Zone](fuchsia.md) | Wake either Snorlax to take the eastern or western route. Get Surf and return the Gold Teeth for Strength. |
| 12 · Island | [Routes 19 and 20, Seafoam Islands](seafoam-islands.md) or [Route 21 and Cinnabar Island](cinnabar-island.md) | Both routes lead to Cinnabar Island. The Secret Key in the [Pokémon Mansion](pokemon-mansion.md) opens [Blaine's Gym](cinnabar-gym.md). |
| 13 · Eighth badge | [Back to Viridian City, Routes 22 and 23, Victory Road](victory-road.md) | Collect the other seven badges, beat the final Gym Leader and pass the badge checks. |
| 14 · League | [Indigo Plateau and Hall of Fame](league.md) | Defeat the Elite Four and the Champion. The Hall of Fame record counts toward the National Pokédex. |
| 15 · [Sevii Islands](sevii.md) | [FireRed scenario](sevii-islands.md) | Visit Bill after Blaine. Finish the first trip, become Champion and show Oak 60 caught Kanto species. Return the Ruby and Sapphire to Celio. |
| 16 · Optional objectives | [Cerulean Cave and Diploma](postgame.md) | Cerulean Cave requires a League victory and the link to Hoenn. The diploma depends only on the species obtained. |

## Non-combat capabilities

In `engine/menus/start_sub_menus.asm`, a badge unlocks a field move. A party member must also know the move. The mod no longer requires the HM in the Bag. See [Gen V field move checks](field-moves.md).

| Move | Where to get it | Badge |
| --- | --- | --- |
| Flash | [Route 2 Assistant](rock-tunnel.md) | Boulder · Pewter City |
| Cut | [S.S. Anne Captain](vermilion.md) | Cascade · Cerulean City |
| Fly | [Route 16 house](routes-12-18.md) | Thunder · Vermilion |
| Strength | [Safari Zone Warden](fuchsia.md) | Rainbow · Celadon City |
| Surf | [Safari Zone Secret House](fuchsia.md) | Soul · Fuchsia City |

## Status of the Gen V mod

See [Lua API coverage](lua-audit/README.md) and [map requirements](lua-audit/maps.md).

See [Eidos audit](lua-audit/eidos.md) for the SDK capabilities, the risks reproduced and tests that need improvement.

The [mod](../mods/kanto/main.lua) covers the twelve waves up to the Cerulean Cave. The opening quests track the meeting with Oak, the starter, the duel and the parcel. The [events in Viridian City](../mods/kanto/viridian.lua), the [Viridian Forest](../mods/kanto/forest.lua) and [Pewter City](../mods/kanto/pewter.lua) also record their own indicators. The dialogues are in English. The name of the player comes from Gen V.

- The PC allows to deposit and remove Potions. The old man shows the capture of Weedle on the map. The shop keeps the Gen V catalog.
- The [choice of starter](rival.md#gen-v-backup-risk) persists with the new saves. If an old save no longer contains this choice, the game asks it before the bridge duel.
- Kanto's TM34 occupies the first free location, TM96 in the Bag. Object 628 duplicates TM 361 without modifying it. Compatibility bit 101 allows Patience for 145 species of Kanto compatible with Gen I. Chenipan, Chryssteel, Weedle, Cocofort, Magikarp and Ditto remain excluded.
- The complete scenes, the portraits of the trainers, the returns after defeat and the recovery after backup remain to be checked in the game. The museum, Flash and the exchange of Route 2 remain to be dealt with.

### Second wave

- [Mt. Moon](mt-moon.md) — The [Routes 3 and 4 and the cave](../mods/kanto/moon.lua)s record wins, rallies, Magikarp's purchase and the chosen fossil.
- [Cerulean City](cerulean.md) — The [duel to the bridge, gym and burglary](../mods/kanto/cerulean.lua) uses independent states. Misty can give the badge before or after the meeting with Bill.
- [Cap of Cerulean City](cerulean-cape.md) — The [Bridge, Routes 24 and 25 and Bill](../mods/kanto/cape.lua) leads to the ticket. Only its distribution moves the guard in front of the burglary house.
- The [objects](../mods/kanto/items.lua),629 to 635 duplicate native data. The S.S. Anne's note takes the model 456. The TM97 to TM102 locations teach Ultimapoing, Cyclone, O Bulls, O-Pistole, Atlas Frappe and Cage Éclair respectively. The 102 to 107 bits take over the compatibility of the 151 species of Kanto. Tunnel uses native TM28. The original objects remain intact.
- The Eidos trials cover separate scenes. The full walk crossing remains to be checked. Brock, Misty and Lt. Surge each have their own field sprite, VS headband and combat portrait. The grunts use both uniforms and portraits HGSS. The recruiter of the Pont Nugget keeps his civilian outfit on the bridge and wears his uniform in combat.

### Third wave

- [Passages](passages.md) — The [Route 5 Day Care](../mods/kanto/passages.lua) offers breeding as soon as you arrive. Routes 5 and 6 also provide access to the SPOT trade and the Underground Path. Saffron City's four stations share their authorization.
- [S.S. Anne](ss-anne.md) — The [banknote control](../mods/kanto/ship.lua) precedes the duel of the rival and the distribution of Cut. The landing closes the port if the master has given the HM01.
- [Vermilion](vermilion.md) — The [fisherman, Fan Club and Cycle Store](../mods/kanto/harbor.lua) is optional. The Cascade Badge and a partner with knowledge of Cut allow to clear the door of the Gym. The [two locks](../mods/kanto/vermilion.lua) give access to Lt. Surge, Thunder Badge and TM24.
- The 636 bicycle voucher duplicates the 629 ticket data and retains its icon. Native objects 420, 445, 450 and 351 are used for Cut, cane, bike and Thunder. The original objects remain intact.
- The Eidos controls cover separate scenes. The continuous crossing of Route 5 to the Thunder Badge remains to be checked.

### Fourth wave

- [Diglett's Cave's turn](detour.md) — Since Vermilion, the assistants of Routes 2 and 11 check respectively 10 and 30 species obtained. Flash and the Cherch'Objet remain optional.
- [Routes 9 and 10](routes-9-10.md) — Cut opens the way from Cerulean City. The TM30 Teleport uses the new object 637, a copy of the native TM29. The mod assigns it the internal machine 103 and capacity 100. Kanto species compatible with the TM29 can learn that.
- [Crossing the Rock Tunnel](rock-tunnel-crossing.md) — The two floors share their lighting up to the exit to Route 10. The road continues south towards Lavender Town.
- [Central](rock-tunnel.md#optional-central) — The detour by the river awaits Surf. The meetings of the Power Plante do not condition the continuation.

### Fifth wave

- [Routes 8 and 7](routes-8-7.md) — From Lavender Town, the east-west subterranean makes it possible to reach Celadon City without opening the Saffron City stations. The two shrubs on Route 8 only block access to herbs.
- [Celadon City](celadon.md#fifth-wave-in-eidos) — The store's beverages can be used by guards or for three exchanges on the roof. Riposte's residence, restaurant and gift remain independent.
- [Gym](celadon-gym.md) — Cut gives access to the seven trainers and Erika. Rainbow Badge and TM21 are not required to explore the den.
- [Casino and den](hideout.md) — The guard of the poster, the key of the elevator and the two guards of the office precede the duel against Giovanni. After the duel, you still have to pick up the Silph Scope. The suite at Lavender Town can check the object 639.

### Sixth wave

- [Entrance of the Tower](tower-entrance.md) — Blue can be faced before Celadon City. Before rescuing Mr. Fuji, visit Red by the graves on 2F and return to the girl downstairs.
- [Floors 3F to 6F](tower-floors.md) — Thirteen exorcists, eight objects and four 5F care tiles.
- [Spectres and stairs](lavender.md#sixth-wave-in-eidos) — The Silph Scope of the den reveals Marowak. Only victory frees the passage.
- [Mr. Fuji](tower-fuji.md) — After the three grunts, the return to the refuge moves the guard of the Silph. Talking to Mr. Fuji gives the Poké Flute (644). The flute will serve on Routes 12 and 16.

### Seventh wave

- [Saffron City and dojo](saffron-city.md) — Mr. Psy's dojo and donation are accessible during the occupation. The choice of Kicklee or Tygnon is final after a successful donation.
- [Silph](silph.md) — The rescue of Mr. Fuji opens all four accesses. The Card Key of the 5F opens the floor controls. The route to the Presidency passes through two slabs, to the 3F and then to the 7F.
- [Red, Blue and Giovanni](silph.md) — Team up with Red and Blue against Ariana, Archer and Petrel in a Triple Battle on 7F. Defeat Giovanni alone on 11F to free the city. Lapras and the Master Ball are two separate gifts.
- [Saffron City Gym](saffron-gym.md) — The transporters drive to Sabrina, the Marais Badge and the TM46. The Copier exchanges a Doll Poké for the TM31.

### Eighth wave

- [Snorlax](routes-12-18.md) opens the two paths independently. Poké Flute comes from Mr. Fuji.
- [Pontions](docks.md) and [Cyclable Track](cycling-road.md) connect Routes 12 to 18 to Fuchsia City. Only the runway requires bicycles.
- [Fuchsia City](fuchsia.md) gives access to the Super Cane, the six labyrinth trainers, Koga, the Soul Badge and the TM06.
- [Safari Zone](safari.md) allows you to get Surf in the Secret House and bring the Gold Teeth back to the Guard for Strength. The park and the Gym are independent.

### Ninth wave

- [Route 21](cinnabar-island.md) connects Pallet Town to Cinnabar Island. The other access passes through [Routes 19 and 20 and the Seafoam Islands](seafoam-islands.md) from Fuchsia City.
- On the island, Gate 3 leads to [Manor](pokemon-mansion.md). Statues and falls allow to reach the Secret Key in the basement. Restoring fossils in the laboratory is optional.
- Door 4 leads to [Blaine's Gym](cinnabar-gym.md). Control is on the presence of the key in the Bag. The six quizzes precede the fight for the Volcano Badge and TM38.

### Tenth wave

- The [Eighth badge](victory-road.md) route connects [the Gym of Viridian City](viridian-gym.md) to [Route 22](route-22.md). The optional duel before Brock shares this path with the return after the Earth Badge.
- The station controls the Badge Roche. The [Route 23](route-23.md) controls the other seven badges and requires a crossing with Surf.
- The two sectors of Route 23 communicate by the [Three floors of Victory Road](victory-road-floors.md). The south gate joins the 1F and the north gate joins to the first floor.

### Eleventh wave

- The eight plans of [League](league.md) occupy areas 754 to 761. [Indigo Plateau and its hall](indigo-plateau.md) connect Route 23 to the Elite Four. The player can take care of himself and make his purchases before presenting his eight badges.
- The four rooms of the [Council](elite-four.md) pass in order. A defeat returns to the hall. An intermediate backup allows to resume in front of the next opponent.
- The [duel against the Master](champion.md) adapts Blue's team to the starter. After the win, Oak accompanies the player to the Hall of Fame.
- At [Hall of Fame](hall-of-fame.md), the confirmed backup validates the permanent title. The recovery takes the player back to his home in Pallet Town.

### Twelfth wave

- The [Cerulean Cave](cerulean-cave.md) opens after saving the title of Master. Surf connects Route 24 to Cerulean City and then gives access to the galleries and the island of the basement.

For each connection, compare the matrix origins before and after compilation. A move of matrix 255 also changes the absolute coordinates used by the early scenes. Replay the tests on both sides of each link.

## Local references

The `$kanto-scenario` personal skill uses two clones shared between the worktrees under `~/.local/share/5g-modding/references/`. All ASM paths of the maps start from pokered. JSON Gen III card paths start from pokefirered.

| Folder | Use | Reference revision |
| --- | --- | --- |
| [pokered](https://github.com/pret/pokered/tree/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7) | Red/Blue script and English texts | `1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7` |
| [pokefirered](https://github.com/pret/pokefirered/tree/ce6406d8c2eaf46d543c8a2606de0c3cb1951982) | Geography of Red Fire/Green Leaf | `ce6406d8c2eaf46d543c8a2606de0c3cb1951982` |

To reinstall an absent reference, replace the two values with those in the table. Check the result before comparing the sheets. Do not overwrite an existing clone.

```sh
repo=pokered
revision=1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7
dest="$HOME/.local/share/5g-modding/references/$repo"
git clone --filter=blob:none --no-checkout "https://github.com/pret/$repo.git" "$dest" &&
  git -C "$dest" checkout --detach "$revision"
git -C "$dest" rev-parse HEAD
```

## Verification

From the root, start simulations with `for test in mods/kanto/tests/*.lua; do lua "$test" || break; done`They simulate engine services.

[office test](../eidos/tests/kanto_pilot.py) takes arguments `--game`, `--save` and `--data`. He uses a copy of the demo backup in zone 391. He controls objects 628 to 636 in the Bag, Patience on Bulbasaur and the six new TMs on Mew. Magikarp cannot learn any of the seven TMs. He also checks the continuity of Oak's escort on both tracks. He then places the player in front of the seller of Route 1, checks Potion's unique donation and controls the presence of 14 actors on five maps. The teleports of this trial do not validate the journeys on foot between the zones.
