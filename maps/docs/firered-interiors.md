# Interiors of FireRed

The statement compares groups `gMapGroup_Indoor*` from [FireRed catalogue](https://github.com/pret/pokefirered/blob/master/data/maps/map_groups.json) to [Kenon plans](../plans). A correspondence indicates that an area has an entry and exit in the plans. It does not guarantee original furniture, scripts, or a trial in play.

| Sector | Maps used in FireRed | Relevant interior | Adapted shops | Missing |
| --- | ---: | ---: | ---: | ---: |
| Cities of Kanto and Indigo Plateau | 92 | 84 | 8 | 0 |
| Kanto Routes | 27 | 26 | 0 | 1 |
| Sevii Islands and their roads | 48 | 44 | 4 | 0 |
| Total | 167 | 154 | 12 | 1 |

## East Post of Route 2

[FireRed Route 2](https://github.com/pret/pokefirered/blob/master/data/maps/Route2/map.json) has two accesses to [East post](https://github.com/pret/pokefirered/blob/master/data/maps/Route2_EastBuilding/map.json). The building connects both sides of the trail. [Kenon Route 2](../plans/route-2.json) leaves the passage open. House 441 and doors 793 and 794 of the Viridian Forest are separate from this post.

## Adaptations and exclusions

- The Pokémon Centers in the Gen V version are part of the sales counter. The former separate shops are houses in Viridian City, Pewter City, Cerulean City, Lavender Town, Vermilion City, Fuchsia City and Saffron City, as well as islands 3, 4, 6 and 7. In Cinnabar Island, [house](../plans/cinnabar-island-house.json) and [script shop](../plans/cinnabar-mart.json) coexist. The Celdon City department store remains independent.
- The four maps named `UnusedHouse` on Routes 6, 19, 23 and Island 7 are excluded.
- The dungeons, special areas and multiplayer rooms belong to other groups and are not included in these totals.
