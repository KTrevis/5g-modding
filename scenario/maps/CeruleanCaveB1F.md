# CeruleanCaveB1F

[After the League and optional goals](../postgame.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 27, 13 | `CERULEANCAVEB1F_MEWTWO` · initially visible (`TOGGLE_MEWTWO`) · `MEWTWO` niv. 70 | Stationary, facing south | `TEXT_CERULEANCAVEB1F_MEWTWO` | `CeruleanCaveB1FMewtwoText` |
| 16, 9 | `CERULEANCAVEB1F_ULTRA_BALL` · initially visible (`TOGGLE_CERULEAN_CAVE_B1F_ITEM_1`) · item `ULTRA_BALL` | Stationary, any direction | `TEXT_CERULEANCAVEB1F_ULTRA_BALL` | `PickUpItemText` |
| 18, 1 | `CERULEANCAVEB1F_MAX_REVIVE` · initially visible (`TOGGLE_CERULEAN_CAVE_B1F_ITEM_2`) · item `MAX_REVIVE` | Stationary, any direction | `TEXT_CERULEANCAVEB1F_MAX_REVIVE` | `PickUpItemText` |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `CERULEANCAVEB1F_MEWTWO` | 0 | `EVENT_BEAT_MEWTWO` | [`MewtwoBattleText`](CeruleanCaveB1F.md#mewtwobattletext) | [`MewtwoBattleText`](CeruleanCaveB1F.md#mewtwobattletext) | [`MewtwoBattleText`](CeruleanCaveB1F.md#mewtwobattletext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 27, 3 | `HiddenItems` | `ULTRA_BALL` |

## Conditions and sequence

### `scripts/CeruleanCaveB1F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `MewtwoTrainerHeader` | 25–26 | `EVENT_BEAT_MEWTWO` · range 0 · opening, defeat, after battle → [`_MewtwoBattleText`](CeruleanCaveB1F.md#mewtwobattletext) / [`_MewtwoBattleText`](CeruleanCaveB1F.md#mewtwobattletext) / [`_MewtwoBattleText`](CeruleanCaveB1F.md#mewtwobattletext) |

## English dialogue

### MewtwoBattleText

`_MewtwoBattleText` · [text/CeruleanCaveB1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanCaveB1F.asm#L1) · `MewtwoBattleText`

~~~text
Mew!
~~~

## Exits and connections

Sources · `data/maps/objects/CeruleanCaveB1F.asm` and `data/maps/headers/CeruleanCaveB1F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 6 | [CeruleanCave1F](CeruleanCave1F.md) | 9 |
