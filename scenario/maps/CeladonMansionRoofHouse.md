# CeladonMansionRoofHouse

[Celadon City](../celadon.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 2, 2 | `CELADONMANSION_ROOF_HOUSE_HIKER` | Stationary, facing south | `TEXT_CELADONMANSION_ROOF_HOUSE_HIKER` | [`CeladonMansionRoofHouseHikerText`](CeladonMansionRoofHouse.md#celadonmansionroofhousehikertext) |
| 4, 3 | `CELADONMANSION_ROOF_HOUSE_EEVEE_POKEBALL` · initially visible (`TOGGLE_CELADON_MANSION_EEVEE_GIFT`) | Stationary, any direction | `TEXT_CELADONMANSION_ROOF_HOUSE_EEVEE_POKEBALL` | `CeladonMansionRoofHouseEeveePokeballText` |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 3, 0 | `PrintBlackboardLinkCableText` | `LinkCableHelp` |
| 4, 0 | `PrintBlackboardLinkCableText` | `LinkCableHelp` |
| 3, 4 | `PrintNotebookText` | `TMNotebook` |

## Conditions and sequence

### `scripts/CeladonMansionRoofHouse.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `CeladonMansionRoofHouseEeveePokeballText` | 14–20 | Offer `EEVEE` niv. 25 · Hide `TOGGLE_CELADON_MANSION_EEVEE_GIFT` |

## English dialogue

### CeladonMansionRoofHouseHikerText

`_CeladonMansionRoofHouseHikerText` · [text/CeladonMansionRoofHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMansionRoofHouse.asm#L1) · `CeladonMansionRoofHouseHikerText`

~~~text
I know everything
about the world
of POKéMON in
your GAME BOY!

Get together with
your friends and
trade POKéMON!
~~~

## Exits and connections

Sources · `data/maps/objects/CeladonMansionRoofHouse.asm` and `data/maps/headers/CeladonMansionRoofHouse.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | [CeladonMansionRoof](CeladonMansionRoof.md) | 3 |
| 2 | 3, 7 | [CeladonMansionRoof](CeladonMansionRoof.md) | 3 |
