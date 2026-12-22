# Route18Gate1F

[To Fuchsia City](../routes-12-18.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 4, 1 | `ROUTE18GATE1F_GUARD` | Stationary, facing south | `TEXT_ROUTE18GATE1F_GUARD` | [`Route18Gate1FGuardText`](Route18Gate1F.md#route18gate1fguardyouneedabicycletext) |

## Conditions and sequence

### `scripts/Route18Gate1F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Route18Gate1F_Script` | 2–7 | Clear `BIT_ALWAYS_ON_BIKE` |
| `Route18Gate1FDefaultScript` | 17–41 | To `Route16Gate1FIsBicycleInBagScript` · See `.StopsPlayerCoords` · Test Position → off zone: back · Text [`_Route18Gate1FGuardExcuseMeText`](Route18Gate1F.md#route18gate1fguardexcusemetext) · Compare `wCoordIndex` to `$1` → equal: `.next_to_counter` · Directorate `PAD_UP` |
| `Route18Gate1FDefaultScript` | 17–41 | Impaired procedure · Next → `Route18Gate1FPlayerMovingUpScript` |
| `Route18Gate1FDefaultScript.next_to_counter` | 43–45 | Next → `Route18Gate1FGuardScript` |
| `Route18Gate1FDefaultScript.StopsPlayerCoords` | 48–52 | Boxes (4, 3), (4, 4), (4, 5), (4, 6) |
| `Route18Gate1FGuardScript` | 62–72 | Text [`Route18Gate1FGuardText`](Route18Gate1F.md#route18gate1fguardyouneedabicycletext) · Directorate `PAD_RIGHT` · Impaired procedure · Next → `Route18Gate1FPlayerMovingRightScript` |
| `Route18Gate1FPlayerMovingRightScript` | 75–84 | Clear `BIT_SCRIPTED_MOVEMENT_STATE` · Next → `Route18Gate1FDefaultScript` |
| [`Route18Gate1FGuardText`](Route18Gate1F.md#route18gate1fguardyouneedabicycletext) | 92–97 | To `Route16Gate1FIsBicycleInBagScript` · Text [`_Route18Gate1FGuardCyclingRoadUphillText`](Route18Gate1F.md#route18gate1fguardcyclingroaduphilltext) |
| `Route18Gate1FGuardText.no_bike` | 99–100 | Text [`_Route18Gate1FGuardYouNeedABicycleText`](Route18Gate1F.md#route18gate1fguardyouneedabicycletext) |

## English dialogue

### Route18Gate1FGuardYouNeedABicycleText

`_Route18Gate1FGuardYouNeedABicycleText` · [text/Route18Gate1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route18Gate1F.asm#L1) · `Route18Gate1FGuardText.YouNeedABicycleText`

~~~text
You need a BICYCLE
for CYCLING ROAD!
~~~

### Route18Gate1FGuardCyclingRoadUphillText

`_Route18Gate1FGuardCyclingRoadUphillText` · [text/Route18Gate1F.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route18Gate1F.asm#L6) · `Route18Gate1FGuardText.CyclingRoadUphillText`

~~~text
CYCLING ROAD is
all uphill from
here.
~~~

### Route18Gate1FGuardExcuseMeText

`_Route18Gate1FGuardExcuseMeText` · [text/Route18Gate1F.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route18Gate1F.asm#L12) · `Route18Gate1FGuardExcuseMeText`

~~~text
Excuse me!
~~~

## Exits and connections

Sources · `data/maps/objects/Route18Gate1F.asm` and `data/maps/headers/Route18Gate1F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 0, 4 | Dynamic return (`LAST_MAP`) | 1 |
| 2 | 0, 5 | Dynamic return (`LAST_MAP`) | 2 |
| 3 | 7, 4 | Dynamic return (`LAST_MAP`) | 3 |
| 4 | 7, 5 | Dynamic return (`LAST_MAP`) | 4 |
| 5 | 6, 8 | [Route18Gate2F](Route18Gate2F.md) | 1 |
