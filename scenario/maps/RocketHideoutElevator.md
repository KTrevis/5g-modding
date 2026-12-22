# RocketHideoutElevator

[Celadon City](../celadon.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 1, 1 | Scenery | — | `TEXT_ROCKETHIDEOUTELEVATOR` | [`RocketHideoutElevatorText`](RocketHideoutElevator.md#rockethideoutelevatorappearstoneedkeytext) |

## Conditions and sequence

### `scripts/RocketHideoutElevator.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `RocketHideoutElevator_Script` | 2–15 | Check `BIT_CUR_MAP_USED_ELEVATOR` · Clear `BIT_CUR_MAP_USED_ELEVATOR` |
| [`RocketHideoutElevatorText`](RocketHideoutElevator.md#rockethideoutelevatorappearstoneedkeytext) | 68–75 | Check the Bag `LIFT_KEY` → absent: `.no_key` · To `RocketHideoutElevatorScript` · Choose the floor |
| `RocketHideoutElevatorText.no_key` | 77–78 | Text [`_RocketHideoutElevatorAppearsToNeedKeyText`](RocketHideoutElevator.md#rockethideoutelevatorappearstoneedkeytext) |

## English dialogue

### RocketHideoutElevatorAppearsToNeedKeyText

`_RocketHideoutElevatorAppearsToNeedKeyText` · [text/RocketHideoutElevator.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutElevator.asm#L1) · `RocketHideoutElevatorText.AppearsToNeedKeyText`

~~~text
It appears to
need a key.
~~~

## Exits and connections

Sources · `data/maps/objects/RocketHideoutElevator.asm` and `data/maps/headers/RocketHideoutElevator.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 1 | [RocketHideoutB1F](RocketHideoutB1F.md) | 3 |
| 2 | 3, 1 | [RocketHideoutB1F](RocketHideoutB1F.md) | 5 |
