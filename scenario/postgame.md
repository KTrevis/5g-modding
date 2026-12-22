# After the League and optional goals

[Cerulean Cave](cerulean-cave.md) · [Mewtwo](mewtwo.md) · [Diploma in Pokédex](diploma.md)

## Cerulean Cave

The [end of the League](league.md) masks the guard of [Cerulean City](cerulean.md). Opening depends on this event. The diploma of the Pokédex and the quests of the Gen III version islands are not required.

- **Access** — reach the entrance via Surf. Follow the passages of `data/maps/objects/CeruleanCave1F.asm`, `data/maps/objects/CeruleanCave2F.asm` and `data/maps/objects/CeruleanCaveB1F.asm`. Do not confuse this place with [Rock Tunnel of Route 10](rock-tunnel.md).
- **Meeting** — In the basement, Mewtwo is fixed, level 70, in (27, 13) on the Gen I plane. `scripts/CeruleanCaveB1F.asm`, `CeruleanCaveB1FMewtwoText` launches the interaction associated with `MewtwoTrainerHeader` and `EVENT_BEAT_MEWTWO`. English in `text/CeruleanCaveB1F.asm` → [`_MewtwoBattleText`](maps/CeruleanCaveB1F.md#mewtwobattletext).
- **Controls Gen V** — check the presence of the guard before the League and then his absence after recovery. Test separately capture, K.O., escape and defeat. Control the presence of meeting after exit and reload for each result.

## Independent Diploma of the League

In `scripts/CeladonMansion3F.asm`, `CeladonMansion3FGameDesignerText` counts the bits of the Pokédex of the species obtained. It compares the total to `NUM_POKEMON - 1`, i.e. 150. The threshold allows to finish without Mew. The code does not filter a particular species and does not test any badge.

| Situation | Result to be verified |
| --- | --- |
| 150 views and 149 obtained | Standard text of the designer |
| 150 obtained | Congratulations then `DisplayDiploma` in `engine/events/diploma.asm` |
| New interaction after graduation | The total is recalculated and the diploma remains searchable |

English in `text/CeladonMansion3F.asm` → [`_CeladonMansion3FGameDesignerText`](maps/CeladonMansion3F.md#celadonmansion3fgamedesignertext) and [`_CeladonMansion3FGameDesignerCompletedDexText`](maps/CeladonMansion3F.md#celadonmansion3fgamedesignercompleteddextext). The teacher's assessment uses separately `DisplayDexRating` in `engine/events/pokedex_rating.asm`.

In Gen V, test a backup at the extended national Pokédex. Count only the species in the Kanto catalog to prevent an external capture unlocking the diploma. Also check the exchanges and exclusive versions before concluding that the threshold is reached solo.

## Gen I reference sheets

[CeruleanCave1F](maps/CeruleanCave1F.md) · [CeruleanCave2F](maps/CeruleanCave2F.md) · [CeruleanCaveB1F](maps/CeruleanCaveB1F.md)
