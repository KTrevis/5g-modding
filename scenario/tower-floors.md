# Pokémon Tower · Exorcists and Sanctuary

[Back to Lavender Town](lavender.md) · [Lua Quests](../mods/kanto/tower_floors.lua) · [Backup](../mods/kanto/tower_floors_fields.lua) · [Tests](../mods/kanto/tests/tower_floors.lua)

The floors follow the source numbering. The ground floor is 1F. The positions below use the local coordinates `x, z` of the Gen V plans. It is possible to challenge exorcists without Silph Scope.

| Floor | Exorcists, positions and teams | Objects |
| --- | --- | --- |
| [3F](../maps/plans/lavender-tower-3.json) · 504 | Hope (15, 7) Gaslly 23, Carly (12, 11) Gastly 24, Patricia (13, 17) Gastley 22 | Rope Exit (16, 6) |
| [4F](../maps/plans/lavender-tower-4.json) · 505 | Paula (7, 14) Gastly 24, Laurel (20, 10) two Gastly 23, Jody (18, 16) Gastley 22 | Elixir (15, 12), Awakening (11, 12), PV Plus (13, 18) |
| [5F](../maps/plans/lavender-tower-5.json) · 506 | Tammy (21, 10) Spectrum 23, Ruth (14, 8) Gaslly 22, Karina (10, 14) Gastly 24, Janae (14, 19) Spectrum 22 | Pepite (9, 19), Elixir hidden in the stele (8, 15) |
| [6F](../maps/plans/lavender-tower-6.json) · 507 | Angelica (17, 13) three Gastly 22, Emilia (12, 9) Gastly 24, Jennifer (21, 9) gastly 24 | Super Bonbon (6, 17), Accuracy + (18, 19) |

## Procedure

- Talking to an exorcist or entering his line of sight triggers his duel. A defeat allows a new attempt. Each victory memorizes an independent indicator `beatChanneler1` to `beatChanneler13`. A new discussion only gives the line after the fight.
- The Channeler at (15, 11) points to the four tiles southwest of her. Entering `x ∈ {13, 14}, z ∈ {12, 13}` restores the party. The first heal on each visit to 5F shows a memorial candle and plays Black's `SEQ_ME_ASA` jingle. Stepping off and back on heals again with the short party recovery sound (2110) and the message. Moving within the square or reloading on it leaves the scene idle. [Wild encounters](../mods/kanto/tower_scope.lua) use the same `purified(x,z)` check.
- The seven visible objects and the stele have eight distinct indicators. A refusal of the Bag leaves each object available. Both Elixirs are independent. The objects use the native Black identifiers, verified in Bank 54 of `a/0/0/2`.
- The wild encounters and Cubone's mother remain managed by the Scope module. The rigger duels do not release the 6F stairway.

## Sources and adaptation

- In pokered, `scripts/PokemonTower5F.asm` → `PokemonTower5FDefaultScript.in_purified_zone` heals the party, fades to white and restores the scene before the message. The candle replaces the full-screen flash and echoes Janae's explanation of the tower's lights.
- Local revisions in accordance with [the increase](walkthrough.md). For each level, see sheets [3F](maps/PokemonTower3F.md), [4F](maps/PokemonTower4F.md), [5F](maps/PokemonTower5F.md) and [6F](maps/PokemonTower6F.md).
- In pokered, `data/maps/objects/PokemonTower{3,4,5,6}F.asm` sets teams and visible objects. `data/trainers/parties.asm` → `ChannelerData` gives the species and levels. `scripts/PokemonTower{3,4,5,6}F.asm` define detection distances. See also `PokemonTower5FPurifiedZoneCoords` and `data/events/hidden_events.asm` → `hidden_events_for POKEMON_TOWER_5F`.
- The reference labels in `text/PokemonTower{3,4,5,6}F.asm` are `_PokemonTower<floor>FChanneler<n>BattleText`, `EndBattleText` and `AfterBattleText`. The indices range from 1 to 3 except for 5F, where they range from 2 to 5. See also `_PokemonTower5FChanneler1Text` and `_PokemonTower5FPurifiedZoneText`. The mod uses original English lines and collects the end-of-combat and return texts.
- The positions are adapted from the `data/maps/PokemonTower_{3,4,5,6}F/map.json` files of pokefirered to the tombs and passages of the planes. The visible carpet measures three tiles out of three. Four tiles reproduce the operation of the Gen I care area. The HGSS library provided does not list any dedicated Medium. [Black's correspondence](sprites/bw.csv) gives the sprite 184 and class 36. Exorcists use the ordinary lines according to the size of their team. The capabilities of the spectra are fixed by the mod.

## Verification

- [5F shrine recording](../build-atlas/kanto-polish/tower/tower.mp4) · Eidos, single screen, normal speed. A disposable save starts beside the carpet with a level 24 Bulbasaur at 1 HP. The recorded step restores all 63 HP. Lua tests cover movement inside the shrine, repeat visits, reloading on the carpet and returning from 4F.

The Lua tests simulate the thirteen wins, a defeat, persistence, a full bag, the eight objects and the four care tiles. The Eidos tests isolate the scenes by teleportation on a backup copy. They use Mewtwo level 75 with Psychic for fighting and 1 PV before the first treatment. They do not constitute a continuous crossing of the tower.
