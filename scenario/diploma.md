# Diploma in Pokédex

[Optional objectives](postgame.md) · [Celadon City](celadon.md) · [Reference dialogues](maps/CeladonMansion3F.md)

## Find the designer

Enter through the facade of the residence of Celadon City. Go up two floors through the stairs to the right, then reach the offices to the left. [Second floor plan](../maps/plans/celadon-mansion-3.json) corresponds to zone 593, block 992, origin (0, 0). The designer stands in (4, 12), facing to the south. The tile (5, 12) allows to approach it sideways.

[Diploma module](../mods/kanto/diploma.lua) uses `actors.place` and Black's sprite 52, an office worker. [HGSS inventory](sprites/hgss.csv) proposes `SPRITE_GSMAN1` by analogy. [Catalogue of Black](sprites/bw.csv) directly associates code 52 to `SPRITE_SILPH_WORKER_M`. The rendering in issue retains the proportions, contours and shadows of native NPCs.

## Rule and reward

- On each visit, the [common counter for assistants and designer](../mods/kanto/kanto_caught.lua) adds the 151 indicators `DexCaught` from 1 to 151 included. A value other than 0 or 1 suspends the presentation and invites you to try again.
- Up to 149 species obtained, the designer recalls the total and the objective. Only sighted species and species outside the region do not count.
- At 150 or 151, he congratulates the player. Mew can replace any other species. No badge or title of Master is required.
- The diploma is the award. The single screen mode displays the award certificate from Black (`a/2/0/1`) with its seven gold stars, on the felt of the same archive. [The importer](diploma/import_bw.py) rebuilds `mods/kanto/diploma_art.lua`, including the reduced icon of the reward window. Both modes display signed text and total. If Eidos does not transmit any name, the diploma indicates "Trainer".
- Talk to the designer again to review the diploma. Pokédex native data persists after backup. No Q1, object, cave release or effect on the League.

## Sources

Revisions verified according to the [growth](walkthrough.md)In pokered, `data/maps/objects/CeladonMansion3F.asm` places the designer in (2, 3). `scripts/CeladonMansion3F.asm`, `CeladonMansion3FGameDesignerText` compares the number of bits `wPokedexOwned` to `NUM_POKEMON - 1`. Success calls for `DisplayDiploma` in `engine/events/diploma.asm`. The English texts of `text/CeladonMansion3F.asm` wear the labels `_CeladonMansion3FGameDesignerText` and `_CeladonMansion3FGameDesignerCompletedDexText`. Gen V lines are original.

In pokefirered, `data/maps/CeladonCity_Condominiums_3F/map.json` places `CeladonCity_Condominiums_3F_EventScript_Designer` in (3, 8), facing south. The Gen V placement takes into account offices and partitions.

## Verification

- [Simulation Lua](../mods/kanto/tests/diploma.lua) with 0, 149, 150 without Mew, 150 without mewtwo, 151, invalid data, repeated visits and species 152 and 649. The League does not compensate a missing species.
- Eidos on profile copies, Pokédex national activated and species added by `GivePokemon`, including 152. Teleportation in (7, 12), marching west and conversation in (5, 12). Refusal to 149, distribution at 150 and 151. The designer turns to the east and then resumes his pose.
- At 150, save by the menu with zero badge. New execution without adding species or teleportation. The player finds the designer and consults the diploma again.
- Captures in `build-atlas/vague12/diplome/`, without sound or acceleration. The journey from the street, exchanges and the possibility of gathering 150 species solo still have to be checked. Unreadable data and substitution of Mew to Mewtwo are simulated only.
