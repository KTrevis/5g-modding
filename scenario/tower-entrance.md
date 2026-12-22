# Lavender Town · Welcome of the Tour and duel of Blue

The [Lua module](../mods/kanto/tower_entry.lua) covers the first two levels of the [Pokémon Tower](lavender.md). The local reviews of pokered and pokefirered correspond to the [Reference revisions](walkthrough.md). The English dialogues are adapted to the mod.

## Ground floor and index

- [Zone 502](../maps/plans/lavender-tower-1.json) · The hostess, the three visitors and the medium each have their own dialogue. `scripts/PokemonTower1F.asm`, `data/maps/objects/PokemonTower1F.asm` and [text/PokemonTower1F.asm](maps/PokemonTower1F.md), labels `_PokemonTower1FReceptionistText`, `_PokemonTower1FMiddleAgedWomanText`, `_PokemonTower1FBaldingGuyText`, `_PokemonTower1FGirlText` and `_PokemonTower1FChannelerText`.
- [Zone 503](../maps/plans/lavender-tower-2.json) · Near the west stairway, the medium explains the usefulness of Silph Scope. [text/PokemonTower2F.asm](maps/PokemonTower2F.md), label `_PokemonTower2FChannelerText`.
- The placements adapt `data/maps/PokemonTower_1F/map.json` and `data/maps/PokemonTower_2F/map.json` to the geometry of the plans. The hostess stands on the accessible side of the partition. Visitors stay on site. Black's native codes are 80, 26, 25, 14 and 184. Blue keeps its board 202.

## Duel and exit

- See `scripts/PokemonTower2F.asm`, labels `PokemonTower2FDefaultScript`, `PokemonTower2FDefeatedRivalScript`, `PokemonTower2FRivalExitsScript`, `data/maps/objects/PokemonTower2F.asm`. The exchanges follow the labels `_PokemonTower2FRivalWhatBringsYouHereText`, `_PokemonTower2FRivalDefeatedText` and `_PokemonTower2FRivalHowsYourDexText`. The player's defeat uses Black's native cover without the text `_PokemonTower2FRivalVictoryText`.
- Blue waits in (19, 9). The player arrives from the east in (20, 9) or from the south in (19, 10). He can also engage in the conversation. The duel does not depend on the Scope or any other fight of the rival.
- The teams follow `data/trainers/parties.asm`, `Rival2Data`, groups 4 to 6. The abilities and talents are chosen for the mod. The fixed members are Roucouss 25 and Kadabra 20, in first and fourth positions.

| Player choice | Second · 23 | Third · 22 | Fifth · 25 |
| --- | --- | --- | --- |
| Bulbasaur | Noeun egg | Leviator | Reptincel |
| Charmander | Caninos | Noeun egg | Carabaffe |
| Squirtle | Leviator | Caninos | Herbizarre |

- If the choice is missing, the player specifies it before the fight. [duel module](../mods/kanto/pewter_npcs.lua) uses class 103 and line 91 for Blue's headband. The custom name retains the regular line 575.
- A defeat allows revenge. Only the victory records `beatTowerRival`. Blue bypasses the player by starting by going down if the player occupies the east tile, or by going right if the player occupy the south tile. He disappears at the entrance of the staircase in (22, 12). No object handed over.

## Verification

- [Lua tests](../mods/kanto/tests/tower_entry.lua) · Six dialogues, three teams, custom name, old state without starter, defeat, revenge, two outputs, backup and reloading.
- Eidos · Catches of `build-atlas/vague6/entree/Tour-entree.mp4` They show the visitors, the index, the headband and the five Blue Pokémon, two wins with Mewtwo 90, a defeat with Magikarp 1 and a visit with the initialised victory flag. The fighting is accelerated. The native recovery point of this backup is Black's house (390). The video then shows the emergency transfer to the Lavender Town Center (497). The crossing continues from Lavender Town remains to be checked.
