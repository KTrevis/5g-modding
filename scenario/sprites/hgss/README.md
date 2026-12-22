# Sprites HGSS provided for Kanto

The files in this library come from the archive `hgss-terrain-combat.zip` provided by the user. The filenames are in English. The original palettes and dimensions are unchanged. The game does not automatically load them.

| Use | Catalogue | Format | Extraction |
| --- | --- | --- | --- |
| Overworld | [Local Gallery](overworld/index.html) · [Overview](overworld/preview.png) · [CSV Index](overworld/index.csv) | 80 PNG 96 × 128 px, 12 frames of 32 × 32 px per file | [Dragoon](overworld/README.txt) |
| Battle | [CSV Index](battle/index.csv) | 193 PNG of 80 × 80 px, including unused variants and poses | [MufasaKong](battle/README.txt) |

The paths of the CSV are from the folder of each index. Credits are optional according to the records provided. Dragoon wishes to be credited. Other redistribution conditions are not specified.

## Characters of Celadon City and Grunts

| Character | Overworld | Face combat |
| --- | --- | --- |
| Grunt Rocket man | [55](overworld/sprites/55-rocket-male.png) | [Portrait](battle/team-rocket/rocket-male.png) |
| Grunt Rocket woman | [54](overworld/sprites/54-rocket-female.png) | [Portrait](battle/team-rocket/rocket-female.png) |
| Erika | [46](overworld/sprites/46-erika.png) | [Sets 1](battle/kanto/erika-1.png) · [2](battle/kanto/erika-2.png) · [3](battle/kanto/erika-3.png) |
| Giovanni | [75](overworld/sprites/75-giovanni.png) | [Sets 1](battle/team-rocket/giovanni-1.png) · [2](battle/team-rocket/giovanni-2.png) · [3](battle/team-rocket/giovanni-3.png) |

## Integration into mod

- Keep the originals here. For an NPC, copy the chosen board in [plans](../../../maps/plans/) and follow [field guide](../compat-overworld.md). For a character placed by Lua, use `actor_sheets`.
- File numbers refer to the positions on the board. For example, Erika has number 46 in this gallery and code 142 in the mod. Some file names are descriptive.
- For fighting, see [portrait guide](../compat-battle.md). Suffixes 1 to 3 follow the left to right poses. VS bands use separate resources.
