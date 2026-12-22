# Route22Gate

[Back to Viridian City and Victory Road](../victory-road.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 6, 2 | `ROUTE22GATE_GUARD` | Stationary, facing west | `TEXT_ROUTE22GATE_GUARD` | `Route22GateGuardText` |

## Conditions and sequence

### `scripts/Route22Gate.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Route22GateDefaultScript` | 22–29 | See `Route22GateScriptCoords` · Test Position → off zone: back · Text `Route22GateGuardText` |
| `Route22GateScriptCoords` | 32–34 | Boxes (4, 2), (5, 2) |
| `Route22GateMovePlayerDownScript` | 37–43 | Directorate `PAD_DOWN` · Impaired procedure |
| `Route22GatePlayerMovingScript` | 46–53 | Next → `Route22GateDefaultScript` |
| `Route22GateGuardText` | 62–70 | Check `BIT_BOULDERBADGE` → active: `.has_boulderbadge` · Text [`_Route22GateGuardNoBoulderbadgeText`](Route22Gate.md#route22gateguardnoboulderbadgetext) · To `Route22GateMovePlayerDownScript` · Next → `Route22GatePlayerMovingScript` · To `.set_current_script` |
| `Route22GateGuardText.has_boulderbadge` | 72–74 | Text [`_Route22GateGuardGoRightAheadText`](Route22Gate.md#route22gateguardgorightaheadtext) · Next → `Route22GateNoopScript` |
| [`Route22GateGuardNoBoulderbadgeText`](Route22Gate.md#route22gateguardnoboulderbadgetext) | 80–86 | Text [`_Route22GateGuardICantLetYouPassText`](Route22Gate.md#route22gateguardicantletyoupasstext) |

## English dialogue

### Route22GateGuardNoBoulderbadgeText

`_Route22GateGuardNoBoulderbadgeText` · [text/Route22Gate.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route22Gate.asm#L1) · `Route22GateGuardNoBoulderbadgeText`

~~~text
Only truly skilled
trainers are
allowed through.

You don't have the
BOULDERBADGE yet!
~~~

### Route22GateGuardICantLetYouPassText

`_Route22GateGuardICantLetYouPassText` · [text/Route22Gate.asm:10](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route22Gate.asm#L10) · `Route22GateGuardICantLetYouPassText`

~~~text
The rules are
rules. I can't
let you pass.
~~~

### Route22GateGuardGoRightAheadText

`_Route22GateGuardGoRightAheadText` · [text/Route22Gate.asm:18](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route22Gate.asm#L18) · `Route22GateGuardGoRightAheadText`

~~~text
Oh! That is the
BOULDERBADGE!
Go right ahead!
~~~

## Exits and connections

Sources · `data/maps/objects/Route22Gate.asm` and `data/maps/headers/Route22Gate.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 4, 7 | Dynamic return (`LAST_MAP`) | 1 |
| 2 | 5, 7 | Dynamic return (`LAST_MAP`) | 1 |
| 3 | 4, 0 | Dynamic return (`LAST_MAP`) | 1 |
| 4 | 5, 0 | Dynamic return (`LAST_MAP`) | 2 |
