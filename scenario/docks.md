# Roads 12 to 15 · The pontoons

The [route east to Fuchsia City](routes-12-18.md) does not demand bicycles or victory over the Snorlax of Route 16. The script of [Fuchsia City](../mods/kanto/fuchsia.lua) manages both SnorlaX. On Route 12, it frees the bridge in (268, 258) and (269, 258). The post of Route 11 reads the same state `clearedRoute12Snorlax`.

## Pathways and Awards

| Area | Where to go | Result |
| --- | --- | --- |
| [Route 12](maps/Route12.md), 524 | From Lavender Town, cross Post 714. Route 11 leads just north of Snorlax. | Seven duels. Hyper Potion hidden in (258, 255). TM16 Jackpot on the island in (272, 223). |
| [Belvedere](maps/Route12Gate2F.md), 715 | Talk to the young woman by the window. | TM39 Meteors. The windows overlook the fishermen and the Pokémon Tower. |
| [Fisherman's house](maps/Route12SuperRodHouse.md), 525 | South of Snorlax, accept the fisherman's proposal. | Mega Canne. A refusal leaves the proposal open. |
| Route 12 south | Use Cut west of the pontoons with both optional plugs. | Iron in (262, 286) and access to tall grasses. |
| [Route 13](maps/Route13.md), 527 | Follow the fences west and then south. | Ten duels. Calcium hidden to the left of the panel in (210, 335), PP Plus in (201, 337). |
| [Route 14](maps/Route14.md), 530 | Follow the elbow westward. | Six bird specialists and four bikers. |
| [Route 15](maps/Route15.md), 533 | Joining post 716 by the lower road. The upper road leads to TM20. | Ten duels. Cut one of the two trees at the end of the cornice to reach Rage in (141, 368). |
| [Fuchsia City Post Office](maps/Route15Gate2F.md), 717 | Control the Pokedex upstairs. | The assistant gives the Multi Exp from 50 species of Kanto captured. |

The distribution depends on the addition to the Bag. The player can try again after a refusal, an impossible reading of the Pokédex or a full bag. Cash 1 to 151 count even after deposit to the PC. Black's Multi Expnative (216) works as an object held. In the Gen I reference, the effect was for the entire team.

## References and adaptation

- In `pokered/scripts/Route12.asm` to `Route15.asm`, see the teams of the four sheets and the dialogues of `text/Route12.asm` to `Route15.asm`. The first labels are `_Route12Fisher1BattleText`, `_Route13CooltrainerM1BattleText`, `_Route14CooltrainerM1BattleText` and `_Route15CooltrainerF1BattleText`. Variants bear suffixes `EndBattleText` and `AfterBattleText`.
- For discounts, see `text/Route12Gate2F.asm` → `_Route12Gate2FBrunetteGirlYouCanHaveThisText`, `text/Route12SuperRodHouse.asm` → `_Route12SuperRodHouseFishingGuruDoYouLikeToFishText` and `text/Route15Gate2F.asm` → `_Route15Gate2FOaksAideExpAllText`.
- The placements adapt `pokefirered/data/maps/Route12/map.json` to `Route15/map.json` to Kenon plans. The code uses the origins of `maps/zones.json` for duels. The coordinates of the table are those of the matrix. Trees block only secondary branches.
- The [Lua scenes](../mods/kanto/bridges.lua)s use the species and levels of the plugs, with capacities adapted to Black. The English lines and names are original. The windows replace the binoculars. Articuno's view passes through the text, without shouting or portrait. The Post of Route 15 uses its native hostess.
- Each victory, tree and object has its own [backup field](../mods/kanto/bridges_fields.lua). An old backup without this field starts with the available scene.

## Verification

From the root, launch `lua mods/kanto/tests/bridges.lua` and `lua mods/kanto/tests/parcel.lua`. The first simulates the game with the SDK quests. It covers the 37 teams, sightlines, defeat and zero, rotations, thresholds 49 and 50, refusal, bag full, Cut and reload.

The Eidos catches use temporary backup copies and departures near the scenes. The fighting uses a Mewtwo level 90 with Psychic. The Cut catches have HM01, the Badge Cascade and a Pokémon knowing Cut. The TM16 is filmed from the island, without testing the surf trip. The capture shows the handovers, without testing fishing or the TM teaching. The crossing of the bridge starts from a state where the Snorlax of Route 12 has already left.

## Access to the island by Surf

On Route 12, the channel connects the pontoon (268, 222) to the open tile (272, 222) north of TM16. The other water tiles remain blocked, including at Snorlax.

[Single screen crossover and pickup](../build-atlas/vague-dette/cartes/route12.mp4). Real-speed silent capture on a copy of the demo, with Tortank, HM03 and Soul Badge prepared. The Safari visit counter is initialized for the test.
