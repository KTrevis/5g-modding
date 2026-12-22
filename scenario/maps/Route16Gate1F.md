# Route16Gate1F

[To Fuchsia City](../routes-12-18.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 4, 5 | `ROUTE16GATE1F_GUARD` | Stationary, facing south | `TEXT_ROUTE16GATE1F_GUARD` | [`Route16Gate1FGuardText`](Route16Gate1F.md#route16gate1fguardnopedestriansallowedtext) |
| 4, 3 | `ROUTE16GATE1F_GAMBLER` | Stationary, any direction | `TEXT_ROUTE16GATE1F_GAMBLER` | [`Route16Gate1FGamblerText`](Route16Gate1F.md#route16gate1fgamblertext) |

## Conditions and sequence

### `scripts/Route16Gate1F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Route16Gate1F_Script` | 2–7 | Clear `BIT_ALWAYS_ON_BIKE` |
| `Route16Gate1FDefaultScript` | 17–41 | To `Route16Gate1FIsBicycleInBagScript` · See `.StopsPlayerCoords` · Test Position → off zone: back · Text [`_Route16Gate1FGuardWaitUpText`](Route16Gate1F.md#route16gate1fguardwaituptext) · Compare `wCoordIndex` to `$1` → equal: `.next_to_counter` · Directorate `PAD_UP` |
| `Route16Gate1FDefaultScript` | 17–41 | Impaired procedure · Next → `Route16Gate1FPlayerMovingUpScript` |
| `Route16Gate1FDefaultScript.next_to_counter` | 43–45 | Next → `Route16Gate1FGuardScript` |
| `Route16Gate1FDefaultScript.StopsPlayerCoords` | 48–52 | Boxes (4, 7), (4, 8), (4, 9), (4, 10) |
| `Route16Gate1FGuardScript` | 62–72 | Text [`Route16Gate1FGuardText`](Route16Gate1F.md#route16gate1fguardnopedestriansallowedtext) · Directorate `PAD_RIGHT` · Impaired procedure · Next → `Route16Gate1FPlayerMovingRightScript` |
| `Route16Gate1FPlayerMovingRightScript` | 75–84 | Clear `BIT_SCRIPTED_MOVEMENT_STATE` · Next → `Route16Gate1FDefaultScript` |
| `Route16Gate1FIsBicycleInBagScript` | 87–88 | Check the Bag `BICYCLE` |
| [`Route16Gate1FGuardText`](Route16Gate1F.md#route16gate1fguardnopedestriansallowedtext) | 97–102 | To `Route16Gate1FIsBicycleInBagScript` · Text [`_Route16Gate1FGuardCyclingRoadExplanationText`](Route16Gate1F.md#route16gate1fguardcyclingroadexplanationtext) |
| `Route16Gate1FGuardText.no_bike` | 104–105 | Text [`_Route16Gate1FGuardNoPedestriansAllowedText`](Route16Gate1F.md#route16gate1fguardnopedestriansallowedtext) |

## English dialogue

### Route16Gate1FGuardNoPedestriansAllowedText

`_Route16Gate1FGuardNoPedestriansAllowedText` · [text/Route16Gate1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16Gate1F.asm#L1) · `Route16Gate1FGuardText.NoPedestriansAllowedText`

~~~text
No pedestrians
are allowed on
CYCLING ROAD!
~~~

### Route16Gate1FGuardCyclingRoadExplanationText

`_Route16Gate1FGuardCyclingRoadExplanationText` · [text/Route16Gate1F.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16Gate1F.asm#L7) · `Route16Gate1FGuardText.CyclingRoadExplanationText`

~~~text
CYCLING ROAD is a
downhill course
by the sea. It's
a great ride.
~~~

### Route16Gate1FGuardWaitUpText

`_Route16Gate1FGuardWaitUpText` · [text/Route16Gate1F.asm:14](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16Gate1F.asm#L14) · `Route16Gate1FGuardWaitUpText`

~~~text
Excuse me! Wait
up please!
~~~

### Route16Gate1FGamblerText

`_Route16Gate1FGamblerText` · [text/Route16Gate1F.asm:19](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16Gate1F.asm#L19) · `Route16Gate1FGamblerText`

~~~text
How'd you get in?
Good effort!
~~~

## Exits and connections

Sources · `data/maps/objects/Route16Gate1F.asm` and `data/maps/headers/Route16Gate1F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 0, 8 | Dynamic return (`LAST_MAP`) | 1 |
| 2 | 0, 9 | Dynamic return (`LAST_MAP`) | 2 |
| 3 | 7, 8 | Dynamic return (`LAST_MAP`) | 3 |
| 4 | 7, 9 | Dynamic return (`LAST_MAP`) | 3 |
| 5 | 0, 2 | Dynamic return (`LAST_MAP`) | 5 |
| 6 | 0, 3 | Dynamic return (`LAST_MAP`) | 6 |
| 7 | 7, 2 | Dynamic return (`LAST_MAP`) | 7 |
| 8 | 7, 3 | Dynamic return (`LAST_MAP`) | 8 |
| 9 | 6, 12 | [Route16Gate2F](Route16Gate2F.md) | 1 |
